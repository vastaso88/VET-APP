-- Libreria delle fonti di eventi, gestita dal pannello admin (30 dicembre 2026, issue #148).
-- Idempotente. Va eseguito PRIMA del rilascio del codice; senza, la pagina «Fonti eventi» del
-- pannello lo dice e l'import dalle fonti si ferma.
-- Annullare: drop function public.event_import_zones();
--            drop table public.event_import_settings, public.event_sources;

-- Tabelle INTERNE del team, senza dati di utenti: solo service_role.
create table if not exists public.event_sources (
    key text primary key check (key ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
    name text not null,
    kind text not null check (kind in
        ('federation','fair','municipality','tourism_board','open_data','association','other')),
    format text not null default 'manual' check (format in ('ical','json','csv','manual')),
    countries text[] not null check (cardinality(countries) > 0),
    page_url text not null,
    feed_url text,
    license text not null default '',
    terms_url text,
    terms_status text not null default 'to_check'
        check (terms_status in ('to_check','allowed','denied')),
    checked_on date,
    keywords text[] not null default '{}',
    only_pets boolean not null default false,
    mapping jsonb not null default '{}'::jsonb,
    defaults jsonb not null default '{}'::jsonb,
    notes text not null default '',
    interval_hours integer not null check (interval_hours between 1 and 8760),
    enabled boolean not null default false,
    next_run_at timestamptz,
    last_run_at timestamptz,
    last_status text check (last_status is null or last_status in ('completed','failed','stopped')),
    last_error text,
    last_event_count integer,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    -- Una fonte si accende solo dopo che una persona ha letto robots.txt e termini.
    constraint event_sources_enabled_only_if_allowed check (
        not enabled or (
            terms_status = 'allowed' and checked_on is not null
            and feed_url is not null and format <> 'manual'
        )
    )
);
alter table public.event_sources enable row level security;
revoke all on public.event_sources from public, anon, authenticated;
grant select, insert, update on public.event_sources to service_role;

-- Parole che escludono un evento (circo, rettili...): modificabili dal pannello.
create table if not exists public.event_import_settings (
    id boolean primary key default true check (id),
    excluded_words text[] not null default '{}',
    updated_at timestamptz not null default now()
);
alter table public.event_import_settings enable row level security;
revoke all on public.event_import_settings from public, anon, authenticated;
grant select, insert, update on public.event_import_settings to service_role;

-- Le zone sono le programmazioni geografiche accese del pannello («Ingestion jobs»), con il LORO
-- raggio: qui non c'è nessun raggio. `has_users` dice se dentro abita almeno un utente: il
-- confronto si fa nel database, nessuna posizione di utenti esce. Solo service_role.
drop function if exists public.event_import_zones();
create or replace function public.event_import_zones()
returns table (
    id text, name text, latitude double precision, longitude double precision,
    radius_km double precision, has_users boolean
)
language sql
stable
security invoker
set search_path = ''
as $$
    with zones as (
        select s.id::text as id, s.name,
               (s.payload ->> 'latitude')::double precision as lat,
               (s.payload ->> 'longitude')::double precision as lon,
               (s.payload ->> 'radius_km')::double precision as radius
        from public.admin_ingestion_schedules s
        where s.enabled and s.engine = 'geographic'
          -- Le righe «paese intero» non hanno un raggio: valgono solo per i luoghi.
          and s.payload ? 'radius_km'
    ),
    owners as (
        select coalesce(l.home_latitude, l.current_latitude) as lat,
               coalesce(l.home_longitude, l.current_longitude) as lon
        from public.user_locations l
    )
    select z.id, z.name, z.lat, z.lon, z.radius,
           exists (
               select 1 from owners o
               where o.lat is not null and o.lon is not null
                 -- Formula dell'emisenoverso, con il raggio medio della Terra in km.
                 and 2 * 6371.0088 * asin(least(1, sqrt(
                         power(sin(radians(o.lat - z.lat) / 2), 2)
                         + cos(radians(z.lat)) * cos(radians(o.lat))
                           * power(sin(radians(o.lon - z.lon) / 2), 2)
                     ))) <= z.radius
           )
    from zones z
$$;
revoke all on function public.event_import_zones() from public, anon, authenticated;
grant execute on function public.event_import_zones() to service_role;

-- Valori di partenza, poi si cambiano dal pannello: un secondo lancio non li tocca.
insert into public.event_import_settings (id, excluded_words) values (true,
    array['circo','circus','cirque','zirkus','zoo','safari','corrida','rodeo','rettil*','reptil*',
          'esotic*','exotic*','exotique*','exoten*'])
on conflict (id) do nothing;

-- Fonti candidate trovate il 30/12/2026 come dati di partenza: tutte spente,
-- da modificare solo nel pannello.
-- Una fonte già presente non si tocca.
insert into public.event_sources
    (key, name, kind, format, countries, page_url, feed_url, license, terms_status, checked_on,
     keywords, only_pets, defaults, notes, interval_hours)
values
    ('fci-cacib', 'FCI: calendario delle esposizioni internazionali', 'federation', 'manual', array['IT','FR','DE','ES','AT','BE','CH','NL','LU','DK','SE','NO','FI','IE','PT','PL','CZ','SK','HU','SI','HR','RO','GR']::text[], 'https://www.fci.be/en/Shows-43.html', null, '', 'to_check', null, '{}'::text[], true, '{}'::jsonb, 'Calendario in PDF, per anno. Da leggere a mano: gli eventi vanno nei file curati.', 168),
    ('fife-mostre-feline', 'FIFe: mostre feline', 'federation', 'manual', array['IT','FR','DE','ES','AT','BE','CH','NL','LU','DK','SE','NO','FI','IE','PT','PL','CZ','SK','HU','SI','HR','RO','GR']::text[], 'https://fifeweb.org/', null, '', 'to_check', null, '{}'::text[], true, '{}'::jsonb, 'Mostre feline dei paesi membri. Formato e termini da leggere.', 168),
    ('tica-cat-shows', 'TICA: mostre feline', 'federation', 'manual', array['IT','FR','DE','ES','AT','BE','CH','NL','GB','US']::text[], 'https://tica.org/', null, '', 'to_check', null, '{}'::text[], true, '{}'::jsonb, 'Mostre feline in Europa e America. Indirizzo del calendario, formato e termini da leggere.', 168),
    ('nl-utrecht-eventi', 'Comune di Utrecht: calendario eventi', 'municipality', 'csv', array['NL']::text[], 'https://data.overheid.nl/dataset/utrecht-evenementen', 'https://data.utrecht.nl/sites/default/files/open-data/evenementenkalender.csv', 'CC0 1.0', 'to_check', null, array['hond*','kat','katten*','kattenshow*','huisdier*','puppy*']::text[], false, '{"city": "Utrecht", "latitude": "52.0907", "longitude": "5.1214", "organizer_name": "Gemeente Utrecht", "page_url": "https://data.overheid.nl/dataset/utrecht-evenementen"}'::jsonb, 'Dati aperti. Aggiornamento del file e nomi delle colonne da verificare.', 168),
    ('nl-nimega-eventi', 'Comune di Nimega: eventi', 'municipality', 'json', array['NL']::text[], 'https://data.overheid.nl/dataset/odn-evenementen', 'https://open.nijmegen.nl/eapi/nijmegen/dwh/open-dataportaal/evenementen?formaat=json', '', 'to_check', null, array['hond*','kat','katten*','kattenshow*','huisdier*','puppy*']::text[], false, '{"city": "Nijmegen", "latitude": "51.8426", "longitude": "5.8546", "organizer_name": "Gemeente Nijmegen", "page_url": "https://data.overheid.nl/dataset/odn-evenementen"}'::jsonb, 'La scheda dice CC BY-NC (uso non commerciale), i singoli file CC BY: da chiarire prima di attivarla.', 168),
    ('nl-raad-van-beheer', 'Raad van Beheer: esposizioni e gare cinofile', 'federation', 'manual', array['NL']::text[], 'https://www.houdenvanhonden.nl/', null, '', 'to_check', null, '{}'::text[], true, '{}'::jsonb, 'Ente cinofilo olandese. Calendario e termini da leggere.', 168),
    ('fr-datatourisme', 'DATAtourisme: feste e manifestazioni', 'tourism_board', 'manual', array['FR']::text[], 'https://www.data.gouv.fr/datasets/datatourisme-la-plateforme-nationale-des-donnees-touristiques', null, 'Licence Ouverte 2.0', 'to_check', null, array['chien*','chat','chats','canin*','félin*','animaux de compagnie','adoption animaux']::text[], false, '{}'::jsonb, 'Eventi di tutta la Francia, dati aperti. Esportazione CSV pubblica, API con chiave: scegliere il file da leggere.', 168),
    ('fr-openagenda', 'OpenAgenda: eventi pubblici', 'open_data', 'manual', array['FR']::text[], 'https://data.gouv.fr/en/datasets/public-events-openagenda', null, 'Licence Ouverte 2.0', 'to_check', null, array['chien*','chat','chats','canin*','félin*','animaux de compagnie','adoption animaux']::text[], false, '{}'::jsonb, 'Agende di molti Comuni francesi. Scegliere le agende e il formato (iCal, JSON o CSV).', 168),
    ('fr-grand-paris-seine-ouest', 'Grand Paris Seine Ouest: agenda', 'municipality', 'ical', array['FR']::text[], 'https://data.gouv.fr/en/datasets/evenements-de-gpso-publies-sur-open-agenda', 'https://data.seineouest.fr/explore/dataset/openagenda-gpso/download/?format=ics&timezone=Europe/Berlin&lang=fr', 'Licence Ouverte', 'to_check', null, array['chien*','chat','chats','canin*','félin*','animaux de compagnie','adoption animaux']::text[], false, '{"region": "Île-de-France", "latitude": "48.8230", "longitude": "2.2530", "page_url": "https://data.gouv.fr/en/datasets/evenements-de-gpso-publies-sur-open-agenda"}'::jsonb, 'Calendario iCal: è il formato già letto dal programma.', 168),
    ('fr-loof', 'LOOF: esposizioni feline', 'federation', 'manual', array['FR']::text[], 'https://bis.loof.asso.fr/expos/expositions-en.php', null, '', 'to_check', null, '{}'::text[], true, '{}'::jsonb, 'Calendario ufficiale francese delle mostre feline. Termini da leggere.', 168),
    ('de-knowledge-graph', 'Ente tedesco del turismo: Knowledge Graph', 'tourism_board', 'manual', array['DE']::text[], 'https://www.germany.travel/en/trade/open-data.html', null, '', 'to_check', null, array['hund*','*hund','katze*','haustier*','tierheim*','welpen*']::text[], false, '{}'::jsonb, 'Eventi dei 16 Länder. Ogni scheda ha la propria licenza, spesso CC BY-SA: da filtrare.', 168),
    ('de-ruhr-eventi', 'Metropole Ruhr: manifestazioni', 'tourism_board', 'manual', array['DE']::text[], 'https://ckan.open.nrw.de/en/dataset/open-data-finder-rtg-veranstaltungen-rvr', null, '', 'to_check', null, array['hund*','*hund','katze*','haustier*','tierheim*','welpen*']::text[], false, '{"region": "Nordrhein-Westfalen"}'::jsonb, 'Dati aperti. Licenza e file da leggere.', 168),
    ('de-vdh', 'VDH: esposizioni canine', 'federation', 'manual', array['DE']::text[], 'https://www.vdh.de/ausstellungen/', null, '', 'to_check', null, '{}'::text[], true, '{}'::jsonb, 'Già usato per gli eventi inseriti a mano.', 168),
    ('it-emilia-romagna-turismo', 'Emilia-Romagna Turismo: eventi', 'tourism_board', 'manual', array['IT']::text[], 'https://emiliaromagnaturismo.it/en/open-data', null, 'CC BY', 'to_check', null, array['cane','cani','cinofil*','gatto','gatti','felin*','animali domestici','quattro zampe','adozione animali']::text[], false, '{"region": "Emilia-Romagna"}'::jsonb, 'Eventi attivi in regione, uso commerciale ammesso citando la fonte. Indirizzo esatto da prendere dalla documentazione.', 168),
    ('it-alto-adige-open-data-hub', 'Open Data Hub Alto Adige: eventi', 'tourism_board', 'manual', array['IT']::text[], 'https://docs.opendatahub.bz.it/', null, '', 'to_check', null, array['cane','cani','cinofil*','gatto','gatti','felin*','animali domestici','quattro zampe','adozione animali','hund*','*hund','katze*','haustier*','tierheim*','welpen*']::text[], false, '{"region": "Trentino-Alto Adige"}'::jsonb, 'JSON pubblico. Licenza per singolo dato: parte CC0, parte riservata.', 168),
    ('it-umbria-eventi', 'Regione Umbria: eventi e manifestazioni', 'tourism_board', 'manual', array['IT']::text[], 'https://odn.regione.umbria.it/dataset/eventi', null, '', 'to_check', null, array['cane','cani','cinofil*','gatto','gatti','felin*','animali domestici','quattro zampe','adozione animali']::text[], false, '{"region": "Umbria"}'::jsonb, 'JSON e CSV. Licenza e aggiornamento da leggere.', 168),
    ('it-enci', 'ENCI: esposizioni e raduni', 'federation', 'manual', array['IT']::text[], 'https://www.enci.it/', null, '', 'to_check', null, '{}'::text[], true, '{}'::jsonb, 'Nessun calendario leggibile dal programma: eventi singoli nei file curati, o richiesta scritta.', 168),
    ('es-madrid-agenda', 'Comune di Madrid: agenda di attività ed eventi', 'municipality', 'csv', array['ES']::text[], 'https://datos.madrid.es/en/dataset/300107-0-agenda-actividades-eventos', 'https://datos.madrid.es/en/dataset/300107-0-agenda-actividades-eventos/resource/300107-2-agenda-actividades-eventos-csv/download/300107-2-agenda-actividades-eventos-csv.csv', 'CC BY 4.0 - Ayuntamiento de Madrid', 'to_check', null, array['perro*','gato*','canin*','felin*','mascota*','adopción animal*']::text[], false, '{"city": "Madrid", "region": "Comunidad de Madrid", "latitude": "40.4168", "longitude": "-3.7038", "organizer_name": "Ayuntamiento de Madrid", "page_url": "https://datos.madrid.es/en/dataset/300107-0-agenda-actividades-eventos"}'::jsonb, 'Nomi delle colonne da verificare.', 168),
    ('es-barcellona-agenda', 'Comune di Barcellona: agenda', 'municipality', 'manual', array['ES']::text[], 'https://datos.gob.es/es/catalogo/l01080193-listado-de-eventos-diarios-de-la-ciudad-de-barcelona', null, '', 'to_check', null, array['perro*','gato*','canin*','felin*','mascota*','adopción animal*','gos','gossos']::text[], false, '{"city": "Barcelona", "region": "Cataluña", "latitude": "41.3874", "longitude": "2.1686"}'::jsonb, 'Dati aperti. File e licenza da leggere.', 168),
    ('be-uitdatabank', 'UiTdatabank: eventi in Fiandre e a Bruxelles', 'open_data', 'manual', array['BE']::text[], 'https://www.vlaanderen.be/statistiek-vlaanderen/cultuur-en-vrije-tijd/cultuur-en-vrijetijdsaanbod', null, '', 'to_check', null, array['hond*','kat','katten*','kattenshow*','huisdier*','puppy*','chien*','chat','chats','canin*','félin*','animaux de compagnie','adoption animaux']::text[], false, '{}'::jsonb, 'Oltre 280.000 eventi nel 2025. Condizioni di accesso da chiedere a publiq.', 168),
    ('fi-helsinki-linked-events', 'Comune di Helsinki: Linked Events', 'municipality', 'manual', array['FI']::text[], 'https://api.hel.fi/linkedevents/v1/', null, 'CC BY 4.0', 'to_check', null, array['koira*','kissa*','lemmik*']::text[], false, '{"city": "Helsinki", "latitude": "60.1699", "longitude": "24.9384", "organizer_name": "Helsingin kaupunki"}'::jsonb, 'API pubblica in JSON. Filtri e nomi dei campi da verificare.', 168),
    ('fi-espoo-linked-events', 'Comune di Espoo: Linked Events', 'municipality', 'manual', array['FI']::text[], 'https://hri.fi/data/en/dataset/espoon-tapahtumarajapinta', null, 'CC BY 4.0', 'to_check', null, array['koira*','kissa*','lemmik*']::text[], false, '{"city": "Espoo", "latitude": "60.2055", "longitude": "24.6559"}'::jsonb, 'Come Helsinki.', 168),
    ('gb-fosse-data', 'Fosse Data: esposizioni canine', 'other', 'manual', array['GB']::text[], 'https://www.fossedata.co.uk/shows/', null, '', 'to_check', null, '{}'::text[], true, '{}'::jsonb, 'Elenco di esposizioni canine britanniche, società privata. Termini da leggere.', 168),
    ('gb-royal-kennel-club', 'Royal Kennel Club: Find a Show', 'federation', 'manual', array['GB']::text[], 'https://www.thekennelclub.org.uk/FAS', null, '', 'denied', '2026-12-23'::date, '{}'::text[], true, '{}'::jsonb, 'I termini vietano i mezzi automatici: solo inserimento a mano o permesso scritto.', 168),
    ('au-dogs-australia', 'Dogs Australia: esposizioni internazionali', 'federation', 'manual', array['AU']::text[], 'https://www.dogsaustralia.org.au/members/events/fci-international-shows-cacib', null, '', 'to_check', null, '{}'::text[], true, '{}'::jsonb, 'Già usato per gli eventi inseriti a mano, con le regole del ponte (fino al 31 marzo 2027).', 168)
on conflict (key) do nothing;
