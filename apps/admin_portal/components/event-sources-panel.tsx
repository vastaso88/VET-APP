"use client";

import Link from "next/link";
import { useState, useTransition } from "react";
import { saveImportSettings, saveSource } from "../app/data/events/actions";
import {
  eventCountryName,
  formatLabels,
  fromPairs,
  kindLabels,
  termsLabels,
  toList,
  toPairs,
  type EventSource,
  type EventSourceFormat,
  type EventSourceInput,
  type EventSourceLibrary,
  type EventTermsStatus,
} from "../lib/event-sources";

const emptySource: EventSourceInput = {
  key: "", name: "", kind: "municipality", format: "manual", countries: [], page_url: "",
  feed_url: null, license: "", terms_url: null, terms_status: "to_check", checked_on: null,
  keywords: [], only_pets: false, mapping: {}, defaults: {}, notes: "",
  interval_hours: null, enabled: false,
};

const day = (value: string) =>
  new Intl.DateTimeFormat("it-IT", { dateStyle: "medium", timeZone: "Europe/Rome" }).format(new Date(value));

function lastRun(source: EventSource): string {
  if (!source.last_run_at) return "Mai letta";
  const when = day(source.last_run_at);
  if (source.last_status === "completed") return `${source.last_event_count ?? 0} eventi, ${when}`;
  return `${source.last_status === "stopped" ? "Fermata" : "Non riuscita"}, ${when}`;
}

export function EventSourcesPanel({ library }: { library: EventSourceLibrary }) {
  const [country, setCountry] = useState("");
  const [editing, setEditing] = useState<EventSourceInput | null>(null);
  const uncovered = library.countries.filter((item) => item.upcoming_events === 0);
  const shown = library.sources.filter((item) => !country || item.countries.includes(country));

  return (
    <>
      <div className="metric-grid">
        <article className="metric-card">
          <span>Fonti attive</span>
          <strong>{library.sources.filter((item) => item.enabled).length}</strong>
          <small>su {library.sources.length} in libreria</small>
        </article>
        <article className="metric-card">
          <span>Paesi senza eventi</span>
          <strong>{uncovered.length}</strong>
          <small>su {library.countries.length}</small>
        </article>
        <article className="metric-card">
          <span>Zone attive con utenti</span>
          <strong>{library.zones.filter((zone) => zone.has_users).length}</strong>
          <small>su {library.zones.length} programmazioni geografiche attive</small>
        </article>
      </div>

      <section className="panel">
        <div className="panel-heading"><h2>Zone e raggio</h2></div>
        <p className="muted">
          Sono le programmazioni geografiche di <Link href="/jobs">Ingestion jobs</Link>: zona e raggio
          si cambiano lì e valgono sia per i luoghi sia per gli eventi. Dove non abita nessun utente non
          si importano eventi.
        </p>
        {library.zones.length === 0 ? (
          <p>Nessuna zona attiva: finché non ne crei una, l&apos;import non legge nessuna fonte.</p>
        ) : (
          <div className="data-table event-countries-table">
            <div className="table-row table-head">
              <span>Zona</span><span>Raggio</span><span>Utenti</span><span>Eventi in arrivo</span>
            </div>
            {library.zones.map((zone, index) => (
              <div className="table-row" key={`${zone.name}-${index}`}>
                <strong>{zone.name}</strong>
                <span>{zone.radius_km} km</span>
                <span>{zone.has_users ? "Sì" : "Nessuno"}</span>
                <span>{zone.upcoming_events || "Nessuno"}</span>
              </div>
            ))}
          </div>
        )}
      </section>

      <ExcludedWordsForm words={library.settings.excluded_words} />

      <section className="panel">
        <div className="panel-heading"><h2>Copertura per paese</h2></div>
        <div className="data-table event-countries-table">
          <div className="table-row table-head">
            <span>Paese</span><span>Fonti attive</span><span>In libreria</span><span>Eventi in arrivo</span>
          </div>
          {library.countries.map((item) => (
            <div className="table-row" key={item.code}>
              <strong>{eventCountryName(item.code)}</strong>
              <span>{item.active_sources}</span>
              <span>{item.sources}</span>
              <span>{item.upcoming_events || "Nessuno"}</span>
            </div>
          ))}
        </div>
      </section>

      <section className="panel">
        <div className="panel-heading">
          <h2>Libreria delle fonti</h2>
          <button type="button" className="primary-button" onClick={() => setEditing(emptySource)}>
            Aggiungi fonte
          </button>
        </div>
        <div className="event-source-form">
          <label>
            Paese
            <select value={country} onChange={(event) => setCountry(event.target.value)}>
              <option value="">Tutti</option>
              {library.countries.map((item) => (
                <option key={item.code} value={item.code}>{eventCountryName(item.code)}</option>
              ))}
            </select>
          </label>
        </div>
        {shown.length === 0 && <p className="muted">Nessuna fonte per questo paese.</p>}
        {shown.length > 0 && (
          <div className="data-table event-sources-table">
            <div className="table-row table-head">
              <span>Fonte</span><span>Paesi</span><span>Formato</span><span>Termini</span><span>Ogni</span>
              <span>Ultima lettura</span><span>Stato</span><span />
            </div>
            {shown.map((source) => (
              <div className="table-row" key={source.key}>
                <span>
                  <a href={source.page_url} target="_blank" rel="noreferrer"><strong>{source.name}</strong></a>
                  <small className="event-source-kind">{kindLabels[source.kind] ?? source.kind}</small>
                </span>
                <span title={source.countries.map(eventCountryName).join(", ")}>
                  {source.countries.length > 3 ? `${source.countries.length} paesi` : source.countries.join(", ")}
                </span>
                <span>{formatLabels[source.format]}</span>
                <span>{termsLabels[source.terms_status]}</span>
                <span>{source.interval_hours} ore</span>
                <span title={source.last_error ?? undefined}>{lastRun(source)}</span>
                <strong>{source.enabled ? "Attiva" : "Spenta"}</strong>
                <button type="button" className="ghost-button" onClick={() => setEditing(source)}>Modifica</button>
              </div>
            ))}
          </div>
        )}
      </section>

      {editing && (
        <SourceForm
          key={editing.key || "nuova"}
          source={editing}
          existing={library.sources.map((item) => item.key)}
          onClose={() => setEditing(null)}
        />
      )}
    </>
  );
}

function ExcludedWordsForm({ words }: { words: string[] }) {
  const [message, setMessage] = useState("");
  const [pending, start] = useTransition();
  return (
    <section className="panel">
      <div className="panel-heading"><h2>Parole escluse</h2></div>
      <form
        className="event-source-form"
        onSubmit={(event) => {
          event.preventDefault();
          const form = new FormData(event.currentTarget);
          start(async () => {
            const result = await saveImportSettings({
              excluded_words: toList(String(form.get("excluded_words") ?? "")),
            });
            setMessage(result.ok ? "Salvato." : result.error);
          });
        }}
      >
        <label className="is-wide">
          Un evento con una di queste parole non si importa. Separale con virgole; * vale per il resto
          della parola.
          <textarea name="excluded_words" rows={2} defaultValue={words.join(", ")} />
        </label>
        <div className="form-actions is-wide">
          <button type="submit" className="primary-button" disabled={pending}>Salva parole</button>
          <span role="status">{message}</span>
        </div>
      </form>
    </section>
  );
}

function SourceForm({ source, existing, onClose }: {
  source: EventSourceInput;
  existing: string[];
  onClose: () => void;
}) {
  const [message, setMessage] = useState("");
  const [pending, start] = useTransition();
  const isNew = !source.key;

  function submit(form: FormData) {
    const text = (name: string) => String(form.get(name) ?? "").trim();
    const mapping = toPairs(text("mapping"));
    const defaults = toPairs(text("defaults"));
    if (!mapping || !defaults) {
      setMessage("Campi e valori fissi: una riga per voce, nella forma nome = valore.");
      return;
    }
    const key = isNew ? text("key") : source.key;
    if (isNew && existing.includes(key)) {
      setMessage("C'è già una fonte con questo codice.");
      return;
    }
    start(async () => {
      const result = await saveSource({
        key,
        name: text("name"),
        kind: text("kind"),
        format: text("format") as EventSourceFormat,
        countries: toList(text("countries")),
        page_url: text("page_url"),
        feed_url: text("feed_url") || null,
        license: text("license"),
        terms_url: text("terms_url") || null,
        terms_status: text("terms_status") as EventTermsStatus,
        checked_on: text("checked_on") || null,
        keywords: toList(text("keywords")),
        only_pets: form.get("only_pets") === "on",
        mapping,
        defaults,
        notes: text("notes"),
        interval_hours: Number(text("interval_hours")),
        enabled: form.get("enabled") === "on",
      });
      if (result.ok) onClose();
      else setMessage(result.error);
    });
  }

  return (
    <section className="panel" ref={(node) => { if (node && !message) node.scrollIntoView({ block: "nearest" }); }}>
      <div className="panel-heading">
        <h2>{isNew ? "Nuova fonte" : source.name}</h2>
        <button type="button" className="ghost-button" onClick={onClose}>Chiudi</button>
      </div>
      {/* onSubmit, not action: React empties an `action` form, and a refusal would lose the text. */}
      <form
        className="event-source-form"
        onSubmit={(event) => { event.preventDefault(); submit(new FormData(event.currentTarget)); }}
      >
        {isNew && (
          <label>Codice (minuscole e trattini)
            <input name="key" required pattern="[a-z0-9]+(-[a-z0-9]+)*" placeholder="nl-rotterdam-eventi" />
          </label>
        )}
        <label>Nome<input name="name" defaultValue={source.name} required maxLength={160} /></label>
        <label>Tipo
          <select name="kind" defaultValue={source.kind}>
            {Object.entries(kindLabels).map(([value, label]) => <option key={value} value={value}>{label}</option>)}
          </select>
        </label>
        <label>Paesi (sigle, separate da virgole)
          <input name="countries" defaultValue={source.countries.join(", ")} required placeholder="NL, BE" />
        </label>
        <label className="is-wide">Pagina della fonte
          <input name="page_url" type="url" defaultValue={source.page_url} required placeholder="https://" />
        </label>
        <label>Formato
          <select name="format" defaultValue={source.format}>
            {Object.entries(formatLabels).map(([value, label]) => <option key={value} value={value}>{label}</option>)}
          </select>
        </label>
        <label className="is-wide">Indirizzo da leggere
          <input name="feed_url" type="url" defaultValue={source.feed_url ?? ""} placeholder="https://" />
        </label>
        <label>Licenza<input name="license" defaultValue={source.license} maxLength={200} /></label>
        <label>Pagina dei termini
          <input name="terms_url" type="url" defaultValue={source.terms_url ?? ""} placeholder="https://" />
        </label>
        <label>Esito della lettura dei termini
          <select name="terms_status" defaultValue={source.terms_status}>
            {Object.entries(termsLabels).map(([value, label]) => <option key={value} value={value}>{label}</option>)}
          </select>
        </label>
        <label>Letti il<input name="checked_on" type="date" defaultValue={source.checked_on ?? ""} /></label>
        <label className="is-wide">Parole che riconoscono gli eventi (* vale per il resto della parola)
          <textarea name="keywords" rows={2} defaultValue={source.keywords.join(", ")} />
        </label>
        <label className="checkbox-label is-wide">
          <input name="only_pets" type="checkbox" defaultChecked={source.only_pets} />
          Tutti gli eventi della fonte riguardano animali domestici
        </label>
        <label>Campi del file (JSON e CSV), uno per riga
          <textarea name="mapping" rows={5} defaultValue={fromPairs(source.mapping)} placeholder={"title = TITULO\nstarts_on = FECHA"} />
        </label>
        <label>Valori fissi, uno per riga
          <textarea name="defaults" rows={5} defaultValue={fromPairs(source.defaults)} placeholder={"city = Utrecht\norganizer_name = Gemeente Utrecht"} />
        </label>
        <label>Leggi ogni (ore)
          <input name="interval_hours" type="number" min={1} max={8760} step={1} defaultValue={source.interval_hours ?? ""} required />
        </label>
        <label className="is-wide">Note
          <textarea name="notes" rows={2} defaultValue={source.notes} maxLength={1000} />
        </label>
        <label className="checkbox-label is-wide">
          <input name="enabled" type="checkbox" defaultChecked={source.enabled} />
          Attiva
        </label>
        <div className="form-actions is-wide">
          <button type="submit" className="primary-button" disabled={pending}>Salva fonte</button>
          <span role="alert">{message}</span>
        </div>
      </form>
    </section>
  );
}
