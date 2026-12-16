from pydantic import BaseModel, Field


class EvidenceSource(BaseModel):
    title: str
    journal: str | None = None
    year: int | None = None
    doi: str | None = None
    pmid: str | None = None
    tier: str = "C"
    """Methodological/publication-type reliability (spec v3 §2, guideline >
    systematic review > RCT > ... > case report)."""
    access_depth: str = "C"
    """A distinct axis from `tier` (spec v3 §21): how much of the source we
    can actually see — A=full text legally accessible, B=guideline/
    consensus document, C=metadata/abstract only, D=secondary
    professional/owner-facing content. Deliberately not reusing the same
    A-D letters' meaning as `tier`."""
    clinical_domain: str = "general"
    species: str = "other"
    # The species families the content really covers, declared on the catalogue entry (collaudo
    # round 2, K16: a dog-and-cat behaviour review filed as "other" came under rabbits and fish).
    # None: no declaration, `species` alone decides.
    species_scope: tuple[str, ...] | None = None
    snippet: str | None = None
    source_url: str | None = None
    # The documents a fixed note comes from: keys of `source_works.WORKS`, whose structured data
    # feed the site page «Fonti e licenze» (docs/compliance/20 §4.5). Never sent anywhere.
    work_ids: tuple[str, ...] = Field(default=(), exclude=True)
