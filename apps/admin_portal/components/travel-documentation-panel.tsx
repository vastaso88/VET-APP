import Link from "next/link";

import {
  PAGE_STATES,
  pageState,
  type CountryDocumentation,
  type PageState,
} from "../lib/travel-documentation";
import { TravelDocumentationMap } from "./travel-documentation-map";

/** The countries we have documents for, on a map: on the Overview and on its own page. */
export function TravelDocumentationPanel({
  countries,
  linked = true,
}: {
  countries: CountryDocumentation[] | null;
  linked?: boolean;
}) {
  const places = countries?.filter((country) => country.code !== "EU") ?? [];
  const count = (state: PageState) =>
    places.filter((country) => pageState(country) === state).length;
  const title = "Paesi di cui abbiamo la documentazione";

  return (
    <section className="panel">
      <div className="panel-heading">
        <div>
          <p className="eyebrow">Stai partendo?</p>
          <h2>
            {linked ? (
              <Link href="/data/travel">{title} <span aria-hidden="true">↗</span></Link>
            ) : title}
          </h2>
        </div>
        {countries && <span className="tag">{places.length} Paesi</span>}
      </div>
      {countries ? (
        <>
          <TravelDocumentationMap countries={countries} />
          <ul className="travel-documentation-legend">
            {(Object.keys(PAGE_STATES) as PageState[])
              .filter((state) => count(state) > 0)
              .map((state) => (
                <li key={state}>
                  <span
                    className="travel-documentation-dot"
                    style={{ background: PAGE_STATES[state].color }}
                  />
                  {PAGE_STATES[state].label}: {count(state)}
                </li>
              ))}
            <li>
              <span className="travel-documentation-dot is-ring" />
              Bordo scuro, anche le leggi del Paese: {places.filter((c) => c.laws).length}
            </li>
          </ul>
          <p className="muted">
            Un Paese senza punto non ha ancora documenti: l&apos;app lo dice e rimanda
            all&apos;autorità veterinaria o all&apos;ambasciata.
          </p>
        </>
      ) : (
        <p className="muted">
          L&apos;API in uso non ha ancora questi dati: la mappa compare con il prossimo rilascio.
        </p>
      )}
    </section>
  );
}
