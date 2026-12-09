"""Two requests that reach a cold instance together share one container, built once (twin,
9 Dec 2026: two 500s at the first Mercatino opening after a pause)."""

from __future__ import annotations

import threading
from typing import Any

import pytest

from packages.bootstrap import container as container_module


def test_concurrent_first_requests_build_one_container(monkeypatch: pytest.MonkeyPatch) -> None:
    builds: list[object] = []
    started = threading.Barrier(8)

    class SlowContainer:
        def __init__(self, settings: Any) -> None:
            builds.append(self)
            threading.Event().wait(0.05)  # a slow first build, as on a cold instance

    monkeypatch.setattr(container_module, "ApplicationContainer", SlowContainer)
    container_module.reset_container()
    seen: list[object] = []

    def first_request() -> None:
        started.wait()
        seen.append(container_module.get_container())

    threads = [threading.Thread(target=first_request) for _ in range(8)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    container_module.reset_container()

    assert len(builds) == 1
    assert all(item is builds[0] for item in seen)
