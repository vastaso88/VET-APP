"""Article pages of PMC are refused by address, by every reader that knows it; robots.txt,
the pages of the terms and tools and the other hosts are not. No request is made."""

from __future__ import annotations

import io
import sys
import urllib.error
from datetime import UTC, datetime
from email.message import Message
from pathlib import Path
from typing import Any

import pytest

from packages.infrastructure.compliance import legislative_watch as watch
from packages.infrastructure.news.feed_reader import HttpPetNewsFeedReader
from packages.infrastructure.news.feeds import NewsFeed
from packages.infrastructure.web.fetch_state import InMemoryFetchStateStore
from packages.infrastructure.web.http import Response
from packages.shared.config.external_hosts import forbidden_path_reason
from scripts.requests import turno
from scripts.sources import fetcher as cercafonti

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts" / "radar"))

import robots_gate  # type: ignore[import-not-found]  # noqa: E402

PMC = "https://pmc.ncbi.nlm.nih.gov"
ARTICLES = [
    f"{PMC}/articles/PMC123",
    f"{PMC}/articles/PMC123/pdf/x.pdf",
    f"{PMC}//articles/PMC123",
    f"{PMC}/about/../articles/PMC123",
    f"{PMC}/%61rticles/PMC123",
    "https://www.pmc.ncbi.nlm.nih.gov/Articles/PMC123",
    "https://www.ncbi.nlm.nih.gov/pmc/articles/PMC123",
    "https://www.ncbi.nlm.nih.gov/pmc//articles/PMC123/",
]
ALLOWED = [
    f"{PMC}/robots.txt",
    f"{PMC}/about/copyright/",
    f"{PMC}/tools/pmcaws/",
    f"{PMC}/articles",
    "https://www.ncbi.nlm.nih.gov/home/about/policies/",
    "https://www.ncbi.nlm.nih.gov/robots.txt",
    "https://www.ncbi.nlm.nih.gov/pmc/about/copyright/",
    "https://www.ncbi.nlm.nih.gov/articles/PMC123",
    "https://pubmed.ncbi.nlm.nih.gov/articles/1/",
    "https://example.org/articles/PMC123",
]


def _never(*args: Any, **kwargs: Any) -> Any:
    raise AssertionError("an article page was asked")


@pytest.mark.parametrize("url", ARTICLES)
def test_the_list_refuses_article_pages(url: str) -> None:
    assert "PMC" in (forbidden_path_reason(url) or "")
    assert forbidden_path_reason(url.removeprefix("https://"))


@pytest.mark.parametrize("url", ALLOWED)
def test_the_list_leaves_the_rest_alone(url: str) -> None:
    assert forbidden_path_reason(url) is None


@pytest.mark.parametrize("url", ARTICLES)
def test_every_reader_refuses_the_article(url: str, tmp_path: Path) -> None:
    class Opener:
        open = staticmethod(_never)

    reader = cercafonti.Fetcher(tmp_path / "f", opener=Opener(), sleep=_never)  # type: ignore[arg-type]
    with pytest.raises(cercafonti.Blocked, match="PMC"):
        reader.get(url, purpose="fonte_verde")
    assert reader.requests_made == 0

    store = InMemoryFetchStateStore()
    feed = NewsFeed("x", "X", url, "t", "IT")
    assert HttpPetNewsFeedReader(store, transport=_never, feeds=(feed,)).read_next("IT") == []
    assert [row["outcome"].startswith("saltato") for row in store.requests] == [True]

    source = watch.LegislativeSource("x", "X", url)
    session = watch.PoliteSession(transport=_never, sleep=_never)
    state: dict[str, Any] = {"sources": {}, "hosts": {}}
    now = datetime(2027, 6, 1, tzinfo=UTC)
    assert watch.run(state, tmp_path / "w", sources=[source], session=session, now=now) == []
    assert "saltata" in session.register[0]["outcome"]

    gate = robots_gate.RobotsGate(tmp_path / "r", "QuokkaImport/1.0", fetch=_never, sleep=_never)
    with pytest.raises(robots_gate.RobotsRefusedError, match="PMC"):
        gate.check(url)

    with pytest.raises(turno.HostRefusedError, match="PMC"):
        turno.Turns(sleep=_never).wait(url)
    assert turno.main(["--host", url]) == 2


def test_robots_and_the_terms_of_pmc_are_still_read(tmp_path: Path) -> None:
    asked: list[str] = []

    class Opener:
        def open(self, request: Any, timeout: float = 0) -> Any:
            asked.append(request.full_url)
            headers = Message()
            status = 404
            if not request.full_url.endswith("robots.txt"):
                status, headers["Location"] = 301, f"{PMC}/articles/PMC123"
            raise urllib.error.HTTPError(request.full_url, status, "x", headers, io.BytesIO(b""))

    reader = cercafonti.Fetcher(
        tmp_path,
        opener=Opener(),  # type: ignore[arg-type]
        sleep=lambda _s: None,
        check_tdmrep=False,
    )
    # the terms page is asked; where it sends us, an article, is not
    with pytest.raises(cercafonti.Blocked, match="PMC"):
        reader.get(f"{PMC}/about/copyright/", purpose="fonte_verde")
    assert asked == [f"{PMC}/robots.txt", f"{PMC}/about/copyright/"]

    gate = robots_gate.RobotsGate(
        tmp_path / "r", "QuokkaImport/1.0", fetch=lambda _u: (404, ""), sleep=lambda _s: None
    )
    gate.check(f"{PMC}/tools/pmcaws/")
    assert turno.Turns(tmp_path / "t", jitter=lambda: 0.0).reserve(f"{PMC}/about/copyright/") == 0


def test_the_watch_does_not_follow_a_redirect_to_an_article() -> None:
    asked: list[str] = []

    def transport(url: str, agent: str, accept: str) -> Response:
        asked.append(url)
        return Response(301, headers={"location": f"{PMC}/articles/PMC123"})

    session = watch.PoliteSession(transport=transport, sleep=lambda _s: None)
    with pytest.raises(watch._Unreadable, match="PMC"):
        watch._follow(session, f"{PMC}/about/copyright/", "text/html")
    assert asked == [f"{PMC}/about/copyright/"]
