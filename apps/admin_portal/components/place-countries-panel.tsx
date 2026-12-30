"use client";

import Link from "next/link";
import { useState, useTransition } from "react";
import { saveCountry, spreadCountries } from "../app/data/places/actions";
import { scheduleAction } from "../app/jobs/actions";
import type { AdminSchedule } from "../lib/admin-api";
import { placeStatusLabels, when, type PlaceLibrary } from "../lib/place-sources";

/** A date as the browser's own field writes it, in the time zone of who is looking. */
function toField(value: string): string {
  const date = new Date(value);
  return new Date(date.getTime() - date.getTimezoneOffset() * 60_000).toISOString().slice(0, 16);
}

const weekday = (value: string): string =>
  new Intl.DateTimeFormat("it-IT", { weekday: "short", timeZone: "Europe/Rome" }).format(new Date(value));

export function PlaceCountriesPanel({ library, schedules }: {
  library: PlaceLibrary;
  schedules: AdminSchedule[];
}) {
  const [editing, setEditing] = useState<AdminSchedule | null>(null);
  const [adding, setAdding] = useState(false);
  const files = library.sources.filter((source) => source.kind !== "live" && source.enabled);
  const usersOf = (key: unknown): number => {
    const source = library.sources.find((item) => item.key === key);
    return (source?.whole_country && source.country && library.users_by_country[source.country]) || 0;
  };
  const planned = new Set(schedules.map((schedule) => schedule.payload.source_key));

  return (
    <section className="panel">
      <div className="panel-heading">
        <div>
          <p className="eyebrow">Luoghi</p>
          <h2>Paesi</h2>
        </div>
        <button type="button" className="primary-button" onClick={() => { setAdding(true); setEditing(null); }}>
          Programma paesi
        </button>
      </div>
      <p className="muted">
        Ogni paese si aggiorna nel suo giorno e alla sua ora, poi ogni quante ore decidi tu. L&apos;ora è
        indicativa: lo scheduler di GitHub può partire in ritardo, anche di alcune ore. Utenti senza
        nessun luogo vicino: <strong>{library.users_without_places}</strong>.
      </p>

      {adding && (
        <SpreadForm
          files={files.map((source) => ({ key: source.key, name: source.name, planned: planned.has(source.key) }))}
          onClose={() => setAdding(false)}
        />
      )}
      {editing && <CountryForm key={editing.id} schedule={editing} onClose={() => setEditing(null)} />}

      {schedules.length === 0 ? (
        <p>Nessun paese in programma: i luoghi già importati restano, ma non si aggiornano.</p>
      ) : (
        <div className="data-table place-zones-table">
          <div className="table-row table-head">
            <span>Paese</span><span>Utenti</span><span>Ogni</span><span>Prossimo</span>
            <span>Ultimo</span><span>Stato</span><span />
          </div>
          {schedules.map((schedule) => (
            <div className="table-row" key={schedule.id}>
              <strong>{schedule.name}</strong>
              <span>{usersOf(schedule.payload.source_key)}</span>
              <span>{schedule.interval_hours} ore</span>
              <span>{schedule.enabled ? `${weekday(schedule.next_run_at)} ${when(schedule.next_run_at)}` : "—"}</span>
              <span>{when(schedule.last_run_at)}</span>
              <span>
                {schedule.enabled ? "Attivo" : "Spento"}
                {schedule.last_status ? ` · ${placeStatusLabels[schedule.last_status] ?? schedule.last_status}` : ""}
                {schedule.last_error && <small>{schedule.last_error}</small>}
              </span>
              <form action={scheduleAction} className="schedule-actions">
                <input type="hidden" name="schedule_id" value={schedule.id} />
                <button type="button" className="ghost-button" onClick={() => { setEditing(schedule); setAdding(false); }}>
                  Modifica
                </button>
                <button className="ghost-button" name="action" value="run_now">In coda ora</button>
                <button className="ghost-button" name="action" value={schedule.enabled ? "disable" : "enable"}>
                  {schedule.enabled ? "Spegni" : "Accendi"}
                </button>
                <button className="danger-button" name="action" value="delete">Elimina</button>
              </form>
            </div>
          ))}
        </div>
      )}
      <p className="muted">
        Il file di un paese che manca si aggiunge in <Link href="/data/places">Fonti luoghi</Link>.
        Eliminare o spegnere un paese non cancella i suoi luoghi.
      </p>
    </section>
  );
}

function SpreadForm({ files, onClose }: {
  files: Array<{ key: string; name: string; planned: boolean }>;
  onClose: () => void;
}) {
  const [chosen, setChosen] = useState<string[]>([]);
  const [message, setMessage] = useState("");
  const [pending, start] = useTransition();
  const missing = files.filter((file) => !file.planned).map((file) => file.key);

  function submit(form: FormData) {
    if (chosen.length === 0) return setMessage("Scegli almeno un paese.");
    const number = (name: string) => Number(form.get(name));
    start(async () => {
      const result = await spreadCountries({
        source_keys: files.map((file) => file.key).filter((key) => chosen.includes(key)),
        first_run_at: new Date(String(form.get("first_run_at"))).toISOString(),
        gap_hours: number("gap_hours"),
        interval_hours: number("interval_hours"),
      });
      if (result.ok) onClose();
      else setMessage(result.error);
    });
  }

  return (
    <form
      className="event-source-form"
      onSubmit={(event) => { event.preventDefault(); submit(new FormData(event.currentTarget)); }}
    >
      <fieldset className="is-wide place-country-choice">
        <legend>Paesi, nell&apos;ordine in cui partono</legend>
        <div className="form-actions">
          <button type="button" className="ghost-button" onClick={() => setChosen(missing)}>
            Tutti quelli non in programma ({missing.length})
          </button>
          <button type="button" className="ghost-button" onClick={() => setChosen([])}>Nessuno</button>
        </div>
        <div className="place-country-list">
          {files.map((file) => (
            <label className="checkbox-label" key={file.key}>
              <input
                type="checkbox"
                checked={chosen.includes(file.key)}
                onChange={(event) => setChosen((current) =>
                  event.target.checked ? [...current, file.key] : current.filter((key) => key !== file.key))}
              />
              {file.name}{file.planned ? " (in programma)" : ""}
            </label>
          ))}
        </div>
      </fieldset>
      <label>Il primo parte<input name="first_run_at" type="datetime-local" required /></label>
      <label>Ore tra un paese e il successivo
        <input name="gap_hours" type="number" min={0} max={8760} step={1} required />
      </label>
      <label>Poi ciascuno ogni (ore)
        <input name="interval_hours" type="number" min={1} max={8760} step={1} required />
      </label>
      <div className="form-actions is-wide">
        <button type="submit" className="primary-button" disabled={pending}>
          Metti in programma{chosen.length ? ` (${chosen.length})` : ""}
        </button>
        <button type="button" className="ghost-button" onClick={onClose}>Annulla</button>
        <span role="alert">{message}</span>
      </div>
    </form>
  );
}

function CountryForm({ schedule, onClose }: { schedule: AdminSchedule; onClose: () => void }) {
  const [message, setMessage] = useState("");
  const [pending, start] = useTransition();

  function submit(form: FormData) {
    start(async () => {
      const result = await saveCountry({
        id: schedule.id,
        name: String(form.get("name")).trim(),
        interval_hours: Number(form.get("interval_hours")),
        payload: { source_key: String(schedule.payload.source_key), whole: true },
        first_run_at: new Date(String(form.get("first_run_at"))).toISOString(),
      });
      if (result.ok) onClose();
      else setMessage(result.error);
    });
  }

  return (
    <form
      className="event-source-form"
      onSubmit={(event) => { event.preventDefault(); submit(new FormData(event.currentTarget)); }}
    >
      <label>Nome<input name="name" defaultValue={schedule.name} required minLength={2} maxLength={120} /></label>
      <label>Prossimo aggiornamento
        <input name="first_run_at" type="datetime-local" defaultValue={toField(schedule.next_run_at)} required />
      </label>
      <label>Poi ogni (ore)
        <input name="interval_hours" type="number" min={1} max={8760} step={1} defaultValue={schedule.interval_hours} required />
      </label>
      <div className="form-actions is-wide">
        <button type="submit" className="primary-button" disabled={pending}>Salva modifiche</button>
        <button type="button" className="ghost-button" onClick={onClose}>Annulla</button>
        <span role="alert">{message}</span>
      </div>
    </form>
  );
}
