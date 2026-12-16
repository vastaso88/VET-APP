import Link from "next/link";
import { AdminShell } from "../../../components/admin-shell";
import { SupportErasure } from "../../../components/support-erasure";

export default function SupportErasurePage() {
  return (
    <AdminShell title="Cancellazione su richiesta" eyebrow="Users / Diritti" className="users-shell">
      <Link className="table-action-link" href="/users">← Users</Link>
      <section className="panel">
        <SupportErasure />
      </section>
    </AdminShell>
  );
}
