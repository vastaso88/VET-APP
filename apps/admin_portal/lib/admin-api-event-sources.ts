import { authenticatedAdminRequest, requireAdminSession } from "./admin-api-core";
import type { EventSourceInput, EventSourceLibrary } from "./event-sources";

export async function getEventSources(): Promise<EventSourceLibrary> {
  await requireAdminSession();
  return authenticatedAdminRequest<EventSourceLibrary>("/admin/event-sources");
}

export async function saveEventSource(source: EventSourceInput): Promise<void> {
  await requireAdminSession();
  await authenticatedAdminRequest("/admin/event-sources", {
    method: "POST",
    body: JSON.stringify({ source }),
  });
}

export async function saveEventImportSettings(input: {
  excluded_words: string[];
}): Promise<void> {
  await requireAdminSession();
  await authenticatedAdminRequest("/admin/event-sources/settings", {
    method: "POST",
    body: JSON.stringify(input),
  });
}
