"use client";

import { useState } from "react";
import { confirmSupportErasure, searchSupportErasure } from "../app/users/support-erasure/actions";
import type { SupportErasureAccount, SupportErasureOutcome } from "../lib/admin-api";

// The Gmail job (scripts/maintenance/gmail_sent_cleanup.gs) deletes the labelled conversation
// 30 days after its last message (owner decision, 02/12/2026).
const labelReminder =
  "Metti l'etichetta «Quokka/Cancellazione» sulla conversazione della richiesta: la casella la cancella da sola 30 giorni dopo l'ultimo messaggio.";

const confirmationText: Record<string, string> = {
  sent: "E-mail di conferma inviata all'interessato.",
  sending_off:
    "E-mail di conferma NON inviata (invio spento): rispondi tu al messaggio della persona confermando la cancellazione.",
  language_not_ready:
    "E-mail di conferma NON inviata (testo non disponibile nella lingua dell'account): rispondi tu al messaggio confermando la cancellazione.",
};

/** Erasing an account the owner asked to delete by e-mail or through the Garante
 * (requirements of the Normativa, 27/11/2026). */
export function SupportErasure() {
  const [accounts, setAccounts] = useState<SupportErasureAccount[] | null>(null);
  const [chosen, setChosen] = useState<SupportErasureAccount | null>(null);
  const [outcome, setOutcome] = useState<SupportErasureOutcome | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  async function search(formData: FormData) {
    setBusy(true);
    setError("");
    setOutcome(null);
    setChosen(null);
    try {
      setAccounts(await searchSupportErasure(String(formData.get("email") ?? "")));
    } catch {
      setError("Ricerca non disponibile.");
    } finally {
      setBusy(false);
    }
  }

  async function erase(formData: FormData) {
    if (!chosen) return;
    setBusy(true);
    setError("");
    try {
      const result = await confirmSupportErasure({
        owner_id: chosen.id,
        confirm_ref: String(formData.get("confirm_ref") ?? ""),
        request_received_on: String(formData.get("request_received_on") ?? ""),
        channel: String(formData.get("channel") ?? "email") as "email" | "garante" | "other",
        sender_verified: formData.get("sender_verified") === "on",
        totp_code: String(formData.get("totp_code") ?? "").trim(),
      });
      if (result.ok) {
        setOutcome(result.outcome);
        setChosen(null);
        setAccounts(null);
      } else {
        setError(result.error);
      }
    } catch {
      setError("Cancellazione non eseguita: non è stato cancellato nulla.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="user-actions">
      <p className="muted">
        Solo quando la persona ha chiesto di eliminare l&apos;account per e-mail o tramite il
        Garante. Prima verifica, rispondendo allo stesso messaggio, che la richiesta venga
        dall&apos;indirizzo dell&apos;account. La cancellazione è subito definitiva: dati, file e
        identità, come «Elimina subito» nell&apos;app. Gli account del team non compaiono.
        Quando confermi la cancellazione, metti sulla conversazione della richiesta l&apos;etichetta
        Gmail «Quokka/Cancellazione»: 30 giorni dopo l&apos;ultimo messaggio la conversazione si
        cancella da sola.
      </p>
      <form action={search} className="support-action-form">
        <label>
          E-mail dell&apos;account (esatta)
          <input name="email" type="email" required minLength={3} maxLength={320} autoComplete="off" />
        </label>
        <button className="ghost-button" type="submit" disabled={busy}>
          {busy ? "Ricerca…" : "Cerca"}
        </button>
      </form>
      {accounts && !accounts.length && <p>Nessun account con questo indirizzo.</p>}
      {accounts && accounts.length > 0 && (
        <div className="data-table">
          <div className="table-row table-head">
            <span>Id</span><span>E-mail</span><span>Creato</span><span>Riferimento</span><span></span>
          </div>
          {accounts.map((account) => (
            <div className="table-row" key={account.id}>
              <span><code>{account.id}</code></span>
              <span>{account.email ?? "—"}</span>
              <span>{account.created_at ? new Date(account.created_at).toLocaleDateString("it-IT") : "—"}</span>
              <span><code>{account.ref}</code></span>
              <span>
                <button className="ghost-button" type="button" disabled={busy} onClick={() => setChosen(account)}>
                  Prepara la cancellazione
                </button>
              </span>
            </div>
          ))}
        </div>
      )}
      {chosen && (
        <form action={erase} className="support-action-form">
          <p>Account: <code>{chosen.id}</code></p>
          <label>
            Riscrivi a mano il riferimento dell&apos;account
            <input name="confirm_ref" required maxLength={100} autoComplete="off" />
          </label>
          <label>
            Giorno in cui è arrivata la richiesta
            <input name="request_received_on" type="date" required />
          </label>
          <label>
            Da dove
            <select name="channel" defaultValue="email">
              <option value="email">E-mail</option>
              <option value="garante">Garante</option>
              <option value="other">Altro</option>
            </select>
          </label>
          <label>
            <input name="sender_verified" type="checkbox" required /> Ho verificato che la richiesta
            viene dall&apos;indirizzo dell&apos;account
          </label>
          <label>
            Codice TOTP dell&apos;autenticatore (6 cifre)
            <input
              name="totp_code"
              inputMode="numeric"
              pattern="[0-9]{6}"
              minLength={6}
              maxLength={6}
              required
              autoComplete="one-time-code"
            />
          </label>
          <button className="danger-button" type="submit" disabled={busy}>
            {busy ? "Cancellazione…" : "Cancella l'account per sempre"}
          </button>{" "}
          <button className="ghost-button" type="button" disabled={busy} onClick={() => setChosen(null)}>
            Annulla
          </button>
        </form>
      )}
      {error && <p role="alert">{error}</p>}
      {outcome && (
        <div role="status">
          <h3>Account cancellato</h3>
          <p>
            Righe cancellate: {outcome.rows_deleted}. File tolti: {outcome.files_removed}. Il registro
            delle cancellazioni riporta il motivo «richiesta all&apos;assistenza».
          </p>
          <p>
            {confirmationText[outcome.confirmation_email] ??
              `E-mail di conferma NON inviata (${outcome.confirmation_email}): rispondi tu al messaggio confermando la cancellazione.`}
          </p>
          <p>
            <strong>{labelReminder}</strong>
          </p>
        </div>
      )}
    </div>
  );
}
