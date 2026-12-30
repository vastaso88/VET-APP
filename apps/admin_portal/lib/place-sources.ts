// Types and words of the zones, sources and bubbles of places, shared by pages and panels.
import type { EventTermsStatus } from "./event-sources";

export type PlaceSourceInput = {
  key: string;
  name: string;
  kind: "file" | "live";
  country: string | null;
  whole_country: boolean;
  url: string;
  license: string;
  terms_url: string | null;
  terms_status: EventTermsStatus;
  checked_on: string | null;
  notes: string;
  enabled: boolean;
};

export type PlaceSource = PlaceSourceInput & {
  last_run_at: string | null;
  last_status: "completed" | "failed" | "stopped" | null;
  last_error: string | null;
};

export type PlaceBubbleSettings = {
  bubble_enabled: boolean;
  bubble_radii_km: number[];
  bubble_valid_days: number | null;
  bubble_wait_hours: number | null;
};

export type PlaceBubble = {
  id: string;
  latitude: number;
  longitude: number;
  radius_km: number;
  place_count: number;
  imported_at: string;
};

export type PlaceLibrary = {
  sources: PlaceSource[];
  settings: PlaceBubbleSettings;
  bubbles: PlaceBubble[];
  users_outside_zones: number;
};

export type PlaceZoneInput = {
  id: string | null;
  name: string;
  interval_hours: number;
  payload: { latitude: number; longitude: number; radius_km: number; source_key: string };
};

export type PlacePreview = { place_count: number; by_type: Record<string, number> };

export type Outcome<T = undefined> = { ok: true; value: T } | { ok: false; error: string };

export const placeKindLabels: Record<PlaceSourceInput["kind"], string> = {
  file: "File per le zone",
  live: "Dal vivo, per la bolla",
};

const placeTypeLabels: Record<string, string> = {
  veterinary: "veterinari",
  shop: "negozi",
  grooming: "toelettature",
  boarding: "pensioni",
  training: "educatori",
  breeding: "allevamenti",
  sitting: "pet sitter",
  dog_park: "aree cani",
  shelter: "rifugi",
  association: "associazioni",
};

export const countsText = (counts: Record<string, number>): string =>
  Object.entries(counts).map(([type, count]) => `${placeTypeLabels[type] ?? type} ${count}`).join(", ");

export const when = (value: string | null): string =>
  value
    ? new Intl.DateTimeFormat("it-IT", { dateStyle: "short", timeStyle: "short", timeZone: "Europe/Rome" })
        .format(new Date(value))
    : "—";
