"""Il turno UNICO di chi legge siti esterni da questo computer (CLAUDE.md, «Richieste a siti
esterni»): almeno 5 secondi tra due richieste qualsiasi, almeno 30 più un'attesa casuale fino a
15 tra due richieste allo stesso host, qualunque programma, sessione o copia di lavoro le faccia.
Il server di produzione non passa di qui: ha il suo turno nel database.

A mano, prima di ogni richiesta (aspetta il turno, lo registra ed esce):

    python -m scripts.requests.turno --host www.example.org
    python -m scripts.requests.turno --host www.example.org --fine   # a risposta arrivata

Lo stato sta in `.local/requests/` della copia principale del repository (anche quando il
programma gira in una copia di lavoro separata). Solo libreria standard, Windows e Linux.
Per un host fuori o fermo (external_hosts.py) il turno non si dà: il comando esce con errore.
Il blocco è del sistema operativo: se chi lo tiene muore, si libera da sé; chi aspetta
rinuncia dopo LOCK_WAIT_SECONDS, senza fare la richiesta.
"""

from __future__ import annotations

import argparse
import json
import os
import random
import sys
import time
from collections.abc import Callable, Iterator
from contextlib import contextmanager
from dataclasses import dataclass, field
from datetime import UTC, datetime
from pathlib import Path
from urllib.parse import urlsplit

from packages.shared.config.external_hosts import (
    MANUAL_RETRY,
    forbidden_path_reason,
    forbidden_reason,
    paused_reason,
)

GLOBAL_GAP_SECONDS = 5.0
MIN_HOST_GAP_SECONDS = 30.0
JITTER_SECONDS = 15.0
LOCK_WAIT_SECONDS = 30.0
# Un orario più avanti di così è un errore (orologio spostato): non blocca tutti.
_MAX_AHEAD_SECONDS = 3600.0
_ANY = "*"
_ENV = "QUOKKA_TURN_DIR"
REGISTER_NAME = "registro.jsonl"
MANUAL_NOTE = "riprova manuale"
FOLLOW_UP_NOTE = "riprova manuale: seguito"
OUTCOME_NOTE = "riprova manuale: esito"
FOLLOW_UP_SECONDS = 15 * 60.0


class TurnBusyError(RuntimeError):
    """Il turno non si è potuto prendere: la richiesta non si fa."""


class HostRefusedError(RuntimeError):
    """L'host è in una delle liste del repository (packages/shared/config/external_hosts.py):
    nessun turno, nessuna richiesta, robots.txt compreso."""


def main_checkout(root: Path) -> Path:
    """La copia principale, anche se `root` è una copia di lavoro (`git worktree`)."""
    pointer = root / ".git"
    if pointer.is_file():
        text = pointer.read_text(encoding="utf-8").strip()
        if text.startswith("gitdir:"):
            gitdir = Path(text.removeprefix("gitdir:").strip())
            if gitdir.parent.name == "worktrees" and gitdir.parent.parent.name == ".git":
                return gitdir.parent.parent.parent
    return root


def turns_dir() -> Path:
    if override := os.environ.get(_ENV):
        return Path(override)
    return main_checkout(Path(__file__).resolve().parents[2]) / ".local" / "requests"


def host_of(url_or_host: str) -> str:
    """«www.x» e «x» sono lo stesso server."""
    text = url_or_host.strip().lower()
    netloc = urlsplit(text).netloc if "://" in text else text.split("/", 1)[0]
    return netloc.removeprefix("www.")


def _try_lock(handle: int) -> bool:
    try:
        if sys.platform == "win32":
            import msvcrt

            os.lseek(handle, 0, os.SEEK_SET)
            msvcrt.locking(handle, msvcrt.LK_NBLCK, 1)
        else:
            import fcntl

            fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        return False
    return True


def _unlock(handle: int) -> None:
    if sys.platform == "win32":
        import msvcrt

        os.lseek(handle, 0, os.SEEK_SET)
        msvcrt.locking(handle, msvcrt.LK_UNLCK, 1)
    else:
        import fcntl

        fcntl.flock(handle, fcntl.LOCK_UN)


@dataclass
class Turns:
    folder: Path = field(default_factory=turns_dir)
    clock: Callable[[], float] = time.time
    sleep: Callable[[float], None] = time.sleep
    jitter: Callable[[], float] = lambda: random.uniform(0.0, JITTER_SECONDS)  # noqa: E731
    lock_wait: float = LOCK_WAIT_SECONDS

    @contextmanager
    def _locked(self) -> Iterator[dict[str, dict[str, float]]]:
        """Lettura e scrittura dello stato, da un programma alla volta."""
        self.folder.mkdir(parents=True, exist_ok=True)
        handle = os.open(self.folder / "turno.lock", os.O_CREAT | os.O_RDWR)
        try:
            deadline = time.monotonic() + self.lock_wait
            while not _try_lock(handle):
                if time.monotonic() >= deadline:
                    raise TurnBusyError("turno occupato: nessuna richiesta")
                time.sleep(0.02)
            try:
                path = self.folder / "turno.json"
                try:
                    state = json.loads(path.read_text(encoding="utf-8"))
                except (FileNotFoundError, json.JSONDecodeError):
                    state = {}
                before = json.dumps(state, sort_keys=True)
                yield state
                if json.dumps(state, sort_keys=True) != before:
                    partial = path.with_suffix(".tmp")
                    partial.write_text(json.dumps(state, indent=1), encoding="utf-8")
                    partial.replace(path)
            finally:
                _unlock(handle)
        finally:
            os.close(handle)

    def _free_at(
        self, state: dict[str, dict[str, float]], host: str, min_gap: float, now: float
    ) -> float:
        """`now` comes from the caller: the clock is read once per turn, or a free turn
        would ask for a tiny wait."""
        free = now
        for key, gap in ((_ANY, GLOBAL_GAP_SECONDS), (host, max(MIN_HOST_GAP_SECONDS, min_gap))):
            entry = state.get(key)
            if entry and entry["last"] - now <= _MAX_AHEAD_SECONDS:
                free = max(free, entry["last"] + gap + entry.get("extra", 0.0))
        return free

    def _book(self, state: dict[str, dict[str, float]], host: str, at: float) -> None:
        """`at` non riporta mai indietro un turno prenotato da altri."""
        for key, extra in ((_ANY, 0.0), (host, max(0.0, self.jitter()))):
            last = state.get(key, {}).get("last", at)
            if last - at > _MAX_AHEAD_SECONDS:
                last = at
            state[key] = {"last": max(at, last), "extra": extra}

    def seconds_to_wait(self, host: str, min_gap: float = MIN_HOST_GAP_SECONDS) -> float:
        """Solo per guardare: chi fa una richiesta usa `reserve` o `wait`."""
        with self._locked() as state:
            now = self.clock()
            return self._free_at(state, host_of(host), min_gap, now) - now

    def reserve(self, host: str, min_gap: float = MIN_HOST_GAP_SECONDS) -> float:
        """Prenota il turno (in modo atomico, prima di aspettare) e dice quanto aspettare."""
        key = host_of(host)
        today = datetime.fromtimestamp(self.clock(), UTC).date()
        refused = forbidden_reason(key) or forbidden_path_reason(host)
        if listed := refused or paused_reason(key, today):
            raise HostRefusedError(f"{key}: {listed}")
        with self._locked() as state:
            now = self.clock()
            slot = self._free_at(state, key, min_gap, now)
            self._book(state, key, slot)
        return max(0.0, slot - now)

    def wait(self, host: str, min_gap: float = MIN_HOST_GAP_SECONDS) -> float:
        seconds = self.reserve(host, min_gap)
        if seconds > 0:
            self.sleep(seconds)
        return seconds

    def _retry_host(self, host: str) -> str:
        """The exact host of a manual retry, checked before anything is used up."""
        key = host_of(host)
        if listed := forbidden_reason(key):
            raise HostRefusedError(f"{key}: fuori per sempre ({listed}): nessuna riprova")
        today = datetime.fromtimestamp(self.clock(), UTC).date()
        if paused_reason(key, today) is None:
            raise HostRefusedError(
                f"{key}: non è fermo, la riprova manuale non serve: usa il comando senza "
                "--riprova-manuale"
            )
        if host not in MANUAL_RETRY:
            exact = ", ".join(MANUAL_RETRY)
            raise HostRefusedError(
                f"«{host}» non è un nome ammesso per la riprova: scrivilo esattamente così: "
                f"{exact}. Niente di consumato"
            )
        return host

    def manual_retry(self, host: str) -> tuple[str, float]:
        """The one retry by hand of a paused host: returns the name to use and the seconds
        waited. Only for a host of MANUAL_RETRY written exactly, only from its day, only
        once; written in the register before the request. The line in the list stays."""
        entry = self._retry_host(host)
        key = host_of(entry)
        first_day, name, _ = MANUAL_RETRY[entry]
        if datetime.fromtimestamp(self.clock(), UTC).date() < first_day:
            raise HostRefusedError(
                f"{entry}: la riprova manuale è permessa dal {first_day:%d/%m/%Y}, non prima"
            )
        with self._locked() as state:
            used = f"riprova:{entry}"
            if used in state or self._rows(entry, MANUAL_NOTE):
                raise HostRefusedError(
                    f"{key}: la riprova manuale è già stata fatta, è una sola. Togli la riga "
                    "da PAUSED_HOSTS o sposta l'host in FORBIDDEN_HOSTS (vedi la guida)"
                )
            now = self.clock()
            slot = self._free_at(state, key, MIN_HOST_GAP_SECONDS, now)
            self._book(state, key, slot)
            state[used] = {"last": slot}
            self._write_row(slot, name, entry, MANUAL_NOTE)
        if slot > now:
            self.sleep(slot - now)
        return name, max(0.0, slot - now)

    def manual_follow_up(self, url: str) -> tuple[str, float]:
        """The second request of the same retry, for the hosts that allow it: after a first
        one that answered 200 with no verification page, within 15 minutes, once. It does
        not use up another retry."""
        text = url.strip()
        parts = urlsplit(text)
        key = host_of(text)
        entry = parts.netloc.lower()
        if parts.scheme != "https" or not key:
            raise HostRefusedError(f"{url}: serve l'indirizzo intero della pagina, con https://")
        if listed := forbidden_reason(key) or forbidden_path_reason(text):
            raise HostRefusedError(f"{key}: fuori per sempre ({listed}): nessuna riprova")
        if entry not in MANUAL_RETRY:
            raise HostRefusedError(f"{entry}: non ha una riprova manuale in corso")
        plan = MANUAL_RETRY[entry]
        if not plan.follow_up_allowed:
            raise HostRefusedError(
                f"{key}: per questo sito la riprova è solo robots.txt, niente seguito"
            )
        with self._locked() as state:
            first = self._rows(entry, MANUAL_NOTE)
            if not first:
                raise HostRefusedError(
                    f"{key}: prima va fatto il primo passo (--riprova-manuale, robots.txt)"
                )
            used = f"seguito:{entry}"
            if used in state or self._rows(entry, FOLLOW_UP_NOTE):
                raise HostRefusedError(f"{key}: il seguito è già stato fatto, è uno solo")
            outcomes = self._rows(entry, OUTCOME_NOTE)
            if not outcomes or outcomes[-1]["codice"] != 200 or outcomes[-1]["verifica"]:
                raise HostRefusedError(
                    f"{key}: il primo passo non risulta riuscito (200 senza pagina di "
                    "verifica): niente seguito"
                )
            now = self.clock()
            slot = self._free_at(state, key, MIN_HOST_GAP_SECONDS, now)
            began = datetime.fromisoformat(str(first[0]["data"])).timestamp()
            if slot - began > FOLLOW_UP_SECONDS:
                raise HostRefusedError(
                    f"{key}: sono passati più di 15 minuti dal primo passo: niente seguito"
                )
            self._book(state, key, slot)
            state[used] = {"last": slot}
            self._write_row(slot, plan.name, entry, FOLLOW_UP_NOTE, indirizzo=text)
        if slot > now:
            self.sleep(slot - now)
        return plan.name, max(0.0, slot - now)

    def manual_outcome(self, host: str, code: int | str, challenged: bool, **more: str) -> None:
        """What the site answered to a step of the retry: metadata only."""
        entry = host
        if entry not in MANUAL_RETRY:
            return
        with self._locked():
            self._write_row(
                self.clock(),
                MANUAL_RETRY[entry].name,
                entry,
                OUTCOME_NOTE,
                codice=code,
                verifica=challenged,
                **more,
            )

    def register(self, name: str, host: str, note: str, **more: object) -> None:
        """One line of metadata in the register of the manual requests."""
        with self._locked():
            self._write_row(self.clock(), name, host, note, **more)

    def _rows(self, entry: str, note: str) -> list[dict[str, object]]:
        register = self.folder / REGISTER_NAME
        written = register.read_text(encoding="utf-8") if register.exists() else ""
        rows = map(json.loads, written.splitlines())
        return [row for row in rows if row.get("host") == entry and row.get("nota") == note]

    def _write_row(self, at: float, name: str, entry: str, note: str, **more: object) -> None:
        row = {
            "data": datetime.fromtimestamp(at, UTC).isoformat(timespec="seconds"),
            "nome": name,
            "host": entry,
            "nota": note,
            **more,
        }
        with (self.folder / REGISTER_NAME).open("a", encoding="utf-8") as handle:
            handle.write(json.dumps(row, ensure_ascii=False) + "\n")

    def done(self, host: str) -> None:
        """La richiesta è finita: le pause contano da adesso."""
        with self._locked() as state:
            self._book(state, host_of(host), self.clock())


def main(argv: list[str] | None = None, turns: Turns | None = None) -> int:
    parser = argparse.ArgumentParser(description="Turno condiviso delle richieste a siti esterni.")
    parser.add_argument(
        "--host",
        required=True,
        help="meglio l'indirizzo intero: certi percorsi sono vietati anche se l'host no",
    )
    parser.add_argument(
        "--min-gap", type=float, default=MIN_HOST_GAP_SECONDS, help="Crawl-delay, se più alto"
    )
    action = parser.add_mutually_exclusive_group()
    action.add_argument("--fine", action="store_true", help="la richiesta è finita: segna l'ora")
    action.add_argument(
        "--riprova-manuale",
        action="store_true",
        help="la sola riprova a mano di un host in pausa, dal giorno previsto",
    )
    parser.add_argument(
        "--seguito",
        metavar="URL",
        help="con --riprova-manuale: la seconda richiesta, dove il sito la ammette",
    )
    args = parser.parse_args(argv)
    if args.seguito and not args.riprova_manuale:
        parser.error("--seguito vale solo con --riprova-manuale")
    if args.seguito and host_of(args.seguito) != host_of(args.host):
        parser.error("--seguito deve essere un indirizzo dello stesso sito di --host")
    turns = turns or Turns()
    host = host_of(args.host)
    if not host:
        parser.error("host vuoto")
    try:
        if args.fine:
            turns.done(host)
            print(f"[turno] {host}: richiesta finita")
        elif args.seguito:
            name, waited = turns.manual_follow_up(args.seguito)
            print(
                f"[turno] {host}: seguito della riprova (atteso {waited:.0f} s). Una sola "
                f"richiesta a quell'indirizzo, con il nome {name}."
            )
        elif args.riprova_manuale:
            name, waited = turns.manual_retry(args.host)
            print(
                f"[turno] {host}: riprova manuale (atteso {waited:.0f} s). Una sola richiesta, "
                f"robots.txt, con il nome {name}. La riga in PAUSED_HOSTS resta."
            )
        else:
            waited = turns.wait(args.host, args.min_gap)
            print(f"[turno] {host}: tocca a te (atteso {waited:.0f} s)")
    except (TurnBusyError, HostRefusedError) as exc:
        print(f"[turno] {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
