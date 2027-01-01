"use client";

import Link from "next/link";
import { useMemo, useState, useTransition } from "react";
import { previewZone, saveZone } from "../app/data/places/actions";
import { scheduleAction } from "../app/jobs/actions";
import type { AdminSchedule } from "../lib/admin-api";
import { countsText, placeStatusLabels, when, type PlaceLibrary } from "../lib/place-sources";
import { GeographicCenterPicker } from "./geographic-center-picker";

type Form = {
  id: string | null;
  name: string;
  latitude: string;
  longitude: string;
  radius_km: string;
  interval_hours: string;
  source_key: string;
};

const emptyForm: Form = {
  id: null, name: "", latitude: "", longitude: "", radius_km: "", interval_hours: "", source_key: "",
};

const text = (value: unknown): string => (value === undefined || value === null ? "" : String(value));

function toForm(zone: AdminSchedule): Form {
  const { latitude, longitude, radius_km, source_key } = zone.payload;
  return {
    id: zone.id,
    name: zone.name,
    latitude: text(latitude),
    longitude: text(longitude),
    radius_km: text(radius_km),
    interval_hours: text(zone.interval_hours),
    source_key: text(source_key),
  };
}

export function PlaceZonesPanel({ library, zones }: { library: PlaceLibrary; zones: AdminSchedule[] }) {
  const [form, setForm] = useState<Form>(emptyForm);
  const [message, setMessage] = useState("");
  const [pending, start] = useTransition();
  const files = library.sources.filter((source) => source.kind === "file" && source.enabled);
  const set = (field: keyof Form) => (event: { target: { value: string } }) =>
    setForm((current) => ({ ...current, [field]: event.target.value }));
  const edit = (next: Form) => { setForm(next); setMessage(""); };

  const center = useMemo(() => {
    if (!form.latitude || !form.longitude) return null;
    const latitude = Number(form.latitude);
    const longitude = Number(form.longitude);
    return Number.isFinite(latitude) && Number.isFinite(longitude) ? { latitude, longitude } : null;
  }, [form.latitude, form.longitude]);
  const radius = Number(form.radius_km);
  const area = center && radius > 0 ? { ...center, radius_km: radius } : null;

  function submit() {
    if (!area) return;
    start(async () => {
      const result = await saveZone({
        id: form.id,
        name: form.name.trim(),
        interval_hours: Number(form.interval_hours),
        payload: { ...area, source_key: form.source_key || null },
      });
      if (!result.ok) return setMessage(result.error);
      setForm(emptyForm);
      setMessage("Zona salvata.");
    });
  }

  function preview() {
    if (!area) return;
    start(async () => {
      const result = await previewZone(area);
      if (!result.ok) return setMessage(result.error);
      const { place_count: count, by_type: types } = result.value;
      setMessage(count ? `Già nel database: ${count} luoghi (${countsText(types)}).` : "Nel database non c'è ancora nessun luogo qui.");
    });
  }

  return (
    <section className="panel">
      <div className="panel-heading">
        <div>
          <p className="eyebrow">Eventi e luoghi</p>
          <h2>Zone</h2>
        </div>
        <span className="tag">{zones.filter((zone) => zone.enabled).length} attive</span>
      </div>
      <p className="muted">
        Gli eventi si importano solo dentro queste zone, e solo dove abita almeno un utente. Con una fonte
        la zona importa anche i luoghi: serve solo dove il paese non è già in programma qui sopra. Utenti fuori da ogni zona: <strong>{library.users_outside_zones}</strong>.
      </p>

      <GeographicCenterPicker
        center={center}
        radiusKm={radius > 0 ? radius : 0}
        onPick={(picked) => setForm((current) => ({
          ...current, latitude: String(picked.latitude), longitude: String(picked.longitude),
        }))}
      />
      <p className="muted">Tocca la mappa per scegliere il centro, oppure scrivi le coordinate.</p>

      <form className="event-source-form" onSubmit={(event) => { event.preventDefault(); submit(); }}>
        <label>Nome<input value={form.name} onChange={set("name")} required minLength={2} maxLength={120} /></label>
        <label>Latitudine
          <input type="number" step="any" min={-90} max={90} value={form.latitude} onChange={set("latitude")} required />
        </label>
        <label>Longitudine
          <input type="number" step="any" min={-180} max={180} value={form.longitude} onChange={set("longitude")} required />
        </label>
        <label>Raggio (km)
          <input type="number" step="any" min={0.1} value={form.radius_km} onChange={set("radius_km")} required />
        </label>
        <label>Aggiorna ogni (ore)
          <input type="number" step={1} min={1} max={8760} value={form.interval_hours} onChange={set("interval_hours")} required />
        </label>
        <label>Fonte dei luoghi
          <select value={form.source_key} onChange={set("source_key")}>
            <option value="">Nessuna: solo eventi</option>
            {files.map((source) => <option key={source.key} value={source.key}>{source.name}</option>)}
          </select>
        </label>
        <div className="form-actions is-wide">
          <button type="submit" className="primary-button" disabled={pending}>
            {form.id ? "Salva modifiche" : "Aggiungi zona"}
          </button>
          <button type="button" className="ghost-button" disabled={pending || !area} onClick={preview}>
            Che cosa c&apos;è già
          </button>
          {form.id && (
            <button type="button" className="ghost-button" onClick={() => edit(emptyForm)}>Annulla</button>
          )}
          <span role="status">{message}</span>
        </div>
      </form>
      <p className="muted">
        La fonte che manca si aggiunge in <Link href="/data/places">Fonti luoghi</Link>.
      </p>

      {zones.length === 0 ? (
        <p>Nessuna zona: non si importa nessun evento dalle fonti automatiche.</p>
      ) : (
        <div className="data-table place-zones-table">
          <div className="table-row table-head">
            <span>Zona</span><span>Raggio</span><span>Ogni</span><span>Prossima</span>
            <span>Ultima</span><span>Stato</span><span />
          </div>
          {zones.map((zone) => (
            <div className="table-row" key={zone.id}>
              <span>
                <strong>{zone.name}</strong>
                <small>
                  {library.sources.find((source) => source.key === zone.payload.source_key)?.name ?? "Solo eventi"}
                </small>
              </span>
              <span>{text(zone.payload.radius_km)} km</span>
              <span>{zone.interval_hours} ore</span>
              <span>{zone.enabled && zone.payload.source_key ? when(zone.next_run_at) : "—"}</span>
              <span>{when(zone.last_run_at)}</span>
              <span>
                {zone.enabled ? "Attiva" : "Spenta"}
                {zone.last_status ? ` · ${placeStatusLabels[zone.last_status] ?? zone.last_status}` : ""}
                {zone.last_error && <small>{zone.last_error}</small>}
              </span>
              <form action={scheduleAction} className="schedule-actions">
                <input type="hidden" name="schedule_id" value={zone.id} />
                <button type="button" className="ghost-button" onClick={() => edit(toForm(zone))}>Modifica</button>
                {zone.payload.source_key ? (
                  <button className="ghost-button" name="action" value="run_now">In coda ora</button>
                ) : null}
                <button className="ghost-button" name="action" value={zone.enabled ? "disable" : "enable"}>
                  {zone.enabled ? "Spegni" : "Accendi"}
                </button>
                <button className="danger-button" name="action" value="delete">Elimina</button>
              </form>
            </div>
          ))}
        </div>
      )}
      <p className="muted">
        Eliminare o spegnere una zona non cancella i luoghi già importati: smettono di aggiornarsi.
      </p>
    </section>
  );
}
