"use client";

import { useEffect, useRef, useState } from "react";
import type { Map as LeafletMap, Circle, CircleMarker } from "leaflet";

export type GeographicCenter = {
  latitude: number;
  longitude: number;
};

// Click-to-pick map for the ingestion center. Keeps Leaflet out of the
// server bundle (dynamic import) and reads the latest onPick through a ref
// so the map is created once and not rebuilt on every parent render.
export function GeographicCenterPicker({
  center,
  radiusKm,
  onPick,
}: {
  center: GeographicCenter | null;
  radiusKm: number;
  onPick: (center: GeographicCenter) => void;
}) {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const mapRef = useRef<LeafletMap | null>(null);
  const markerRef = useRef<CircleMarker | null>(null);
  const circleRef = useRef<Circle | null>(null);
  const onPickRef = useRef(onPick);
  // The point last tapped: the map stays where it is for it, and moves for any other.
  const seenRef = useRef("");
  // The map loads on its own time: the circle of a zone being edited waits for it.
  const [ready, setReady] = useState(false);

  useEffect(() => {
    onPickRef.current = onPick;
  }, [onPick]);

  useEffect(() => {
    let active = true;

    void import("leaflet").then((L) => {
      if (!active || !containerRef.current || mapRef.current) return;

      const map = L.map(containerRef.current, { worldCopyJump: true, minZoom: 2 }).fitWorld();
      mapRef.current = map;
      setReady(true);

      L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
        attribution: "&copy; OpenStreetMap contributors",
        maxZoom: 19,
      }).addTo(map);

      map.on("click", (event) => {
        const latitude = Number(event.latlng.lat.toFixed(6));
        const longitude = Number(event.latlng.wrap().lng.toFixed(6));
        seenRef.current = `${latitude},${longitude}`;
        onPickRef.current({ latitude, longitude });
      });
    });

    return () => {
      active = false;
      mapRef.current?.remove();
      mapRef.current = null;
      markerRef.current = null;
      circleRef.current = null;
    };
  }, []);

  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;
    if (!center) {
      markerRef.current?.remove();
      circleRef.current?.remove();
      markerRef.current = circleRef.current = null;
      return;
    }

    let current = true;
    void import("leaflet").then((L) => {
      if (!current || mapRef.current !== map) return;
      const point: [number, number] = [center.latitude, center.longitude];
      const radiusMeters = Math.max(radiusKm, 0.1) * 1000;

      if (!markerRef.current) {
        markerRef.current = L.circleMarker(point, { radius: 5, color: "#1565c0", fillOpacity: 1 }).addTo(map);
      } else {
        markerRef.current.setLatLng(point);
      }

      if (!circleRef.current) {
        circleRef.current = L.circle(point, {
          radius: radiusMeters,
          color: "#1565c0",
          weight: 1.5,
          fillOpacity: 0.15,
        }).addTo(map);
      } else {
        circleRef.current.setLatLng(point).setRadius(radiusMeters);
      }
      const bounds = L.latLng(point).toBounds(radiusMeters * 2);
      const key = point.join(",");
      if (seenRef.current !== key || !map.getBounds().contains(bounds)) map.fitBounds(bounds);
      seenRef.current = key;
    });
    return () => {
      current = false;
    };
  }, [ready, center, radiusKm]);

  return (
    <div
      ref={containerRef}
      className="geographic-world-map geographic-center-picker"
      aria-label="Mappa per scegliere il centro della zona"
    />
  );
}
