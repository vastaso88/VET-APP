"""Revisioni ad accesso aperto da Europe PMC (doc 20 §12-14, parere 17/11): solo l'API REST.

Il sito europepmc.org ha `ai-train=no` e non si legge; l'API sta su www.ebi.ac.uk, una richiesta
ogni 10 secondi (il Fetcher). Si tengono SOLO le voci ad accesso aperto con licenza `cc by` o
`cc0` scritta nel metadato di quella voce: mai NC, ND, SA, mai gli abstract degli articoli non
aperti. La prova della licenza è il campo `license` della risposta, per documento.
"""

from __future__ import annotations

import json
import urllib.parse
from dataclasses import dataclass
from typing import Any

from scripts.sources.fetcher import Fetcher

API = "https://www.ebi.ac.uk/europepmc/webservices/rest/search"
OPEN_LICENSES = ("cc by", "cc0")


@dataclass
class Article:
    title: str
    journal: str
    year: str
    authors: str
    doi: str
    pmid: str
    license: str
    types: str
    abstract: str
    cited: int

    @property
    def url(self) -> str:
        if self.doi:
            return f"https://doi.org/{self.doi}"
        return f"https://europepmc.org/article/MED/{self.pmid}"


def search_url(query: str, size: int = 25) -> str:
    full = f'({query}) AND OPEN_ACCESS:y AND (LICENSE:"cc by" OR LICENSE:"cc0")'
    params = {"query": full, "format": "json", "resultType": "core", "pageSize": str(size)}
    return f"{API}?{urllib.parse.urlencode(params)}"


def parse(payload: dict[str, Any]) -> list[Article]:
    """Solo licenze aperte scritte nel metadato; il resto si scarta."""
    out: list[Article] = []
    for item in payload.get("resultList", {}).get("result", []):
        licence = str(item.get("license", "")).strip().lower()
        if licence not in OPEN_LICENSES or item.get("isOpenAccess") != "Y":
            continue
        journal = item.get("journalInfo", {}).get("journal", {}).get("title", "")
        types = item.get("pubTypeList", {}).get("pubType", [])
        out.append(
            Article(
                title=str(item.get("title", "")).strip().rstrip("."),
                journal=str(journal),
                year=str(item.get("pubYear", "")),
                authors=str(item.get("authorString", "")),
                doi=str(item.get("doi", "")),
                pmid=str(item.get("pmid", "")),
                license=licence,
                types="; ".join(types) if isinstance(types, list) else str(types),
                abstract=str(item.get("abstractText", "")),
                cited=int(item.get("citedByCount", 0) or 0),
            )
        )
    return out


def search(fetcher: Fetcher, query: str, size: int = 25) -> list[Article]:
    page = fetcher.get(search_url(query, size), accept="application/json", purpose="fonte_verde")
    if page.status != 200:
        return []
    return parse(json.loads(page.body.decode("utf-8", "replace")))
