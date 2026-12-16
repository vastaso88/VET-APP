import { AdminShell } from "../../components/admin-shell";
import { authenticatedAdminRequest } from "../../lib/admin-api-core";
import { markRead, saveRecipients, saveRule, sendTest } from "./actions";

type Rule = {
  metric: string;
  label: string;
  source: string;
  unit: string;
  warning: number;
  critical: number;
  emergency: number | null;
  cooldown_minutes: number;
  enabled: boolean;
  severity: number;
  value: number | null;
  sampled_at: string | null;
};

type Notice = {
  id: number;
  title: string;
  severity: string;
  created_at: string;
  email_status: string;
  payload: {
    kind?: string;
    value?: number;
    threshold?: number;
    unit?: string;
    action?: string;
    link?: string;
  };
};

type Inbox = {
  read_through: number;
  email_configured: boolean;
  email_recipients: string[];
  rules: Rule[];
  notifications: Notice[];
};

const outcomes: Record<string, string> = {
  invalid: "Controlla l’ordine delle soglie.",
  saved: "Regola salvata.",
  "recipients-saved": "Destinatari salvati.",
  "recipients-invalid": "Inserisci da 1 a 20 indirizzi email validi.",
  sent: "Il server SMTP ha accettato l’e-mail di prova.",
  "email-error": "Invio di prova non confermato. Controlla lo stato nello storico.",
};

const delivery: Record<string, string> = {
  skipped: "Solo nel portale",
  pending: "In coda",
  sending: "In invio",
  sent: "Accettata da SMTP",
  failed: "Invio fallito",
  partial: "Invio parziale",
  uncertain: "Esito incerto",
};

const number = new Intl.NumberFormat("it-IT", { maximumFractionDigits: 2 });
const date = new Intl.DateTimeFormat("it-IT", {
  dateStyle: "short", timeStyle: "short", timeZone: "Europe/Rome",
});

export default async function NotificationsPage({
  searchParams,
}: { searchParams: Promise<{ result?: string }> }) {
  const [{ result }, inbox] = await Promise.all([
    searchParams, authenticatedAdminRequest<Inbox>("/admin/notifications"),
  ]);
  const unread = inbox.notifications.filter((notice) => notice.id > inbox.read_through);
  return (
    <AdminShell title="Notifiche amministrative" eyebrow="Operatività">
      {result && outcomes[result] && <p role="status">{outcomes[result]}</p>}
      <section className="panel" aria-labelledby="notification-email">
        <h2 id="notification-email">Destinatari email</h2>
        <p>Un indirizzo per riga. L’invio di prova usa la lista salvata.</p>
        <form action={saveRecipients} className="support-action-form">
          <label className="support-note" htmlFor="notification-recipients">Indirizzi email</label>
          <textarea
            id="notification-recipients"
            className="support-note"
            name="recipients"
            defaultValue={inbox.email_recipients.join("\n")}
            rows={4}
            required
            maxLength={5200}
          />
          <button type="submit" className="primary-button">Salva destinatari</button>
        </form>
        <p>Servizio e-mail: {inbox.email_configured ? "configurato" : "non disponibile"}</p>
        <form action={sendTest}>
          <button type="submit" className="ghost-button" disabled={!inbox.email_configured}>
            TEST NOTIFICATION SERVICE
          </button>
        </form>
      </section>
      <section className="panel" aria-labelledby="notification-inbox">
        <h2 id="notification-inbox">Registro notifiche</h2>
        <p>Non lette nelle ultime 100 notifiche: {unread.length}</p>
        {unread.length > 0 && (
          <form action={markRead}>
            <input type="hidden" name="through" value={unread[0].id} />
            <button type="submit" className="ghost-button">Segna come lette</button>
          </form>
        )}
        {inbox.notifications.length === 0 && <p>Nessuna notifica registrata.</p>}
        {inbox.notifications.map((notice) => (
          <article className="panel" key={notice.id}>
            <h3>{notice.title}</h3>
            <p>
              {notice.severity} · {date.format(new Date(notice.created_at))} · {delivery[notice.email_status]}
              {notice.id > inbox.read_through && " · Da leggere"}
              {notice.payload.kind === "resolved" && " · Rientrato"}
              {notice.payload.kind === "reminder" && " · Promemoria"}
            </p>
            {notice.payload.value !== undefined && (
              <p>Valore {number.format(notice.payload.value)} {notice.payload.unit} · Soglia {notice.payload.threshold}</p>
            )}
            {notice.payload.action && <p>{notice.payload.action}</p>}
            {notice.payload.link?.startsWith("https://") && <a href={notice.payload.link}>Apri console</a>}
          </article>
        ))}
      </section>
      <section className="panel" aria-labelledby="notification-rules">
        <h2 id="notification-rules">Monitoraggio e soglie</h2>
        <p>Il riferimento mensile IA è stimato dal ledger interno. Consulta Anthropic per il saldo effettivo.</p>
        {inbox.rules.map((rule) => (
          <details className="panel" key={rule.metric}>
            <summary>
              {rule.label} · {rule.value === null ? "UNAVAILABLE" : `${number.format(rule.value)} ${rule.unit}`}
              {" · "}{rule.enabled ? (rule.value === null ? "Indisponibile" :
                ["OK", "WARNING", "CRITICAL", "EMERGENCY"][rule.severity]) : "Disattivato"}
            </summary>
            <p>{rule.source}{rule.sampled_at && ` · ${date.format(new Date(rule.sampled_at))}`}</p>
            {rule.metric === "ai_daily_percent" && <p>Soglia di emergenza: {rule.emergency} {rule.unit}</p>}
            <form action={saveRule}>
              <input type="hidden" name="metric" value={rule.metric} />
              <p><label>Warning <input name="warning" type="number" step="any" min="0" required defaultValue={rule.warning} /></label></p>
              <p><label>Critical <input name="critical" type="number" step="any" min="0" required defaultValue={rule.critical} /></label></p>
              {rule.emergency !== null && rule.metric !== "ai_daily_percent" && (
                <p><label>Emergenza <input name="emergency" type="number" step="any" min="0" required defaultValue={rule.emergency} /></label></p>
              )}
              <p><label>Minuti tra promemoria <input name="cooldown" type="number" min="15" max="10080" required defaultValue={rule.cooldown_minutes} /></label></p>
              <p><label><input name="enabled" type="checkbox" defaultChecked={rule.enabled} /> Alert attivo</label></p>
              <button type="submit" className="ghost-button">Salva regola</button>
            </form>
          </details>
        ))}
      </section>
    </AdminShell>
  );
}
