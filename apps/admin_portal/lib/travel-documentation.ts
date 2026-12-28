// Pure helpers of the travel documentation map: used on the server and in the browser.

export type DocumentedPage = { name: string; url: string; checked_on: string | null };

export type CountryDocumentation = {
  code: string;
  pages: DocumentedPage[];
  // Missing until the API with the forms is released.
  forms?: { name: string; url: string; read_on: string; year: number | null }[];
  laws: { files: number; checked_on: string; ready: boolean } | null;
  cards_approved: number;
  cards_draft: number;
};

export type PageState = "checked" | "form" | "waiting" | "none";

export const PAGE_STATES: Record<PageState, { label: string; color: string }> = {
  checked: { label: "Sito ufficiale controllato: è nell'app", color: "#1f8a5b" },
  form: { label: "Solo il certificato usato dalla Slovenia: è nell'app", color: "#3f7fb5" },
  waiting: { label: "Sito trovato, da aprire a mano: non è nell'app", color: "#e39b16" },
  none: { label: "Solo leggi, nessun sito per i viaggi", color: "#7a8790" },
};

export function pageState(country: CountryDocumentation): PageState {
  if (country.pages.some((page) => page.checked_on !== null)) return "checked";
  if (country.forms?.length) return "form";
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
  AL: [41.1, 20],
  AM: [40.3, 45],
  AR: [-35, -65],
  AT: [47.6, 14.1],
  AU: [-25, 134],
  BA: [44.2, 17.8],
  BE: [50.6, 4.6],
  BG: [42.7, 25.3],
  BR: [-10, -53],
  BY: [53.5, 28],
  BZ: [17.2, -88.7],
  CA: [57, -106],
  CH: [46.8, 8.2],
  CL: [-33.5, -70.9],
  CN: [35.5, 103.5],
  CO: [4, -73],
  CR: [9.9, -84.2],
  CU: [21.7, -79.3],
  CV: [15.1, -23.6],
  CY: [35, 33.2],
  CZ: [49.8, 15.4],
  DE: [51.1, 10.4],
  DK: [56, 9.5],
  DO: [18.9, -70.5],
  DZ: [28.2, 2.6],
  EC: [-1.4, -78.4],
  EE: [58.7, 25.5],
  EG: [26.6, 29.8],
  ES: [40.2, -3.6],
  ET: [9, 39.6],
  FI: [63, 26.5],
  FR: [46.6, 2.5],
  GB: [53, -1.6],
  GE: [42.2, 43.5],
  GH: [7.9, -1.2],
  GR: [39.3, 22.3],
  HK: [22.35, 114.15],
  HR: [45.3, 16],
  HU: [47.2, 19.4],
  ID: [-2.2, 117.3],
  IE: [53.2, -8],
  IL: [31.4, 35],
  IN: [22.9, 79.6],
  IR: [32.6, 54.3],
  IS: [65, -18.6],
  IT: [42.8, 12.6],
  JO: [31.3, 36.8],
  JP: [36.5, 138],
  KE: [0.6, 37.8],
  KG: [41.5, 74.6],
  KH: [12.7, 104.9],
  KR: [36.4, 127.9],
  KW: [29.3, 47.6],
  KZ: [48.2, 67.3],
  LB: [33.9, 35.9],
  LI: [47.14, 9.55],
  LT: [55.3, 23.9],
  LU: [49.8, 6.1],
  LV: [56.9, 24.9],
  MA: [31.8, -6.5],
  MD: [47.2, 28.5],
  ME: [42.8, 19.2],
  MG: [-19.4, 46.7],
  MK: [41.6, 21.7],
  MT: [35.9, 14.4],
  MW: [-13.2, 34.3],
  MX: [23.9, -102.5],
  MY: [3.8, 109.7],
  NA: [-22.1, 17.2],
  NG: [9.6, 8.1],
  NI: [12.8, -85],
  NL: [52.2, 5.5],
  NO: [61.5, 9],
  NZ: [-41.5, 172.8],
  OM: [20.6, 56.1],
  PA: [8.5, -80.1],
  PE: [-9.2, -74.4],
  PG: [-6.5, 145.2],
  PH: [11.8, 122.9],
  PK: [29.9, 69.3],
  PL: [52, 19.3],
  PT: [39.6, -8],
  PY: [-23.2, -58.4],
  QA: [25.3, 51.2],
  RO: [45.9, 25],
  RS: [44.2, 20.8],
  RU: [61.9, 96.7],
  SA: [24.1, 44.5],
  SE: [62, 15.5],
  SG: [1.36, 103.8],
  SI: [46.1, 14.8],
  SK: [48.7, 19.5],
  TH: [15.1, 101],
  TN: [34.1, 9.6],
  TR: [39, 35],
  TT: [10.5, -61.3],
  TW: [23.8, 121],
  TZ: [-6.3, 34.8],
  UA: [49, 31.4],
  US: [39.5, -98.5],
  UY: [-32.8, -56],
  VE: [7.1, -66.2],
  VN: [16.6, 106.3],
  ZA: [-29, 25.1],
};
