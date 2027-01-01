// Types and words of the event source library, shared by the page and its client panel.
export type EventSourceFormat = "manual" | "ical" | "json" | "csv";
export type EventTermsStatus = "to_check" | "allowed" | "denied";

export type EventSourceInput = {
  key: string;
  name: string;
  kind: string;
  format: EventSourceFormat;
  countries: string[];
  page_url: string;
  feed_url: string | null;
  license: string;
  terms_url: string | null;
  terms_status: EventTermsStatus;
  checked_on: string | null;
  keywords: string[];
  only_pets: boolean;
  mapping: Record<string, string>;
  defaults: Record<string, string>;
  notes: string;
  interval_hours: number | null;
  enabled: boolean;
};

export type EventSource = EventSourceInput & {
  next_run_at: string | null;
  last_run_at: string | null;
  last_status: "completed" | "failed" | "stopped" | null;
  last_error: string | null;
  last_event_count: number | null;
};

export type EventCountryCoverage = {
  code: string;
  sources: number;
  active_sources: number;
  upcoming_events: number;
};

export type EventSourceLibrary = {
  sources: EventSource[];
  settings: { excluded_words: string[] };
  countries: EventCountryCoverage[];
  zones: Array<{ name: string; radius_km: number; has_users: boolean; upcoming_events: number }>;
};

export const kindLabels: Record<string, string> = {
  federation: "Federazione",
  fair: "Ente fiera",
  municipality: "Comune",
  tourism_board: "Ente turismo",
  open_data: "Dati aperti",
  association: "Associazione",
  other: "Altro",
};

export const formatLabels: Record<EventSourceFormat, string> = {
  manual: "A mano",
  ical: "iCal",
  json: "JSON",
  csv: "CSV",
};

export const termsLabels: Record<EventTermsStatus, string> = {
  to_check: "Da leggere",
  allowed: "Lettura ammessa",
  denied: "Lettura vietata",
};

const names = new Intl.DisplayNames(["it"], { type: "region" });
export const eventCountryName = (code: string): string => names.of(code) ?? code;

/** "cani, gatti" or one word per line. */
export const toList = (text: string): string[] =>
  text.split(/[,\n]/).map((word) => word.trim()).filter(Boolean);

/** One "field = value" per line. Null when a line has no "=". */
export function toPairs(text: string): Record<string, string> | null {
  const pairs: Record<string, string> = {};
  for (const line of text.split("\n").map((item) => item.trim()).filter(Boolean)) {
    const at = line.indexOf("=");
    if (at < 1) return null;
    const value = line.slice(at + 1).trim();
    if (value) pairs[line.slice(0, at).trim()] = value;
  }
  return pairs;
}

export const fromPairs = (pairs: Record<string, string>): string =>
  Object.entries(pairs).map(([name, value]) => `${name} = ${value}`).join("\n");
