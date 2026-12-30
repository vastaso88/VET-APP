"use server";

import { revalidatePath } from "next/cache";
import {
  previewPlaceZone,
  savePlaceCountry,
  savePlaceSettings,
  savePlaceSource,
  savePlaceZone,
  spreadPlaceCountries,
} from "../../../lib/admin-api";
import type {
  Outcome,
  PlaceImportSettings,
  PlaceCountryInput,
  PlacePreview,
  PlaceSourceInput,
  PlaceSpreadInput,
  PlaceZoneInput,
} from "../../../lib/place-sources";

async function attempt<T>(work: () => Promise<T>, changes = true): Promise<Outcome<T>> {
  let value: T;
  try {
    value = await work();
  } catch (error) {
    return { ok: false, error: error instanceof Error ? error.message : "Operazione non riuscita." };
  }
  if (changes) {
    revalidatePath("/data/places");
    revalidatePath("/jobs");
  }
  return { ok: true, value };
}

export const saveSource = async (source: PlaceSourceInput): Promise<Outcome<void>> =>
  attempt(() => savePlaceSource(source));

export const saveSettings = async (settings: PlaceImportSettings): Promise<Outcome<void>> =>
  attempt(() => savePlaceSettings(settings));

export const saveZone = async (zone: PlaceZoneInput): Promise<Outcome<void>> =>
  attempt(() => savePlaceZone(zone));

export const saveCountry = async (country: PlaceCountryInput): Promise<Outcome<void>> =>
  attempt(() => savePlaceCountry(country));

export const spreadCountries = async (input: PlaceSpreadInput): Promise<Outcome<void>> =>
  attempt(() => spreadPlaceCountries(input));

export const previewZone = async (
  area: Omit<PlaceZoneInput["payload"], "source_key">,
): Promise<Outcome<PlacePreview>> => attempt(() => previewPlaceZone(area), false);
