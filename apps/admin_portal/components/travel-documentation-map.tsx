"use client";

import { useEffect, useRef } from "react";
import type { Map as LeafletMap } from "leaflet";

import {
  COUNTRY_CENTERS,
  countryName,
  PAGE_STATES,
  pageState,
  type CountryDocumentation,
} from "../lib/travel-documentation";

// The popup is built as elements, never as HTML text.
function popup(country: CountryDocumentation): HTMLElement {
  const root = document.createElement("div");
  const line = (text: string) => {
    const row = document.createElement("div");
    row.textContent = text;
    root.append(row);
  };
  const title = document.createElement("strong");
  title.textContent = countryName(country.code);
  root.append(title);
  line(PAGE_STATES[pageState(country)].label);
  for (const page of country.pages) line(page.name);
  for (const form of country.forms ?? []) line(`Certificato sloveno${form.year ? ` del ${form.year}` : ""}`);
  if (country.laws) {
    line(`Leggi raccolte: ${country.laws.files}${country.laws.ready ? "" : " (da controllare)"}`);
  }
  return root;
}

export function TravelDocumentationMap({ countries }: { countries: CountryDocumentation[] }) {
  const containerRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    let active = true;
    let map: LeafletMap | null = null;

    void import("leaflet").then((L) => {
      if (!active || !containerRef.current) return;
      map = L.map(containerRef.current, {
        worldCopyJump: true,
        minZoom: 1,
        scrollWheelZoom: false,
      }).setView([38, 12], 2);
      L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
        attribution: "&copy; OpenStreetMap contributors",
        maxZoom: 19,
      }).addTo(map);

      for (const country of countries) {
        const center = COUNTRY_CENTERS[country.code];
        if (!center) continue;
        const laws = country.laws !== null;
        L.circleMarker(center, {
          radius: laws ? 9 : 7,
          color: laws ? "#0b3c49" : "#ffffff",
          weight: laws ? 3 : 1.5,
          fillColor: PAGE_STATES[pageState(country)].color,
          fillOpacity: 1,
        })
          .bindTooltip(countryName(country.code))
          .bindPopup(popup(country))
          .addTo(map);
      }
    });

    return () => {
      active = false;
      map?.remove();
    };
  }, [countries]);

  return (
    <div
      ref={containerRef}
      className="geographic-world-map travel-documentation-map"
      role="region"
      aria-label="Mappa dei Paesi con documentazione"
    />
  );
}
