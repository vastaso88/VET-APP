import re
from pathlib import Path

import pytest

from packages.infrastructure.llm.sources.registry_seed import build_initial_seed_catalog

ROOT = Path(__file__).resolve().parents[2]


def test_registry_seed_catalog_contains_expected_registries_and_domains() -> None:
    catalog = build_initial_seed_catalog()

    registry_keys = {row["registry_key"] for row in catalog["registries"]}
    domain_hosts = {row["host"] for row in catalog["domains"]}

    assert {"ooir_jif", "research_com", "pjip_sjr", "avma_direct"} <= registry_keys
    assert {"ooir.org", "research.com", "pjip.org", "avmajournals.avma.org"} <= domain_hosts


def test_registry_seed_catalog_marks_ranking_sites_as_discovery_only() -> None:
    catalog = build_initial_seed_catalog()
    domains = {row["host"]: row for row in catalog["domains"]}

    assert domains["ooir.org"]["discovery_only"] is True
    assert domains["research.com"]["allowed_for_direct_ingest"] is False
    assert domains["pjip.org"]["allowed_for_direct_ingest"] is False
    assert domains["avmajournals.avma.org"]["allowed_for_direct_ingest"] is False


def test_registry_seed_never_ingests_hosts_whose_terms_forbid_programs() -> None:
    domains = {row["host"]: row for row in build_initial_seed_catalog()["domains"]}

    merck = domains["merckvetmanual.com"]
    assert merck["discovery_only"] is True
    assert merck["allowed_for_direct_ingest"] is False
    assert merck["evidence_policy"] == "curated_only"


def test_registry_seed_catalog_carries_the_ethology_welfare_and_duty_bodies() -> None:
    # Repositioning (docs/product/11 §4, 2.4): the positions the chat prefers
    # on behaviour, welfare and owners' duties come from official domains.
    catalog = build_initial_seed_catalog()
    domains = {row["host"]: row for row in catalog["domains"]}

    for host in (
        "icatcare.org",
        "fve.org",
        "fecava.org",
        "rspca.org.uk",
        "salute.gov.it",
        "fnovi.it",
        "eur-lex.europa.eu",
    ):
        assert host in domains, host
        assert domains[host]["discovery_only"] is False, host
        official = host in ("salute.gov.it", "eur-lex.europa.eu")
        assert domains[host]["allowed_for_direct_ingest"] is official, host
        policy = "allow_manual_docs" if official else "curated_only"
        assert domains[host]["evidence_policy"] == policy, host
    assert domains["salute.gov.it"]["source_kind"] == "government"
    assert domains["eur-lex.europa.eu"]["source_kind"] == "government"


# The hosts of class B1 (facts only, the text stays R) as the register of the facts had them on
# 23/12/2026. The register is private and not in CI: a new B1 host is added here by hand.
B1_HOSTS = (
    "vet.cornell.edu",
    "heartwormsociety.org",
    "australian.museum",
    "avsab.org",
    "esvce.org",
)


@pytest.mark.parametrize("host", B1_HOSTS)
def test_no_b1_host_is_ingested_directly(host: str) -> None:
    domains = {
        row["host"].removeprefix("www."): row for row in build_initial_seed_catalog()["domains"]
    }

    row = domains.get(host)
    if row is not None:
        assert row["allowed_for_direct_ingest"] is False, host
        assert row["evidence_policy"] == "curated_only", host


def test_the_sql_aligns_the_b1_rows_already_in_the_database() -> None:
    sql = (ROOT / "scripts/setup/supabase_llm_sources_schema.sql").read_text(encoding="utf-8")
    start = sql.index("-- Classe B1 (Normativa, 23/12/2026)")
    tail = sql[start : sql.index("-- Otto host senza permesso sul testo")]

    assert "allowed_for_direct_ingest = false" in tail and "'curated_only'" in tail
    assert "where host in ('esvce.org', 'avsab.org')" in tail


# Decided by Normativa on 23/12/2026: no permission on the text, whatever the basis.
TEXT_NOT_ALLOWED = (
    "icatcare.org",
    "rspca.org.uk",
    "fve.org",
    "fecava.org",
    "wsava.org",
    "aaha.org",
    "fnovi.it",
    "avmajournals.avma.org",
)


def test_the_eight_hosts_without_permission_on_the_text_are_not_ingested() -> None:
    domains = {
        row["host"].removeprefix("www."): row for row in build_initial_seed_catalog()["domains"]
    }

    for host in TEXT_NOT_ALLOWED:
        row = domains[host]
        assert row["allowed_for_direct_ingest"] is False, host
        assert row["evidence_policy"] == "curated_only", host
        assert "Normativa, 23/12/2026" in row["notes"], host


def test_the_sql_names_exactly_the_same_eight_hosts_with_the_same_notes() -> None:
    sql = (ROOT / "scripts/setup/supabase_llm_sources_schema.sql").read_text(encoding="utf-8")
    update = sql[sql.index("-- Otto host senza permesso sul testo") :]
    rows = dict(re.findall(r"^    \('([^']+)', '([^']+)'\)", update, re.MULTILINE))
    domains = {row["host"]: row for row in build_initial_seed_catalog()["domains"]}

    assert set(rows) == set(TEXT_NOT_ALLOWED)
    assert rows == {host: domains[host]["notes"] for host in TEXT_NOT_ALLOWED}


def test_the_migration_gives_an_existing_database_the_values_of_the_seed() -> None:
    sql = (
        ROOT / "supabase/migrations/20261224180000_source_registry_text_not_allowed.sql"
    ).read_text(encoding="utf-8")
    domains = {row["host"]: row for row in build_initial_seed_catalog()["domains"]}
    closed = {
        host: (discovery == "true", note)
        for host, discovery, note in re.findall(
            r"^        \('([^']+)', (true|false), '([^']+)'\)", sql, re.MULTILINE
        )
    }

    assert set(closed) == {*TEXT_NOT_ALLOWED, "esvce.org", "avsab.org", "merckvetmanual.com"}
    for host, (discovery_only, note) in closed.items():
        row = domains[host]
        assert (row["discovery_only"], row["notes"]) == (discovery_only, note), host
        assert row["allowed_for_direct_ingest"] is False, host
        assert row["evidence_policy"] == "curated_only", host
    assert domains["pmc.ncbi.nlm.nih.gov"]["notes"].replace("'", "''") in sql
