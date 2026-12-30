import { AdminShell } from "../../../components/admin-shell";
import { TravelDocumentationPanel } from "../../../components/travel-documentation-panel";
import { getTravelDocumentation } from "../../../lib/admin-api";
import { countryName, type CountryDocumentation } from "../../../lib/travel-documentation";

function day(value: string): string {
  return new Intl.DateTimeFormat("it-IT", { dateStyle: "medium", timeZone: "UTC" }).format(
    new Date(value),
  );
}

function cards(country: CountryDocumentation): string {
  const parts = [
    country.cards_approved > 0 && `${country.cards_approved} approvate`,
    country.cards_draft > 0 && `${country.cards_draft} in bozza`,
  ].filter(Boolean);
  return parts.length ? parts.join(", ") : "—";
}

export default async function TravelDocumentationPage() {
  const countries = await getTravelDocumentation();
  const rows = countries
    ? [...countries].sort((a, b) => countryName(a.code).localeCompare(countryName(b.code), "it"))
    : [];

  return (
    <AdminShell title="Viaggi: documenti" eyebrow="Data">
      <TravelDocumentationPanel countries={countries} linked={false} />
      {rows.length > 0 && (
        <section className="panel">
          <div className="data-table travel-documentation-table">
            <div className="table-row table-head">
              <span>Paese</span><span>Siti ufficiali</span><span>Leggi</span><span>Schede</span>
            </div>
            {rows.map((country) => (
              <div className="table-row" key={country.code}>
                <strong>{countryName(country.code)}</strong>
                <span>
                  {country.pages.length === 0 && !country.forms?.length && "—"}
                  {country.pages.map((page) => (
                    <span key={page.url} style={{ display: "block" }}>
                      <a href={page.url} target="_blank" rel="noreferrer">{page.name}</a>
                      {page.checked_on ? ` · controllata il ${day(page.checked_on)}` : " · da aprire a mano"}
                    </span>
                  ))}
                  {country.forms?.map((form) => (
                    <span key={form.url} style={{ display: "block" }}>
                      <a href={form.url} target="_blank" rel="noreferrer">
                        Certificato usato dalla Slovenia{form.year ? ` (${form.year})` : ""}
                      </a>
                      {` · letto il ${day(form.read_on)}`}
                    </span>
                  ))}
                </span>
                <span>
                  {country.laws
                    ? `${country.laws.files} raccolte${country.laws.ready ? "" : ", da controllare"}`
                    : "—"}
                </span>
                <span>{cards(country)}</span>
              </div>
            ))}
          </div>
        </section>
      )}
    </AdminShell>
  );
}
