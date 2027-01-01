-- Luoghi per paese e a zone, fonti gestite dal pannello admin e «bolla» all'apertura dell'app
-- (31 dicembre 2026, issue #148). Idempotente. Va eseguito DOPO 20261230190000_event_sources.sql
-- e PRIMA del rilascio del codice; il codice precedente continua a funzionare.
-- Non cancella e non modifica nessun luogo già importato.
-- Annullare (dopo aver annullato il codice):
--   drop function public.place_import_due(), public.place_users_outside_zones(),
--       public.place_users_by_country(),
--       public.place_country_at(double precision, double precision),
--       public.place_nearest_country(double precision, double precision),
--       public.place_bubble_claim(text, integer),
--       public.place_zones_at(double precision, double precision);
--   drop table public.place_bubble_usage, public.place_zones, public.place_import_settings,
--       public.place_sources;
--   alter table public.radar_places_osm drop column source_key;
--   alter table public.radar_country_coverage drop column osm_fresh_until,
--       drop column overture_fresh_until, drop column overture_licenses,
--       drop column overture_rule;
--   svuotare ed eliminare il bucket place-extracts.
--   poi rieseguire admin_claim_due_schedules(integer) da supabase_schema.sql precedente.

-- Tabelle INTERNE del team, senza dati di utenti: solo service_role.
-- kind 'file': estratto OpenStreetMap (.osm.pbf) letto dal lavoro su GitHub, per le zone.
-- kind 'overture': il bucket pubblico di Overture Maps, letto dallo stesso lavoro, un paese per riga.
-- kind 'live': server con l'interfaccia Overpass, chiesto dal backend, per la bolla.
create table if not exists public.place_sources (
    key text primary key check (key ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
    name text not null,
    kind text not null check (kind in ('file','overture','live')),
    country text check (country is null or country ~ '^[A-Z]{2}$'),
    -- Il file contiene il paese intero (false: solo una regione).
    whole_country boolean not null default false,
    url text not null check (url like 'https://%'),
    license text not null default '',
    terms_url text,
    terms_status text not null default 'to_check'
        check (terms_status in ('to_check','allowed','denied')),
    checked_on date,
    notes text not null default '',
    enabled boolean not null default false,
    last_run_at timestamptz,
    last_status text check (last_status is null or last_status in ('completed','failed','stopped')),
    last_error text,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint place_sources_file_has_country check (kind = 'live' or country is not null),
    constraint place_sources_enabled_only_if_allowed check (
        not enabled or (terms_status = 'allowed' and checked_on is not null)
    )
);
-- Una sola fonte dal vivo accesa: non si scavalca un blocco passando a un'altra.
create unique index if not exists place_sources_one_live
    on public.place_sources (kind) where enabled and kind = 'live';
alter table public.place_sources enable row level security;
revoke all on public.place_sources from public, anon, authenticated;
grant select, insert, update on public.place_sources to service_role;

-- La bolla parte spenta e senza valori: raggi, durata e attesa si scrivono nel pannello.
create table if not exists public.place_import_settings (
    id boolean primary key default true check (id),
    bubble_enabled boolean not null default false,
    bubble_radii_km double precision[] not null default '{}',
    bubble_valid_days integer check (bubble_valid_days > 0),
    bubble_wait_hours integer check (bubble_wait_hours > 0),
    -- Sotto questa affidabilità, dichiarata da Overture, un luogo non si importa.
    min_confidence double precision check (min_confidence between 0 and 1),
    updated_at timestamptz not null default now(),
    constraint place_import_settings_complete check (
        not bubble_enabled or (
            cardinality(bubble_radii_km) > 0 and bubble_valid_days is not null
            and bubble_wait_hours is not null
        )
    )
);
alter table public.place_import_settings enable row level security;
revoke all on public.place_import_settings from public, anon, authenticated;
grant select, insert, update on public.place_import_settings to service_role;
-- Valore di partenza (quello usato finora), poi si cambia dal pannello.
insert into public.place_import_settings (id, min_confidence) values (true, 0.7)
on conflict (id) do nothing;

-- Che cosa è stato davvero importato, cerchio per cerchio: da una programmazione del pannello
-- (origin 'zone') o da una bolla. Il centro di una bolla è arrotondato a due decimali (circa
-- 1 km, come gli annunci del mercatino) e non dice chi l'ha aperta.
create table if not exists public.place_zones (
    id text primary key,
    origin text not null check (origin in ('zone','bubble')),
    name text not null default '',
    latitude double precision not null,
    longitude double precision not null,
    radius_km double precision not null check (radius_km > 0),
    source_key text not null,
    place_count integer not null default 0,
    imported_at timestamptz not null default now(),
    -- Solo le bolle: poi, alla prossima apertura dell'app, si rifanno.
    expires_at timestamptz
);
alter table public.place_zones enable row level security;
revoke all on public.place_zones from public, anon, authenticated;
grant select, insert, update, delete on public.place_zones to service_role;

-- I cerchi importati che contengono un punto.
create or replace function public.place_zones_at(p_latitude double precision, p_longitude double precision)
returns setof public.place_zones
language sql
stable
security invoker
set search_path = ''
as $$
    select z.* from public.place_zones z
    where 2 * 6371.0088 * asin(least(1, sqrt(
            power(sin(radians(p_latitude - z.latitude) / 2), 2)
            + cos(radians(z.latitude)) * cos(radians(p_latitude))
              * power(sin(radians(p_longitude - z.longitude) / 2), 2)
          ))) <= z.radius_km
$$;
revoke all on function public.place_zones_at(double precision, double precision)
    from public, anon, authenticated;
grant execute on function public.place_zones_at(double precision, double precision) to service_role;

-- Dato personale minimo: quando un utente ha fatto partire l'ultima bolla. Nessuna posizione.
create table if not exists public.place_bubble_usage (
    owner_id text primary key,
    last_started_at timestamptz not null default now()
);
alter table public.place_bubble_usage enable row level security;
revoke all on public.place_bubble_usage from public, anon, authenticated;
grant select, insert, update, delete on public.place_bubble_usage to service_role;

-- Prenota una bolla: vero solo se dall'ultima dello stesso utente è passata l'attesa. Atomica,
-- così due aperture insieme non ne fanno partire due.
create or replace function public.place_bubble_claim(p_owner_id text, p_wait_hours integer)
returns boolean
language plpgsql
security invoker
set search_path = ''
as $$
begin
    insert into public.place_bubble_usage as usage (owner_id, last_started_at)
    values (p_owner_id, now())
    on conflict (owner_id) do update set last_started_at = now()
    where usage.last_started_at <= now() - make_interval(hours => p_wait_hours);
    return found;
end;
$$;
revoke all on function public.place_bubble_claim(text, integer) from public, anon, authenticated;
grant execute on function public.place_bubble_claim(text, integer) to service_role;

-- Da quale fonte arriva ogni riga: un file regionale non cancella i luoghi delle altre regioni.
alter table public.radar_places_osm add column if not exists source_key text;

-- Fino a quando un paese intero conta come aggiornato: un giro saltato è tollerato, due no.
alter table public.radar_country_coverage add column if not exists osm_fresh_until timestamptz;
alter table public.radar_country_coverage add column if not exists overture_fresh_until timestamptz;
-- Le licenze dei record importati (prima stavano in docs/licenses, un file per paese).
alter table public.radar_country_coverage
    add column if not exists overture_licenses jsonb not null default '{}'::jsonb;
-- Con quale versione e quale affidabilità è stato scritto: se non cambia nulla, non si riscrive.
alter table public.radar_country_coverage
    add column if not exists overture_rule jsonb not null default '{}'::jsonb;

-- Le righe di ogni versione di Overture, già ridotte ai luoghi per animali e divise per paese: si
-- scarica una volta per versione e ogni paese si scrive nel suo giorno. Privato: solo service_role.
insert into storage.buckets (id, name, public)
values ('place-extracts', 'place-extracts', false)
on conflict (id) do update set public = false;

-- Il paese di un punto è quello del luogo più vicino, nel riquadro di mezzo grado: nessun confine da
-- tenere aggiornato, e un paese nuovo funziona appena importato.
create or replace function public.place_nearest_country(p_latitude double precision, p_longitude double precision)
returns text
language sql
stable
security invoker
set search_path = ''
as $$
    select nearest.country
    from (
        (select p.country, power(p.latitude - p_latitude, 2)
                + power((p.longitude - p_longitude) * cos(radians(p_latitude)), 2) as distance
         from public.radar_places_osm p
         where p.latitude between p_latitude - 0.5 and p_latitude + 0.5
           and p.longitude between p_longitude - 0.5 and p_longitude + 0.5
         order by distance limit 1)
        union all
        (select p.country, power(p.latitude - p_latitude, 2)
                + power((p.longitude - p_longitude) * cos(radians(p_latitude)), 2) as distance
         from public.radar_places_open p
         where p.latitude between p_latitude - 0.5 and p_latitude + 0.5
           and p.longitude between p_longitude - 0.5 and p_longitude + 0.5
         order by distance limit 1)
    ) nearest
    order by nearest.distance
    limit 1
$$;
revoke all on function public.place_nearest_country(double precision, double precision)
    from public, anon, authenticated;
grant execute on function public.place_nearest_country(double precision, double precision)
    to service_role;

create or replace function public.place_country_at(p_latitude double precision, p_longitude double precision)
returns setof public.radar_country_coverage
language sql
stable
security invoker
set search_path = ''
as $$
    select c.* from public.radar_country_coverage c
    where c.country = (select public.place_nearest_country(p_latitude, p_longitude))
$$;
revoke all on function public.place_country_at(double precision, double precision)
    from public, anon, authenticated;
grant execute on function public.place_country_at(double precision, double precision) to service_role;

-- Quanti utenti per paese (null: nessun luogo vicino), per decidere ogni quanto aggiornarlo. Solo numeri.
create or replace function public.place_users_by_country()
returns table (country text, users integer)
language sql
stable
security invoker
set search_path = ''
as $$
    select o.country, count(*)::integer
    from (
        select public.place_nearest_country(
                   coalesce(l.home_latitude, l.current_latitude),
                   coalesce(l.home_longitude, l.current_longitude)
               ) as country
        from public.user_locations l
        where coalesce(l.home_latitude, l.current_latitude) is not null
          and coalesce(l.home_longitude, l.current_longitude) is not null
    ) o
    group by o.country
$$;
revoke all on function public.place_users_by_country() from public, anon, authenticated;
grant execute on function public.place_users_by_country() to service_role;

-- L'attribuzione OpenStreetMap serve anche dove nessun paese è mai stato importato.
insert into public.data_sources (source, release, license, attribution, url, place_count)
values ('openstreetmap_overpass', to_char(now(), 'YYYY-MM-DD'), 'ODbL-1.0',
        '© OpenStreetMap contributors', 'https://www.openstreetmap.org/copyright', 0)
on conflict (source) do nothing;

-- Una zona senza utenti si salta, e il pannello lo dice.
alter table public.admin_ingestion_schedules
    drop constraint if exists admin_ingestion_schedules_last_status_check;
alter table public.admin_ingestion_schedules
    add constraint admin_ingestion_schedules_last_status_check
    check (last_status is null or last_status in ('completed','failed','skipped'));

-- Lo scheduler resta uno: il backend prende le ricerche scientifiche, il lavoro su GitHub le
-- zone e i paesi. Senza p_engine prende tutto, come prima. Una zona senza fonte serve solo agli
-- eventi: non ha luoghi da importare.
drop function if exists public.admin_claim_due_schedules(integer);
create or replace function public.admin_claim_due_schedules(
    limit_count integer default 10, p_engine text default null
)
returns setof public.admin_ingestion_schedules
language plpgsql
security invoker
set search_path = public, extensions
as $$
begin
    return query
    with due as (
        select id
        from public.admin_ingestion_schedules
        where enabled = true
          and next_run_at <= now()
          and (p_engine is null or (engine = p_engine and (
              engine <> 'geographic' or coalesce(payload ->> 'source_key', '') <> ''
          )))
          and (locked_at is null or locked_at < now() - interval '2 hours')
        order by next_run_at asc
        for update skip locked
        limit greatest(coalesce(limit_count,10),1)
    )
    update public.admin_ingestion_schedules s
    set locked_at = now()
    from due
    where s.id = due.id
    returning s.*;
end;
$$;
revoke all on function public.admin_claim_due_schedules(integer, text)
    from public, anon, authenticated;
grant execute on function public.admin_claim_due_schedules(integer, text) to service_role;

-- C'è almeno un paese o una zona da importare adesso?
create or replace function public.place_import_due()
returns boolean
language sql
stable
security invoker
set search_path = ''
as $$
    select exists (
        select 1 from public.admin_ingestion_schedules s
        where s.enabled and s.engine = 'geographic' and s.next_run_at <= now()
          and coalesce(s.payload ->> 'source_key', '') <> ''
          and (s.locked_at is null or s.locked_at < now() - interval '2 hours')
    )
$$;
revoke all on function public.place_import_due() from public, anon, authenticated;
grant execute on function public.place_import_due() to service_role;

-- Quanti utenti con una posizione salvata sono fuori da ogni zona accesa: solo il numero.
create or replace function public.place_users_outside_zones()
returns integer
language sql
stable
security invoker
set search_path = ''
as $$
    select count(*)::integer
    from (
        select coalesce(l.home_latitude, l.current_latitude) as lat,
               coalesce(l.home_longitude, l.current_longitude) as lon
        from public.user_locations l
    ) o
    where o.lat is not null and o.lon is not null
      and not exists (
          select 1 from public.admin_ingestion_schedules s
          where s.enabled and s.engine = 'geographic' and s.payload ? 'radius_km'
            -- Emisenoverso, con il raggio medio della Terra in km.
            and 2 * 6371.0088 * asin(least(1, sqrt(
                    power(sin(radians(o.lat - (s.payload ->> 'latitude')::double precision) / 2), 2)
                    + cos(radians((s.payload ->> 'latitude')::double precision)) * cos(radians(o.lat))
                      * power(sin(radians(o.lon - (s.payload ->> 'longitude')::double precision) / 2), 2)
                ))) <= (s.payload ->> 'radius_km')::double precision
      )
$$;
revoke all on function public.place_users_outside_zones() from public, anon, authenticated;
grant execute on function public.place_users_outside_zones() to service_role;

-- I file di Geofabrik, TUTTI SPENTI: il 30/12/2026 il robots.txt di download.geofabrik.de, letto dal
-- nostro controllo, vietava questi indirizzi (il 26/11/2026 risultavano ammessi). Restano come elenco:
-- si accendono solo con un permesso scritto, oppure si sostituisce l'indirizzo con un'altra fonte dal
-- pannello. Azzorre e Canarie non sono nei file di Portogallo e Spagna. Una fonte già presente non si tocca.
insert into public.place_sources
    (key, name, kind, country, whole_country, url, license, terms_url, terms_status, checked_on, enabled)
values
    ('geofabrik-it', 'Geofabrik: Italia', 'file', 'IT', true, 'https://download.geofabrik.de/europe/italy-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-de', 'Geofabrik: Germania', 'file', 'DE', true, 'https://download.geofabrik.de/europe/germany-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-fr', 'Geofabrik: Francia', 'file', 'FR', true, 'https://download.geofabrik.de/europe/france-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-es', 'Geofabrik: Spagna', 'file', 'ES', true, 'https://download.geofabrik.de/europe/spain-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-gb', 'Geofabrik: Regno Unito', 'file', 'GB', true, 'https://download.geofabrik.de/europe/united-kingdom-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-au', 'Geofabrik: Australia', 'file', 'AU', true, 'https://download.geofabrik.de/australia-oceania/australia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-al', 'Geofabrik: Albania', 'file', 'AL', true, 'https://download.geofabrik.de/europe/albania-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-ad', 'Geofabrik: Andorra', 'file', 'AD', true, 'https://download.geofabrik.de/europe/andorra-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-at', 'Geofabrik: Austria', 'file', 'AT', true, 'https://download.geofabrik.de/europe/austria-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-by', 'Geofabrik: Bielorussia', 'file', 'BY', true, 'https://download.geofabrik.de/europe/belarus-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-be', 'Geofabrik: Belgio', 'file', 'BE', true, 'https://download.geofabrik.de/europe/belgium-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-ba', 'Geofabrik: Bosnia ed Erzegovina', 'file', 'BA', true, 'https://download.geofabrik.de/europe/bosnia-herzegovina-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-bg', 'Geofabrik: Bulgaria', 'file', 'BG', true, 'https://download.geofabrik.de/europe/bulgaria-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-hr', 'Geofabrik: Croazia', 'file', 'HR', true, 'https://download.geofabrik.de/europe/croatia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-cy', 'Geofabrik: Cipro', 'file', 'CY', true, 'https://download.geofabrik.de/europe/cyprus-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-cz', 'Geofabrik: Cechia', 'file', 'CZ', true, 'https://download.geofabrik.de/europe/czech-republic-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-dk', 'Geofabrik: Danimarca', 'file', 'DK', true, 'https://download.geofabrik.de/europe/denmark-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-ee', 'Geofabrik: Estonia', 'file', 'EE', true, 'https://download.geofabrik.de/europe/estonia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-fo', 'Geofabrik: Isole Faroe', 'file', 'FO', true, 'https://download.geofabrik.de/europe/faroe-islands-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-fi', 'Geofabrik: Finlandia', 'file', 'FI', true, 'https://download.geofabrik.de/europe/finland-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-ge', 'Geofabrik: Georgia', 'file', 'GE', true, 'https://download.geofabrik.de/europe/georgia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-gr', 'Geofabrik: Grecia', 'file', 'GR', true, 'https://download.geofabrik.de/europe/greece-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-hu', 'Geofabrik: Ungheria', 'file', 'HU', true, 'https://download.geofabrik.de/europe/hungary-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-is', 'Geofabrik: Islanda', 'file', 'IS', true, 'https://download.geofabrik.de/europe/iceland-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-ie', 'Geofabrik: Irlanda', 'file', 'IE', true, 'https://download.geofabrik.de/europe/ireland-and-northern-ireland-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-im', 'Geofabrik: Isola di Man', 'file', 'IM', true, 'https://download.geofabrik.de/europe/isle-of-man-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-xk', 'Geofabrik: Kosovo', 'file', 'XK', true, 'https://download.geofabrik.de/europe/kosovo-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-lv', 'Geofabrik: Lettonia', 'file', 'LV', true, 'https://download.geofabrik.de/europe/latvia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-li', 'Geofabrik: Liechtenstein', 'file', 'LI', true, 'https://download.geofabrik.de/europe/liechtenstein-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-lt', 'Geofabrik: Lituania', 'file', 'LT', true, 'https://download.geofabrik.de/europe/lithuania-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-lu', 'Geofabrik: Lussemburgo', 'file', 'LU', true, 'https://download.geofabrik.de/europe/luxembourg-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-mk', 'Geofabrik: Macedonia del Nord', 'file', 'MK', true, 'https://download.geofabrik.de/europe/macedonia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-mt', 'Geofabrik: Malta', 'file', 'MT', true, 'https://download.geofabrik.de/europe/malta-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-md', 'Geofabrik: Moldavia', 'file', 'MD', true, 'https://download.geofabrik.de/europe/moldova-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-mc', 'Geofabrik: Monaco', 'file', 'MC', true, 'https://download.geofabrik.de/europe/monaco-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-me', 'Geofabrik: Montenegro', 'file', 'ME', true, 'https://download.geofabrik.de/europe/montenegro-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-nl', 'Geofabrik: Paesi Bassi', 'file', 'NL', true, 'https://download.geofabrik.de/europe/netherlands-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-no', 'Geofabrik: Norvegia', 'file', 'NO', true, 'https://download.geofabrik.de/europe/norway-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-pl', 'Geofabrik: Polonia', 'file', 'PL', true, 'https://download.geofabrik.de/europe/poland-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-pt', 'Geofabrik: Portogallo', 'file', 'PT', true, 'https://download.geofabrik.de/europe/portugal-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-ro', 'Geofabrik: Romania', 'file', 'RO', true, 'https://download.geofabrik.de/europe/romania-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-rs', 'Geofabrik: Serbia', 'file', 'RS', true, 'https://download.geofabrik.de/europe/serbia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-sk', 'Geofabrik: Slovacchia', 'file', 'SK', true, 'https://download.geofabrik.de/europe/slovakia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-si', 'Geofabrik: Slovenia', 'file', 'SI', true, 'https://download.geofabrik.de/europe/slovenia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-se', 'Geofabrik: Svezia', 'file', 'SE', true, 'https://download.geofabrik.de/europe/sweden-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-ch', 'Geofabrik: Svizzera', 'file', 'CH', true, 'https://download.geofabrik.de/europe/switzerland-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-tr', 'Geofabrik: Turchia', 'file', 'TR', true, 'https://download.geofabrik.de/europe/turkey-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-ua', 'Geofabrik: Ucraina', 'file', 'UA', true, 'https://download.geofabrik.de/europe/ukraine-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-pt-azzorre', 'Geofabrik: Azzorre', 'file', 'PT', false, 'https://download.geofabrik.de/europe/azores-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false),
    ('geofabrik-es-canarie', 'Geofabrik: Canarie', 'file', 'ES', false, 'https://download.geofabrik.de/africa/canary-islands-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'denied', '2026-12-30', false)
on conflict (key) do nothing;

-- Overture Maps: la fonte in uso (licenze lette il 14/10/2026; nessun robots.txt sul bucket pubblico il
-- 30/12/2026). Un paese si aggiunge con una riga dal pannello.
insert into public.place_sources
    (key, name, kind, country, whole_country, url, license, terms_url, terms_status, checked_on, enabled)
values
    ('overture-al', 'Overture: Albania', 'overture', 'AL', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-ad', 'Overture: Andorra', 'overture', 'AD', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-au', 'Overture: Australia', 'overture', 'AU', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-at', 'Overture: Austria', 'overture', 'AT', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-be', 'Overture: Belgio', 'overture', 'BE', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-by', 'Overture: Bielorussia', 'overture', 'BY', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-ba', 'Overture: Bosnia ed Erzegovina', 'overture', 'BA', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-bg', 'Overture: Bulgaria', 'overture', 'BG', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-cz', 'Overture: Cechia', 'overture', 'CZ', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-cy', 'Overture: Cipro', 'overture', 'CY', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-hr', 'Overture: Croazia', 'overture', 'HR', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-dk', 'Overture: Danimarca', 'overture', 'DK', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-ee', 'Overture: Estonia', 'overture', 'EE', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-fi', 'Overture: Finlandia', 'overture', 'FI', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-fr', 'Overture: Francia', 'overture', 'FR', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-ge', 'Overture: Georgia', 'overture', 'GE', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-de', 'Overture: Germania', 'overture', 'DE', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-gi', 'Overture: Gibilterra', 'overture', 'GI', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-gr', 'Overture: Grecia', 'overture', 'GR', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-gg', 'Overture: Guernsey', 'overture', 'GG', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-ie', 'Overture: Irlanda', 'overture', 'IE', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-is', 'Overture: Islanda', 'overture', 'IS', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-im', 'Overture: Isola di Man', 'overture', 'IM', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-fo', 'Overture: Isole Faroe', 'overture', 'FO', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-it', 'Overture: Italia', 'overture', 'IT', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-je', 'Overture: Jersey', 'overture', 'JE', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-xk', 'Overture: Kosovo', 'overture', 'XK', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-lv', 'Overture: Lettonia', 'overture', 'LV', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-li', 'Overture: Liechtenstein', 'overture', 'LI', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-lt', 'Overture: Lituania', 'overture', 'LT', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-lu', 'Overture: Lussemburgo', 'overture', 'LU', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-mk', 'Overture: Macedonia del Nord', 'overture', 'MK', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-mt', 'Overture: Malta', 'overture', 'MT', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-md', 'Overture: Moldavia', 'overture', 'MD', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-mc', 'Overture: Monaco', 'overture', 'MC', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-me', 'Overture: Montenegro', 'overture', 'ME', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-no', 'Overture: Norvegia', 'overture', 'NO', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-nl', 'Overture: Paesi Bassi', 'overture', 'NL', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-pl', 'Overture: Polonia', 'overture', 'PL', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-pt', 'Overture: Portogallo', 'overture', 'PT', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-gb', 'Overture: Regno Unito', 'overture', 'GB', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-ro', 'Overture: Romania', 'overture', 'RO', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-ru', 'Overture: Russia', 'overture', 'RU', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-sm', 'Overture: San Marino', 'overture', 'SM', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-rs', 'Overture: Serbia', 'overture', 'RS', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-sk', 'Overture: Slovacchia', 'overture', 'SK', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-si', 'Overture: Slovenia', 'overture', 'SI', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-es', 'Overture: Spagna', 'overture', 'ES', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-us', 'Overture: Stati Uniti', 'overture', 'US', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-pr', 'Overture: Porto Rico', 'overture', 'PR', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-gu', 'Overture: Guam', 'overture', 'GU', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-vi', 'Overture: Isole Vergini americane', 'overture', 'VI', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-se', 'Overture: Svezia', 'overture', 'SE', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-ch', 'Overture: Svizzera', 'overture', 'CH', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-tr', 'Overture: Turchia', 'overture', 'TR', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-ua', 'Overture: Ucraina', 'overture', 'UA', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true),
    ('overture-hu', 'Overture: Ungheria', 'overture', 'HU', true, 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com', 'CDLA-Permissive-2.0, Apache-2.0, CC0-1.0', 'https://docs.overturemaps.org/attribution/', 'allowed', '2026-12-30', true)
on conflict (key) do nothing;
