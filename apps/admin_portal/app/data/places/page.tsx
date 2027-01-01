import { AdminShell } from "../../../components/admin-shell";
import { PlaceSourcesPanel } from "../../../components/place-sources-panel";
import { getPlaceLibrary } from "../../../lib/admin-api";

export default async function PlaceSourcesPage() {
  const library = await getPlaceLibrary();
  return (
    <AdminShell title="Fonti luoghi" eyebrow="Data">
      {library ? (
        <PlaceSourcesPanel library={library} />
      ) : (
        <section className="panel">
          <h2>Fonti non disponibili</h2>
          <p className="muted">
            Il backend non risponde, oppure nel database manca lo script 20261231090000_place_zones.sql.
          </p>
        </section>
      )}
    </AdminShell>
  );
}
