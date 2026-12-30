"""Europe PMC: solo licenze aperte scritte nel documento, mai NC, ND, SA o non aperti."""

from __future__ import annotations

from typing import Any

from scripts.sources import europepmc as E


def _item(**kw: Any) -> dict[str, Any]:
    base: dict[str, Any] = {
        "title": "A review.",
        "license": "cc by",
        "isOpenAccess": "Y",
        "doi": "10.1/x",
        "pubTypeList": {"pubType": ["review-article"]},
    }
    return {**base, **kw}


def test_only_cc_by_and_cc0_open_access_documents_are_kept() -> None:
    payload = {
        "resultList": {
            "result": [
                _item(),
                _item(license="cc0", doi="10.1/y"),
                _item(license="cc by-nc"),
                _item(license="cc by-nd"),
                _item(license="cc by-sa"),
                _item(license=""),
                _item(isOpenAccess="N"),
            ]
        }
    }
    found = E.parse(payload)
    assert [a.license for a in found] == ["cc by", "cc0"]
    assert found[0].title == "A review" and found[0].url == "https://doi.org/10.1/x"


def test_query_filters_the_licence_at_the_source_too() -> None:
    url = E.search_url("TITLE:dog")
    assert url.startswith("https://www.ebi.ac.uk/europepmc/webservices/rest/search?")
    assert "cc+by" in url and "OPEN_ACCESS" in url
