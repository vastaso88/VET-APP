"use server";

import { revalidatePath } from "next/cache";

import { AdminApiError } from "../../../lib/admin-api-core";
import {
  eraseAccountOnRequest,
  searchAccountsForErasure,
  type SupportErasureInput,
  type SupportErasureOutcome,
} from "../../../lib/admin-api";

export async function searchSupportErasure(email: string) {
  return searchAccountsForErasure(email);
}

const refusals: Record<number, string> = {
  400: "Codice TOTP non valido.",
  409: "Codice TOTP già usato: aspetta il codice successivo dell'app.",
  422: "Controlla il riferimento, la data, la casella e il codice (6 cifre). Gli account del team non si cancellano da qui.",
  428: "Configura prima l'autenticatore TOTP (scheda di un utente, sezione del piano), poi riprova.",
  429: "Troppi tentativi: riprova tra qualche minuto.",
  503: "Servizio di verifica o registro delle consultazioni non disponibile: non è stato cancellato nulla.",
};

export async function confirmSupportErasure(
  input: SupportErasureInput,
): Promise<{ ok: true; outcome: SupportErasureOutcome } | { ok: false; error: string }> {
  if (!input.sender_verified) return { ok: false, error: "Spunta la casella della verifica." };
  if (!/^\d{6}$/.test(input.totp_code)) {
    return { ok: false, error: "Inserisci le 6 cifre del codice TOTP." };
  }
  try {
    const outcome = await eraseAccountOnRequest(input);
    revalidatePath("/users", "layout");
    return { ok: true, outcome };
  } catch (error) {
    const status = error instanceof AdminApiError ? error.status : 0;
    return { ok: false, error: refusals[status] ?? "Cancellazione non eseguita: non è stato cancellato nulla." };
  }
}
