import { authenticatedAdminRequest, isAdminApiUnavailable, requireAdminSession } from "./admin-api-core";
import type {
  PlaceImportSettings,
  PlaceCountryInput,
  PlaceLibrary,
  PlacePreview,
  PlaceSourceInput,
  PlaceSpreadInput,
  PlaceZoneInput,
} from "./place-sources";

/** Null when the backend does not answer or the database has no zones of places yet. */
export async function getPlaceLibrary(): Promise<PlaceLibrary | null> {
  await requireAdminSession();
  try {
    return await authenticatedAdminRequest<PlaceLibrary>("/admin/place-sources");
  } catch (error) {
    if (!isAdminApiUnavailable(error)) throw error;
    return null;
  }
}

async function send(path: string, method: "POST" | "PUT", body: unknown): Promise<void> {
  await requireAdminSession();
  await authenticatedAdminRequest(path, { method, body: JSON.stringify(body) });
}

export const savePlaceSource = (source: PlaceSourceInput): Promise<void> =>
  send("/admin/place-sources", "POST", { source });

export const savePlaceSettings = (settings: PlaceImportSettings): Promise<void> =>
  send("/admin/place-sources/settings", "POST", { settings });

/** A new zone, or the changed one: both are imported at the next round of the scheduler. */
export async function savePlaceZone({ id, ...zone }: PlaceZoneInput): Promise<void> {
  if (id) await send(`/admin/schedules/${encodeURIComponent(id)}`, "PUT", zone);
  else await send("/admin/schedules", "POST", { ...zone, engine: "geographic", run_immediately: true });
}

export const savePlaceCountry = ({ id, ...country }: PlaceCountryInput): Promise<void> =>
  send(`/admin/schedules/${encodeURIComponent(id)}`, "PUT", country);

export const spreadPlaceCountries = (input: PlaceSpreadInput): Promise<void> =>
  send("/admin/schedules-spread", "POST", input);

export async function previewPlaceZone(
  area: Omit<PlaceZoneInput["payload"], "source_key">,
): Promise<PlacePreview> {
  await requireAdminSession();
  return authenticatedAdminRequest<PlacePreview>("/admin/geographic/preview", {
    method: "POST",
    body: JSON.stringify(area),
  });
}
