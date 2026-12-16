"""Collaudo round 2, the touch-ups and the off-topic sources (9/12/2026)."""

from __future__ import annotations

from packages.core.application.ports.evidence_retriever import EvidenceRetrievalRequest
from packages.core.application.services.chat_orchestrator import _without_a_repeated_vet_now
from packages.core.application.services.natural_answer_prompt import (
    _ONE_FORM_OF_ADDRESS,
    _OWNERS_GENDER_UNKNOWN,
)
from packages.core.domain.conversation.known_slips import without_known_slips
from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.knowledge.relevance import names_another_animal_of_the_family
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)


def _titles(query: str, species: str, intent: str) -> list[str]:
    found = InMemoryEvidenceRetriever().retrieve(
        EvidenceRetrievalRequest(query=query, species=species, intent=intent)
    )
    return [source.title for source in found]


def test_the_coughing_review_comes_only_for_a_cough() -> None:
    title = "Small Animal Coughing: Diagnostic Approach Review"
    assert title not in _titles("Il cucciolo dorme 14 ore, va bene?", "dog", "clinical_question")
    assert title in _titles("Il cane tossisce da tre giorni", "dog", "clinical_question")


def test_the_kidney_review_comes_only_for_the_kidneys() -> None:
    title = "2024 Feline Chronic Kidney Disease Review"
    assert title not in _titles("Quante crocchette al giorno?", "cat", "nutrition_question")
    assert title in _titles("Il gatto ha i reni deboli, cosa mangia?", "cat", "nutrition_question")


def test_a_parrot_note_never_comes_under_a_canary() -> None:
    parrots = EvidenceSource(
        title="Curated husbandry note: cage size and enrichment for companion parrots"
    )
    both = EvidenceSource(title="Curated note: budgerigars and canaries, diet")
    assert names_another_animal_of_the_family(parrots, "canarino")
    assert not names_another_animal_of_the_family(parrots, "cocorita")
    assert not names_another_animal_of_the_family(both, "canarino")


def test_known_slips_are_put_right_in_their_language() -> None:
    assert without_known_slips("Controlla la sua razza di cibo ogni giorno.", "it") == (
        "Controlla la sua razione di cibo ogni giorno."
    )
    assert without_known_slips("Se non sentine più le costole, riduci.", "it") == (
        "Se non ne senti più le costole, riduci."
    )
    assert without_known_slips("La cavia a besoin de foin. Les cavias aussi.", "fr") == (
        "Le cochon d'Inde a besoin de foin. Les cochons d'Inde aussi."
    )
    assert without_known_slips("La cavia ha bisogno di fieno.", "it") == (
        "La cavia ha bisogno di fieno."
    )


def test_the_vet_now_is_said_once() -> None:
    reply = (
        "Porta Cip dal veterinario adesso, senza aspettare: ha le piume gonfie.\n\n"
        "No, non dargli cioccolato. Se ne ha già mangiato un pezzetto, dillo subito al "
        "veterinario quando lo porti da lui. Cip ha già le piume gonfie, quindi come ti ho "
        "scritto prima va portato dal veterinario adesso, senza aspettare.\n\n"
        "1. Chiama subito il veterinario.\n2. Tienilo al caldo."
    )
    kept = _without_a_repeated_vet_now(reply)
    assert "come ti ho scritto prima" not in kept
    assert "dillo subito al veterinario" in kept  # a condition, and something of its own
    assert "1. Chiama subito il veterinario." in kept  # a list item stays
    assert kept.startswith("Porta Cip dal veterinario adesso")


def test_what_to_tell_or_bring_stays_even_when_it_repeats_the_vet_now() -> None:
    reply = (
        "Porta Argo dal veterinario adesso: ha mangiato una barretta. Dì subito al veterinario "
        "che Argo ha mangiato metà di una barretta ai cereali."
    )
    assert _without_a_repeated_vet_now(reply) == reply


def test_the_owners_gender_and_one_form_of_address_are_rules_of_v2() -> None:
    from packages.core.application.services.natural_answer_prompt import build_system_prompt
    from packages.core.domain.conversation.request_kind import RequestKind

    v2 = build_system_prompt(
        RequestKind.DIRECT, may_ask=True, v2=True, has_reference_material=False
    )
    v1 = build_system_prompt(
        RequestKind.DIRECT, may_ask=True, v2=False, has_reference_material=False
    )
    assert _OWNERS_GENDER_UNKNOWN in v2 and _ONE_FORM_OF_ADDRESS in v2
    assert _OWNERS_GENDER_UNKNOWN not in v1


def test_the_chats_own_advice_is_not_something_the_owner_did() -> None:
    from packages.core.domain.knowledge.owner_did import without_what_the_owner_never_did

    owner = ["Draco non mangia da due giorni.", "Che lampada devo usare?"]
    assert without_what_the_owner_never_did(
        "Usa il termometro che hai già messo sotto la lampada.", owner
    ) == ("Usa il termometro sotto la lampada.")
    assert without_what_the_owner_never_did(
        "Check the thermometer you have already placed under the lamp.", ["He is not eating."]
    ) == ("Check the thermometer under the lamp.")
    told = "Usa il termometro che hai già messo sotto la lampada."
    assert without_what_the_owner_never_did(told, ["Ho messo un termometro sotto la lampada."]) == (
        told
    )


def test_english_capitals_of_the_rules_never_reach_a_reply_in_another_language() -> None:
    # est-chat on 1eae58f8: «NOW» in an Italian reply, copied from a rule of the prompt
    from packages.core.domain.conversation.known_slips import without_known_slips

    assert without_known_slips("Porta Draco dal veterinario NOW, senza aspettare.", "it") == (
        "Porta Draco dal veterinario adesso, senza aspettare."
    )
    assert without_known_slips("NOW: chiama il veterinario.", "it") == (
        "Adesso: chiama il veterinario."
    )
    assert without_known_slips("Llévala al veterinario RIGHT NOW.", "es") == (
        "Llévala al veterinario ahora mismo."
    )
    assert without_known_slips("Fahren Sie TODAY zum Tierarzt.", "de") == (
        "Fahren Sie heute zum Tierarzt."
    )
    english = "Take him to the vet NOW."
    assert without_known_slips(english, "en") == english


def test_the_prompts_never_write_now_in_capitals() -> None:
    import re

    from packages.core.application.services import natural_answer_prompt

    source = open(natural_answer_prompt.__file__, encoding="utf-8").read()
    texts = re.findall(r'"([^"\n]*)"', source)
    assert not [t for t in texts if re.search(r"\bNOW\b", t)]
