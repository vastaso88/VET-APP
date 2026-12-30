"""Every `security definer` function the SQL scripts declare that a client could call through
PostgREST (anything but a trigger function) must be revoked from public/anon/authenticated and
granted to service_role only — found by the git manager on build 32: without it, anyone with
the app's anon key could add tokens to the shared daily budget or lock another owner out.

All of `scripts/setup/*.sql` and `supabase/migrations/*.sql` are read (passive security review
of 8/12/2026: the test read the main schema only, and its pattern skipped a function written
`language sql stable security definer`). The attributes are read wherever Postgres accepts
them: between `returns` and the body, or after the body. The revoke and the grant must be in
the same file as the `create`, after it (`create or replace` keeps the grants, a fresh
`create` does not)."""

from __future__ import annotations

import re
from dataclasses import dataclass
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
SQL_FILES = sorted(
    [*(ROOT / "scripts/setup").glob("*.sql"), *(ROOT / "supabase/migrations").glob("*.sql")]
)

# Functions the RLS policies call: they read only the caller's own rows (auth.uid()), so the
# signed-in role keeps execute. Each must still be revoked from public and anon.
RLS_HELPERS = frozenset(
    {
        "caller_account_closing",
        "caller_can_write",
        "caller_max_pets",
        "marketplace_caller_is_restricted",
    }
)

# Any schema is parsed, so that every `security definer` is accounted for; only `public` is
# reachable through PostgREST and checked for grants.
_HEADER = re.compile(
    r"create\s+(?:or\s+replace\s+)?function\s+(?:(\w+)\.)?(\w+)\s*\((.*?)\)\s*returns\s+",
    re.IGNORECASE | re.DOTALL,
)
_DOLLAR = re.compile(r"\$(\w*)\$")
_DEFINER = re.compile(r"\bsecurity\s+definer\b", re.IGNORECASE)


@dataclass(frozen=True)
class _Function:
    file: Path
    schema: str
    name: str
    signature: str
    returns_trigger: bool
    definer: bool
    end: int  # where the statement ends in the file's text


def _signature_types(parameters: str) -> str:
    """ "p_day date, p_model text default 'x'" -> "date, text"."""
    types: list[str] = []
    for parameter in [p.strip() for p in parameters.split(",") if p.strip()]:
        words = re.sub(r"\s+default\s+.*$", "", parameter, flags=re.IGNORECASE).split()
        words = [w for w in words if w.lower() not in {"in", "inout", "variadic"}]
        types.append(" ".join(words[1:]) if len(words) > 1 else words[0])
    return ", ".join(types)


def _normalized(sql: str) -> str:
    return re.sub(r"\s+", " ", sql.lower())


def _strip_comments(sql: str) -> str:
    return re.sub(r"--[^\n]*", "", sql)


def _functions(path: Path) -> list[_Function]:
    sql = _strip_comments(path.read_text(encoding="utf-8"))
    found: list[_Function] = []
    position = 0
    while (header := _HEADER.search(sql, position)) is not None:
        schema = (header.group(1) or "public").lower()
        name, parameters = header.group(2), header.group(3)
        opening = _DOLLAR.search(sql, header.end())
        assert opening is not None, f"{path.name}: {name} has no $$ body"
        tag = opening.group(0)
        closing = sql.find(tag, opening.end())
        assert closing >= 0, f"{path.name}: {name} body is not closed"
        statement_end = sql.find(";", closing + len(tag))
        statement_end = len(sql) if statement_end < 0 else statement_end
        before_body = sql[header.end() : opening.start()]
        after_body = sql[closing + len(tag) : statement_end]
        attributes = f"{before_body} {after_body}"
        signature = re.sub(r"\s+", " ", f"{schema}.{name}({_signature_types(parameters)})".lower())
        found.append(
            _Function(
                file=path,
                schema=schema,
                name=name,
                signature=signature,
                returns_trigger=before_body.strip().lower().startswith("trigger"),
                definer=bool(_DEFINER.search(attributes)),
                end=statement_end,
            )
        )
        position = statement_end
    return found


def _revoked(sql_after: str, signature: str, roles: tuple[str, ...]) -> bool:
    pattern = re.compile(
        r"revoke\s+(?:all|execute)(?:\s+privileges)?\s+on\s+function\s+"
        + re.escape(signature)
        + r"\s+from\s+([^;]+);"
    )
    for match in pattern.finditer(sql_after):
        granted_away = {role.strip() for role in match.group(1).split(",")}
        if set(roles) <= granted_away:
            return True
    return False


def _granted(sql_after: str, signature: str, role: str) -> bool:
    pattern = re.compile(
        r"grant\s+(?:all|execute)(?:\s+privileges)?\s+on\s+function\s+"
        + re.escape(signature)
        + r"\s+to\s+([^;]+);"
    )
    return any(
        role in {r.strip() for r in match.group(1).split(",")}
        for match in pattern.finditer(sql_after)
    )


def _problems(path: Path) -> tuple[list[str], list[str]]:
    """(problems, names checked) for one SQL file."""
    problems: list[str] = []
    checked: list[str] = []
    text = _strip_comments(path.read_text(encoding="utf-8"))
    for function in _functions(path):
        if not function.definer or function.returns_trigger or function.schema != "public":
            continue
        after = _normalized(text[function.end :])
        where = f"{path.name}: {function.signature}"
        if function.name in RLS_HELPERS:
            if not _revoked(after, function.signature, ("public", "anon")):
                problems.append(f"{where}: missing revoke from public, anon")
            if _granted(after, function.signature, "anon"):
                problems.append(f"{where}: granted to anon")
        else:
            if not _revoked(after, function.signature, ("public", "anon", "authenticated")):
                problems.append(f"{where}: missing revoke from public, anon, authenticated")
            if not _granted(after, function.signature, "service_role"):
                problems.append(f"{where}: missing grant to service_role")
            for role in ("anon", "authenticated", "public"):
                if _granted(after, function.signature, role):
                    problems.append(f"{where}: granted to {role}")
        checked.append(function.name)
    return problems, checked


def test_every_callable_security_definer_function_is_service_role_only() -> None:
    problems: list[str] = []
    checked: set[str] = set()
    for path in SQL_FILES:
        file_problems, names = _problems(path)
        problems.extend(file_problems)
        checked.update(names)
    assert problems == []
    # The functions this test exists for are among those checked, including the ones the
    # old pattern missed (`stable security definer`, outside the main schema).
    for expected in (
        "llm_usage_add",
        "chat_user_daily_usage_add",
        "admin_users_directory",
        "account_consent_record",
        "caller_account_closing",
    ):
        assert expected in checked, expected


@pytest.mark.parametrize("path", SQL_FILES, ids=lambda path: path.name)
def test_every_security_definer_is_seen_by_the_parser(path: Path) -> None:
    """A `security definer` the parser does not attach to a function would skip the check
    silently: the count in the text and the parsed count must match, file by file."""
    text = _strip_comments(path.read_text(encoding="utf-8"))
    in_text = len(_DEFINER.findall(text))

    parsed = sum(1 for function in _functions(path) if function.definer)

    assert parsed == in_text


@pytest.mark.parametrize(
    "body",
    [
        # The case the old pattern skipped: a modifier between `language` and `security`.
        "returns jsonb language sql stable security definer set search_path = '' as $$ "
        "select '{}'::jsonb $$;",
        # Attributes after the body.
        "returns integer as $fn$ begin return 1; end; $fn$ language plpgsql volatile "
        "security definer;",
    ],
)
def test_a_definer_function_without_its_revoke_fails(body: str, tmp_path: Path) -> None:
    script = tmp_path / "missing.sql"
    script.write_text(f"create or replace function public.leaky(p_q text)\n{body}\n")

    problems, checked = _problems(script)

    assert checked == ["leaky"]
    assert any("missing revoke" in problem for problem in problems)
    assert any("missing grant" in problem for problem in problems)


def test_a_definer_function_with_revoke_and_grant_passes(tmp_path: Path) -> None:
    script = tmp_path / "fine.sql"
    script.write_text(
        "create or replace function public.tidy(p_q text, p_n integer default 5)\n"
        "returns jsonb language sql stable security definer set search_path = '' as $$\n"
        "    select '{}'::jsonb\n$$;\n"
        "revoke all on function public.tidy(text, integer)\n"
        "    from public, anon, authenticated;\n"
        "grant execute on function public.tidy(text, integer) to service_role;\n"
    )

    assert _problems(script) == ([], ["tidy"])


def test_an_invoker_function_is_not_checked(tmp_path: Path) -> None:
    script = tmp_path / "invoker.sql"
    script.write_text(
        "create or replace function public.plain(p_q text) returns text\n"
        "language sql stable security invoker as $$ select p_q $$;\n"
    )

    assert _problems(script) == ([], [])
