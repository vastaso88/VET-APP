"""Controllo delle 6 parole (doc 20 §23.13, condizione 4): un fatto riscritto non copia la pagina.

La strada B prende da una pagina solo i fatti, con parole nostre. Questo controllo cerca nel
testo nostro ogni sequenza di almeno 6 parole uguali a una sequenza della pagina; se ne trova,
la nota va riscritta. Si usa mentre il testo della pagina è ancora in memoria (o in un file
temporaneo da cancellare subito dopo): il testo della pagina non si conserva.

Uso da riga di comando:  python -m scripts.sources.overlap NOTA.txt PAGINA.txt
Esce con 1 (e stampa le sequenze) se la nota copia almeno 6 parole di fila.
"""

from __future__ import annotations

import re
import sys
import unicodedata
from pathlib import Path

RUN_WORDS = 6
_WORD = re.compile(r"[^\W_]+(?:['’][^\W_]+)?", re.UNICODE)


def words(text: str) -> list[str]:
    """Parole in minuscolo, senza accenti né punteggiatura: «È» e «e» contano uguali."""
    plain = unicodedata.normalize("NFKD", text.casefold())
    plain = "".join(ch for ch in plain if not unicodedata.combining(ch))
    return _WORD.findall(plain)


def shared_runs(note: str, page: str, n: int = RUN_WORDS) -> list[str]:
    """Le sequenze di almeno `n` parole della nota che compaiono identiche nella pagina."""
    page_words = words(page)
    grams = {tuple(page_words[i : i + n]) for i in range(len(page_words) - n + 1)}
    note_words = words(note)
    found: list[str] = []
    i = 0
    while i <= len(note_words) - n:
        if tuple(note_words[i : i + n]) in grams:
            j = i + n  # allunga la sequenza finché resta uguale
            while j < len(note_words) and tuple(note_words[j - n + 1 : j + 1]) in grams:
                j += 1
            found.append(" ".join(note_words[i:j]))
            i = j
        else:
            i += 1
    return found


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print("uso: python -m scripts.sources.overlap NOTA.txt PAGINA.txt", file=sys.stderr)
        return 2
    note, page = (Path(a).read_text("utf-8") for a in argv)
    runs = shared_runs(note, page)
    for run in runs:
        print(f"copiate {len(run.split())} parole di fila: «{run}»")
    if not runs:
        print("ok: nessuna sequenza di 6 parole uguale alla pagina")
    return 1 if runs else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
