"use client";

import Link from "next/link";
import { useState, useTransition } from "react";
import { saveSettings, saveSource } from "../app/data/places/actions";
import { eventCountryName, termsLabels, toList, type EventTermsStatus } from "../lib/event-sources";
import {
  placeKindLabels,
  when,
  type PlaceImportSettings,
  type PlaceLibrary,
  type PlaceSourceInput,
} from "../lib/place-sources";

const emptySource: PlaceSourceInput = {
  key: "", name: "", kind: "overture", country: null, whole_country: false, url: "", license: "",
  terms_url: null, terms_status: "to_check", checked_on: null, notes: "", enabled: false,
};

const urlLabels: Record<PlaceSourceInput["kind"], string> = {
  overture: "Indirizzo del bucket di Overture",
  file: "Indirizzo del file (.osm.pbf)",
  live: "Indirizzo del server (interfaccia Overpass)",
};

export function PlaceSourcesPanel({ library }: { library: PlaceLibrary }) {
  const [editing, setEditing] = useState<PlaceSourceInput | null>(null);
  const live = library.sources.find((source) => source.kind === "live" && source.enabled);
  return (
    <>
      <section className="panel">
        <div className="panel-heading">
          <h2>Fonti</h2>
          <button type="button" className="primary-button" onClick={() => setEditing(emptySource)}>
            Aggiungi fonte
          </button>
        </div>
        <p className="muted">
          Overture e i file servono ai paesi di <Link href="/jobs">Ingestion jobs</Link>; i file anche alle
          zone. La fonte dal vivo serve
          alla bolla: ne può essere accesa una sola. Una fonte che risponde con un blocco si spegne da sola.
        </p>
        <div className="data-table place-sources-table">
          <div className="table-row table-head">
            <span>Fonte</span><span>Uso</span><span>Paese</span><span>Termini</span>
            <span>Ultima lettura</span><span>Stato</span><span />
          </div>
          {library.sources.map((source) => (
            <div className="table-row" key={source.key}>
              <strong>{source.name}</strong>
              <span>{placeKindLabels[source.kind]}</span>
              <span>
                {source.country ? eventCountryName(source.country) : "—"}
                {source.kind === "file" && !source.whole_country && <small>Solo una regione</small>}
              </span>
              <span>{termsLabels[source.terms_status]}</span>
              <span>{when(source.last_run_at)}{source.last_error && <small>{source.last_error}</small>}</span>
              <strong>{source.enabled ? "Accesa" : "Spenta"}</strong>
              <button type="button" className="ghost-button" onClick={() => setEditing(source)}>Modifica</button>
            </div>
          ))}
        </div>
      </section>

      {editing && (
        <SourceForm
          key={editing.key || "nuova"}
          source={editing}
          existing={library.sources.map((source) => source.key)}
          onClose={() => setEditing(null)}
        />
      )}

      <ConfidenceForm settings={library.settings} />
      <BubbleForm settings={library.settings} liveName={live?.name ?? null} />

      <section className="panel">
        <div className="panel-heading"><h2>Bolle aperte</h2></div>
        <p className="muted">
          Dove gli utenti hanno aperto l&apos;app senza trovare nulla. Il centro è arrotondato a circa un
          chilometro. Se un posto torna spesso, conviene farne una zona.
        </p>
        {library.bubbles.length === 0 ? <p>Nessuna bolla.</p> : (
          <div className="data-table event-countries-table">
            <div className="table-row table-head">
              <span>Centro</span><span>Raggio</span><span>Luoghi</span><span>Quando</span>
            </div>
            {library.bubbles.map((bubble) => (
              <div className="table-row" key={bubble.id}>
                <strong>{bubble.latitude.toFixed(2)}, {bubble.longitude.toFixed(2)}</strong>
                <span>{bubble.radius_km} km</span>
                <span>{bubble.place_count}</span>
                <span>{when(bubble.imported_at)}</span>
              </div>
            ))}
          </div>
        )}
      </section>
    </>
  );
}

function ConfidenceForm({ settings }: { settings: PlaceImportSettings }) {
  const [message, setMessage] = useState("");
  const [pending, start] = useTransition();
  return (
    <section className="panel">
      <div className="panel-heading"><h2>Affidabilità dei luoghi</h2></div>
      <p className="muted">
        Overture dà a ogni luogo un voto da 0 a 1. Sotto questo valore il luogo non si importa. Un cambio
        vale per ogni paese al suo prossimo aggiornamento.
      </p>
      <form
        className="event-source-form"
        onSubmit={(event) => {
          event.preventDefault();
          const value = Number(new FormData(event.currentTarget).get("min_confidence"));
          start(async () => {
            const result = await saveSettings({ ...settings, min_confidence: value });
            setMessage(result.ok ? "Salvato." : result.error);
          });
        }}
      >
        <label>Affidabilità minima
          <input
            name="min_confidence" type="number" min={0} max={1} step={0.01} required
            defaultValue={settings.min_confidence ?? ""}
          />
        </label>
        <div className="form-actions is-wide">
          <button type="submit" className="primary-button" disabled={pending}>Salva affidabilità</button>
          <span role="status">{message}</span>
        </div>
      </form>
    </section>
  );
}

function BubbleForm({ settings, liveName }: { settings: PlaceImportSettings; liveName: string | null }) {
  const [message, setMessage] = useState("");
  const [pending, start] = useTransition();

  function submit(form: FormData) {
    const text = (name: string) => String(form.get(name) ?? "").trim();
    const radii = toList(text("radii").replaceAll(";", ",")).map(Number);
    if (radii.some((radius) => !Number.isFinite(radius))) {
      setMessage("Raggi: numeri separati da virgole, con il punto per i decimali.");
      return;
    }
    start(async () => {
      const result = await saveSettings({
        ...settings,
        bubble_enabled: form.get("enabled") === "on",
        bubble_radii_km: radii,
        bubble_valid_days: text("valid_days") ? Number(text("valid_days")) : null,
        bubble_wait_hours: text("wait_hours") ? Number(text("wait_hours")) : null,
      });
      setMessage(result.ok ? "Salvato." : result.error);
    });
  }

  return (
    <section className="panel">
      <div className="panel-heading"><h2>Bolla all&apos;apertura dell&apos;app</h2></div>
      <p className="muted">
        Quando un utente accede o apre l&apos;app dove non c&apos;è nulla, si cercano subito i luoghi più
        vicini e poi si allarga. Non segue gli spostamenti.{" "}
        {liveName ? `Fonte: ${liveName}.` : "Non parte finché non è accesa una fonte dal vivo."}
      </p>
      <form
        className="event-source-form"
        onSubmit={(event) => { event.preventDefault(); submit(new FormData(event.currentTarget)); }}
      >
        <label>Raggi in km, dal più vicino (separati da virgole)
          <input name="radii" defaultValue={settings.bubble_radii_km.join(", ")} />
        </label>
        <label>Vale per (giorni)
          <input name="valid_days" type="number" min={1} step={1} defaultValue={settings.bubble_valid_days ?? ""} />
        </label>
        <label>Attesa tra due bolle dello stesso utente (ore)
          <input name="wait_hours" type="number" min={1} step={1} defaultValue={settings.bubble_wait_hours ?? ""} />
        </label>
        <label className="checkbox-label is-wide">
          <input name="enabled" type="checkbox" defaultChecked={settings.bubble_enabled} />
          Attiva
        </label>
        <div className="form-actions is-wide">
          <button type="submit" className="primary-button" disabled={pending}>Salva bolla</button>
          <span role="status">{message}</span>
        </div>
      </form>
    </section>
  );
}

function SourceForm({ source, existing, onClose }: {
  source: PlaceSourceInput;
  existing: string[];
  onClose: () => void;
}) {
  const [kind, setKind] = useState(source.kind);
  const [message, setMessage] = useState("");
  const [pending, start] = useTransition();
  const isNew = !source.key;

  function submit(form: FormData) {
    const text = (name: string) => String(form.get(name) ?? "").trim();
    const key = isNew ? text("key") : source.key;
    if (isNew && existing.includes(key)) {
      setMessage("C'è già una fonte con questo codice.");
      return;
    }
    start(async () => {
      const result = await saveSource({
        key,
        name: text("name"),
        kind,
        country: text("country") || null,
        whole_country: form.get("whole_country") === "on",
        url: text("url"),
        license: text("license"),
        terms_url: text("terms_url") || null,
        terms_status: text("terms_status") as EventTermsStatus,
        checked_on: text("checked_on") || null,
        notes: text("notes"),
        enabled: form.get("enabled") === "on",
      });
      if (result.ok) onClose();
      else setMessage(result.error);
    });
  }

  return (
    <section className="panel">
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
          <label>Codice (minuscole e trattini)<input name="key" required pattern="[a-z0-9]+(-[a-z0-9]+)*" /></label>
        )}
        <label>Nome<input name="name" defaultValue={source.name} required maxLength={160} /></label>
        <label>Uso
          <select value={kind} onChange={(event) => setKind(event.target.value as PlaceSourceInput["kind"])}>
            {Object.entries(placeKindLabels).map(([value, label]) => <option key={value} value={value}>{label}</option>)}
          </select>
        </label>
        {kind !== "live" && (
          <label>Paese (sigla)
            <input name="country" defaultValue={source.country ?? ""} required maxLength={2} pattern="[A-Za-z]{2}" />
          </label>
        )}
        {kind === "file" && (
            <label className="checkbox-label is-wide">
              <input name="whole_country" type="checkbox" defaultChecked={source.whole_country} />
              Il file contiene il paese intero (non spuntare se è solo una regione)
            </label>
        )}
        <label className="is-wide">{urlLabels[kind]}
          <input name="url" type="url" defaultValue={source.url} required />
        </label>
        <label>Licenza<input name="license" defaultValue={source.license} maxLength={200} /></label>
        <label>Pagina dei termini<input name="terms_url" type="url" defaultValue={source.terms_url ?? ""} /></label>
        <label>Esito della lettura dei termini
          <select name="terms_status" defaultValue={source.terms_status}>
            {Object.entries(termsLabels).map(([value, label]) => <option key={value} value={value}>{label}</option>)}
          </select>
        </label>
        <label>Letti il<input name="checked_on" type="date" defaultValue={source.checked_on ?? ""} /></label>
        <label className="is-wide">Note
          <textarea name="notes" rows={2} defaultValue={source.notes} maxLength={1000} />
        </label>
        <label className="checkbox-label is-wide">
          <input name="enabled" type="checkbox" defaultChecked={source.enabled} />
          Accesa
        </label>
        <div className="form-actions is-wide">
          <button type="submit" className="primary-button" disabled={pending}>Salva fonte</button>
          <span role="alert">{message}</span>
        </div>
      </form>
    </section>
  );
}
