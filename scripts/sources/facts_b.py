"""Fatti con parole nostre (strada B, doc 20 §23.13): chi può essere letto per i fatti.

Una lettura di CONTENUTO per i fatti B si fa solo se l'host ha già, PRIMA della lettura, una riga
ammessa in `host_fatti.json` (in `.local/cercafonti/`, la scrive il Cercafonti). robots.txt, i
segnali (tdmrep, Content-Signal) e le pagine dei termini non passano di qui: servono proprio a
decidere l'ammissione. «www.x» e «x» sono lo stesso host.

Regole: niente riga o `"uso"` diverso da «fatti» = no; una strada che inizia con «B2» vuole il
via della Normativa (`via_normativa`); `host_fermati.json` vince su tutto.
"""

from __future__ import annotations

import json
from collections.abc import Callable
from pathlib import Path
from typing import Any

HOSTS_FILE = "host_fatti.json"
PURPOSE = "fatti_b"  # Fetcher.get(url, purpose=PURPOSE)
ASK = "chiedi l'ammissione al Cercafonti: la riga in host_fatti.json va scritta prima della lettura"


def bare(host: str) -> str:
    return host.lower().split(":")[0].removeprefix("www.")


def load_hosts(data_dir: Path) -> dict[str, dict[str, Any]]:
    path = data_dir / HOSTS_FILE
    if not path.exists():
        return {}
    try:
        data: dict[str, dict[str, Any]] = json.loads(path.read_text("utf-8"))
    except json.JSONDecodeError:
        return {}  # file illeggibile: nessun host ammesso
    return {bare(host): entry for host, entry in data.items() if isinstance(entry, dict)}


def admission(
    host: str,
    hosts: dict[str, dict[str, Any]],
    stopped: Callable[[str], str | None] = lambda _host: None,
) -> tuple[bool, str]:
    """(ammesso, motivo) per una lettura di contenuto per i fatti B."""
    entry = hosts.get(bare(host))
    if entry is None:
        return False, f"{bare(host)} non ha una riga in {HOSTS_FILE}: {ASK}"
    if entry.get("uso") != "fatti":
        return False, f"{bare(host)} ha uso «{entry.get('uso')}», non «fatti»: {ASK}"
    if str(entry.get("strada", "")).startswith("B2") and not entry.get("via_normativa"):
        return False, f"{bare(host)} è B2 senza il via della Normativa: {ASK}"
    if reason := stopped(host):
        return False, f"host fermato ({reason}): host_fermati.json vince"
    return True, "ok"
