// Pure helpers of the travel documentation map: used on the server and in the browser.

export type DocumentedPage = { name: string; url: string; checked_on: string | null };

export type CountryDocumentation = {
  code: string;
  pages: DocumentedPage[];
  laws: { files: number; checked_on: string; ready: boolean } | null;
  cards_approved: number;
  cards_draft: number;
};

export type PageState = "checked" | "waiting" | "none";

export const PAGE_STATES: Record<PageState, { label: string; color: string }> = {
  checked: { label: "Sito ufficiale controllato: è nell'app", color: "#1f8a5b" },
  waiting: { label: "Sito trovato, da aprire a mano: non è nell'app", color: "#e39b16" },
  none: { label: "Solo leggi, nessun sito per i viaggi", color: "#7a8790" },
};

export function pageState(country: CountryDocumentation): PageState {
  if (country.pages.some((page) => page.checked_on !== null)) return "checked";
  return country.pages.length > 0 ? "waiting" : "none";
}

const names = new Intl.DisplayNames(["it"], { type: "region" });

export function countryName(code: string): string {
  return code === "EU" ? "Unione europea (regole comuni)" : names.of(code) ?? code;
}

// Roughly the middle of each country, for its dot (tests/unit/test_travel_countries.py
// asks for one per country of the list). The Union has none: it is in the table.
export const COUNTRY_CENTERS: Record<string, [number, number]> = {
  AE: [24, 54],
  AT: [47.6, 14.1],
  AU: [-25, 134],
  BE: [50.6, 4.6],
  CA: [57, -106],
  CH: [46.8, 8.2],
  CL: [-33.5, -70.9],
  CO: [4, -73],
  DE: [51.1, 10.4],
  DK: [56, 9.5],
  EE: [58.7, 25.5],
  ES: [40.2, -3.6],
  FI: [63, 26.5],
  FR: [46.6, 2.5],
  GB: [53, -1.6],
  GR: [39.3, 22.3],
  HK: [22.35, 114.15],
  HR: [45.3, 16],
  HU: [47.2, 19.4],
  IE: [53.2, -8],
  IS: [65, -18.6],
  IT: [42.8, 12.6],
  JP: [36.5, 138],
  KR: [36.4, 127.9],
  LT: [55.3, 23.9],
  LU: [49.8, 6.1],
  LV: [56.9, 24.9],
  MA: [31.8, -6.5],
  NL: [52.2, 5.5],
  NO: [61.5, 9],
  NZ: [-41.5, 172.8],
  PL: [52, 19.3],
  PT: [39.6, -8],
  RO: [45.9, 25],
  SE: [62, 15.5],
  SI: [46.1, 14.8],
  SK: [48.7, 19.5],
  TR: [39, 35],
  US: [39.5, -98.5],
};
