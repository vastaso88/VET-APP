-- Luoghi solo a zone, fonti gestite dal pannello admin e «bolla» all'apertura dell'app
-- (31 dicembre 2026, issue #148). Idempotente. Va eseguito DOPO 20261230190000_event_sources.sql
-- e PRIMA del rilascio del codice; il codice precedente continua a funzionare.
-- Non cancella e non modifica nessun luogo già importato.
-- Annullare (dopo aver annullato il codice):
--   drop function public.place_import_due(), public.place_users_outside_zones(),
--       public.place_bubble_claim(text, integer),
--       public.place_zones_at(double precision, double precision);
--   drop table public.place_bubble_usage, public.place_zones, public.place_import_settings,
--       public.place_sources;
--   alter table public.radar_places_osm drop column source_key;
--   poi rieseguire admin_claim_due_schedules(integer) da supabase_schema.sql precedente.

-- Tabelle INTERNE del team, senza dati di utenti: solo service_role.
-- kind 'file': estratto OpenStreetMap (.osm.pbf) letto dal lavoro su GitHub, per le zone.
-- kind 'live': server con l'interfaccia Overpass, chiesto dal backend, per la bolla.
create table if not exists public.place_sources (
    key text primary key check (key ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
    name text not null,
    kind text not null check (kind in ('file','live')),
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
    constraint place_sources_file_has_country check (kind <> 'file' or country is not null),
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
insert into public.place_import_settings (id) values (true) on conflict (id) do nothing;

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
-- zone. Senza p_engine prende tutto, come prima.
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
          and (p_engine is null or engine = p_engine)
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

-- C'è almeno una zona da importare adesso?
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
          where s.enabled and s.engine = 'geographic'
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

-- Gli estratti già in uso, ora modificabili dal pannello (robots.txt e pagina d'uso di
-- download.geofabrik.de letti il 26/11/2026). Senza una zona non si scarica nulla. Una fonte già
-- presente non si tocca.
insert into public.place_sources
    (key, name, kind, country, whole_country, url, license, terms_url, terms_status, checked_on, enabled)
values
    ('geofabrik-it', 'Geofabrik: Italia', 'file', 'IT', true, 'https://download.geofabrik.de/europe/italy-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'allowed', '2026-11-26', true),
    ('geofabrik-de', 'Geofabrik: Germania', 'file', 'DE', true, 'https://download.geofabrik.de/europe/germany-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'allowed', '2026-11-26', true),
    ('geofabrik-fr', 'Geofabrik: Francia', 'file', 'FR', true, 'https://download.geofabrik.de/europe/france-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'allowed', '2026-11-26', true),
    ('geofabrik-es', 'Geofabrik: Spagna', 'file', 'ES', true, 'https://download.geofabrik.de/europe/spain-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'allowed', '2026-11-26', true),
    ('geofabrik-gb', 'Geofabrik: Regno Unito', 'file', 'GB', true, 'https://download.geofabrik.de/europe/united-kingdom-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'allowed', '2026-11-26', true),
    ('geofabrik-au', 'Geofabrik: Australia', 'file', 'AU', true, 'https://download.geofabrik.de/australia-oceania/australia-latest.osm.pbf', 'ODbL 1.0', 'https://download.geofabrik.de/technical.html', 'allowed', '2026-11-26', true)
on conflict (key) do nothing;
