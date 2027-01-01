"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";

const sections = [
  { href: "/", label: "Overview" },
  { href: "/users", label: "Users" },
  { href: "/pets", label: "Pets" },
  { href: "/moderation", label: "Moderation" },
  { href: "/ai-usage", label: "Consumi IA" },
  { href: "/notifications", label: "Notifiche" },
  { href: "/age", label: "Closed by age" },
  { href: "/billing", label: "Subscriptions" },
  { href: "/pricing", label: "Pricing" },
  { href: "/users/support-erasure", label: "Cancellazione su richiesta" },
  { href: "/data/scientific", label: "Scientific data" },
  { href: "/data/travel", label: "Viaggi: documenti" },
  { href: "/data/events", label: "Fonti eventi" },
  { href: "/data/places", label: "Fonti luoghi" },
  { href: "/jobs", label: "Ingestion jobs" },
];

export function AdminSidebarNav() {
  const pathname = usePathname();
  const current = sections
    .filter(({ href }) => pathname === href || (href !== "/" && pathname.startsWith(`${href}/`)))
    .reduce<(typeof sections)[number] | undefined>(
      (active, item) => !active || item.href.length > active.href.length ? item : active,
      undefined,
    );

  return (
    <nav className="sidebar-nav" aria-label="Admin navigation">
      {sections.map((item) => (
        <Link
          key={item.href}
          href={item.href}
          prefetch={false}
          aria-current={item === current ? (pathname === item.href ? "page" : "location") : undefined}
        >
          {item.label}
        </Link>
      ))}
    </nav>
  );
}
