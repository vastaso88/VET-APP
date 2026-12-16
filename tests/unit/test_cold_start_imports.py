"""Cold start of the serverless function: every cold instance imports `app` (Vercel's entry
point) before it answers, even `GET /health`. The heavy SDKs must wait for the request that
needs them: anthropic alone cost about two seconds of every cold start.

Each check runs in a fresh interpreter (this process has imported everything already), local
configuration only: no database, no provider, nothing leaves the machine."""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
# Imported only by the request that uses them (the chat, a PDF upload, the admin dashboard,
# a database client), never by the import of the app.
LAZY_SDKS = ("anthropic", "pypdf", "postgrest", "supabase")
LOCAL_ENV = {
    "SUPABASE_URL": "",
    "ENVIRONMENT": "development",
    "AUTH_BACKEND": "bootstrap",
    "PERSISTENCE_BACKEND": "in_memory",
    "EVIDENCE_BACKEND": "in_memory",
    "BOOTSTRAP_USER_ID": "demo-user",
    "BOOTSTRAP_USER_EMAIL": "demo@example.com",
    "LLM_PROVIDER": "anthropic",
    "ANTHROPIC_API_KEY": "placeholder-not-a-key",
}


def _run(code: str) -> dict[str, object]:
    result = subprocess.run(
        [sys.executable, "-c", code],
        cwd=ROOT,
        env={**os.environ, **LOCAL_ENV},
        capture_output=True,
        text=True,
        timeout=120,
        check=False,
    )
    assert result.returncode == 0, result.stderr[-2000:]
    loaded: dict[str, object] = json.loads(result.stdout.strip().splitlines()[-1])
    return loaded


def test_importing_the_app_imports_no_heavy_sdk() -> None:
    loaded = _run(
        "import json, sys\n"
        "import app  # noqa: F401\n"
        f"print(json.dumps({{m: m in sys.modules for m in {LAZY_SDKS!r}}}))\n"
    )
    assert loaded == dict.fromkeys(LAZY_SDKS, False)


def test_the_container_builds_the_anthropic_client_only_at_the_first_call() -> None:
    """The container is built at the first request; the SDK waits for the first chat call,
    and then it is the real `anthropic.Anthropic` client (built, no request sent)."""
    loaded = _run(
        "import json, sys\n"
        "from packages.bootstrap.container import get_container\n"
        "inner = get_container().llm_client.inner\n"
        "before = 'anthropic' in sys.modules\n"
        "sdk = inner._sdk()\n"
        "print(json.dumps({\n"
        "    'inner': type(inner).__name__,\n"
        "    'before': before,\n"
        "    'class': type(sdk).__module__.split('.')[0] + '.' + type(sdk).__name__,\n"
        "    'same': inner._sdk() is sdk,\n"
        "}))\n"
    )
    assert loaded == {
        "inner": "AnthropicLLMClient",
        "before": False,
        "class": "anthropic.Anthropic",
        "same": True,
    }
