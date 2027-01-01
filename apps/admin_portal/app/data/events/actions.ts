"use server";

import { revalidatePath } from "next/cache";
import { saveEventImportSettings, saveEventSource } from "../../../lib/admin-api";
import type { EventSourceInput } from "../../../lib/event-sources";

type Outcome = { ok: true } | { ok: false; error: string };

async function attempt(work: () => Promise<void>): Promise<Outcome> {
  try {
    await work();
  } catch (error) {
    return { ok: false, error: error instanceof Error ? error.message : "Salvataggio non riuscito." };
  }
  revalidatePath("/data/events");
  return { ok: true };
}

export async function saveSource(source: EventSourceInput): Promise<Outcome> {
  return attempt(() => saveEventSource(source));
}

export async function saveImportSettings(input: {
  excluded_words: string[];
}): Promise<Outcome> {
  return attempt(() => saveEventImportSettings(input));
}
