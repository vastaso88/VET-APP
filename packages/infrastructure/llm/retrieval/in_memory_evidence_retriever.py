import re

from packages.core.application.ports.evidence_retriever import (
    EvidenceRetrievalRequest,
    EvidenceRetriever,
)
from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.safety.emergency_patterns import normalize_for_matching
from packages.infrastructure.llm.retrieval.curated_awareness_evidence_retriever import (
    AWARENESS_CATALOG,
    awareness_sources_for,
)
from packages.infrastructure.llm.retrieval.curated_husbandry_evidence_retriever import (
    HUSBANDRY_CATALOG,
)

_GENERIC_CATALOG = [
    EvidenceSource(
        title="AAHA Canine Life Stage Guidelines",
        journal="Journal of the American Animal Hospital Association",
        year=2023,
        tier="A",
        clinical_domain="preventive",
        species="dog",
        snippet=(
            "Preventive care plans should be adapted to age, lifestyle, vaccination "
            "status, and risk exposure."
        ),
    ),
    EvidenceSource(
        title="2024 Feline Chronic Kidney Disease Review",
        journal="Journal of Feline Medicine and Surgery",
        year=2024,
        tier="A",
        clinical_domain="nutrition",
        species="cat",
        snippet=(
            "Nutritional support and hydration monitoring remain central in feline CKD management."
        ),
    ),
    EvidenceSource(
        title="Small Animal Coughing: Diagnostic Approach Review",
        journal="Veterinary Clinics of North America: Small Animal Practice",
        year=2022,
        tier="B",
        clinical_domain="clinical",
        species="dog",
        snippet=(
            "Persistent coughing requires assessment of duration, respiratory "
            "effort, and associated systemic signs."
        ),
    ),
    EvidenceSource(
        title="Nutritional Assessment Guidelines for Dogs and Cats",
        journal="WSAVA Global Nutrition Committee",
        year=2021,
        tier="A",
        clinical_domain="nutrition",
        species="other",
        species_scope=("dog", "cat"),
        snippet=(
            "Reduced appetite should be evaluated together with hydration, body "
            "condition, and concurrent disease."
        ),
    ),
    EvidenceSource(
        title="Behavior Problems in Companion Animals",
        journal="Veterinary Clinics of North America: Small Animal Practice",
        year=2020,
        tier="B",
        clinical_domain="behavior",
        species="other",
        # small animal practice: dogs and cats (K16, collaudo round 2)
        species_scope=("dog", "cat"),
        snippet=(
            "Behavior complaints should be assessed with environment, triggers, "
            "and reinforcement history."
        ),
    ),
]

# The curated husbandry catalog lives in its own module (shared with the
# scientific_multi/europe_pmc container wiring — see
# curated_husbandry_evidence_retriever.py) rather than being duplicated
# here; concatenated in so the plain in-memory backend used by tests keeps
# covering husbandry questions in one retriever.
CATALOG = _GENERIC_CATALOG + HUSBANDRY_CATALOG + AWARENESS_CATALOG

QUERY_HINTS: dict[str, tuple[str, ...]] = {
    "clinical_question": ("tosse", "tossisce", "cough", "vomita", "vomit", "diarrea"),
    "nutrition_question": ("mangia", "aliment", "dieta", "nutrition"),
    "behavior_question": ("ansia", "abbaia", "graffia", "aggress", "comport"),
    "preventive_care": ("vaccin", "preven", "checkup", "profilassi"),
    "husbandry_question": (
        "uvb",
        "terrario",
        "teca",
        "riscaldamento",
        "lampada",
        "termostato",
        "basking",
        "substrato",
        "acquario",
        "vasca",
        "ciclo dell'azoto",
        "ciclaggio",
        "filtro",
        "sole diretto",
        "luce diretta del sole",
        "raggi diretti del sole",
        "prendere il sole",
        "esposizione al sole",
        "gabbia",
        "arricchimento",
        "arricchire",
    ),
}


# A review on one disease only when the question is about it (collaudo round 2, Giulia: «Small
# Animal Coughing» under a question on a puppy's sleep; it came for every clinical question).
_ONLY_ON_ITS_TOPIC = {
    "Small Animal Coughing: Diagnostic Approach Review": re.compile(
        r"\b(?:toss\w*|cough\w*|husten\w*|tou\w*|tos)\b"
    ),
    "2024 Feline Chronic Kidney Disease Review": re.compile(
        r"\b(?:ren[ei]|renal\w*|kidney\w*|niere\w*|rein\w*|rinon\w*|insufficienza renale|"
        r"creatinin\w*|urea|sdma|beve (?:tanto|molto|di piu)|drinks? (?:a lot|more))\b"
    ),
}


class InMemoryEvidenceRetriever(EvidenceRetriever):
    def retrieve(self, request: EvidenceRetrievalRequest) -> list[EvidenceSource]:
        domain = self._domain_from_request(request)
        catalog = _GENERIC_CATALOG + HUSBANDRY_CATALOG + awareness_sources_for(request.query)
        query = normalize_for_matching(request.query)
        results = [
            source
            for source in catalog
            if (source.species == request.species or source.species == "other")
            and (source.species_scope is None or request.species in source.species_scope)
            and source.clinical_domain == domain
            and (
                source.title not in _ONLY_ON_ITS_TOPIC
                or bool(_ONLY_ON_ITS_TOPIC[source.title].search(query))
            )
        ]
        return results[: request.max_results]

    @staticmethod
    def _domain_from_request(request: EvidenceRetrievalRequest) -> str:
        query = request.query.lower()
        for intent, hints in QUERY_HINTS.items():
            if request.intent == intent or any(hint in query for hint in hints):
                return {
                    "clinical_question": "clinical",
                    "nutrition_question": "nutrition",
                    "behavior_question": "behavior",
                    "preventive_care": "preventive",
                    "husbandry_question": "husbandry",
                    "everyday_question": "behavior",
                }[intent]
        if request.intent == "everyday_question":
            return "behavior"
        return "general"
