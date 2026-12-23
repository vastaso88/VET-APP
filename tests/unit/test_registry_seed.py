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
    assert domains["avmajournals.avma.org"]["allowed_for_direct_ingest"] is True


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
        assert domains[host]["allowed_for_direct_ingest"] is True, host
        assert domains[host]["evidence_policy"] == "allow_manual_docs", host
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
    tail = sql[sql.rindex("update ai.trusted_source_domains") :]

    assert "allowed_for_direct_ingest = false" in tail and "'curated_only'" in tail
    assert "where host in ('esvce.org', 'avsab.org')" in tail
