import { AdminShell } from "../../../components/admin-shell";
import { EventSourcesPanel } from "../../../components/event-sources-panel";
import { getEventSources } from "../../../lib/admin-api";
import { isAdminApiUnavailable } from "../../../lib/admin-api-core";
import type { EventSourceLibrary } from "../../../lib/event-sources";

export default async function EventSourcesPage() {
  let library: EventSourceLibrary | null = null;
  try {
    library = await getEventSources();
  } catch (error) {
    if (!isAdminApiUnavailable(error)) throw error;
  }

  return (
    <AdminShell title="Fonti eventi" eyebrow="Data">
      {library ? (
        <EventSourcesPanel library={library} />
      ) : (
        <section className="panel">
          <h2>Libreria non disponibile</h2>
          <p className="muted">
            Il backend non risponde, oppure nel database manca lo script
            20261230190000_event_sources.sql.
          </p>
        </section>
      )}
    </AdminShell>
  );
}
