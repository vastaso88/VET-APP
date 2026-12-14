"""Collaudo round 2 (Chloe, 6/12/2026): a horse's duties in French ended with an empty "3." (and
"4.") twice in two, once a sentence of the item was cut. After a cut, list items left empty go
and the numbered list counts again without gaps, in every language."""

from __future__ import annotations

from packages.core.domain.knowledge.answer_validation import tidy_lists, without_sentences
from packages.core.domain.knowledge.duty_claims import without_unsourced_duties

HORSE = (
    "Pour un voyage en Italie, je ne peux pas vous indiquer les papiers exigés. Procédez ainsi:\n"
    "\n"
    "1. Demandez à votre vétérinaire quels documents sont nécessaires.\n"
    "2. Vérifiez auprès du service vétérinaire français.\n"
    "3. Le passeport équin est obligatoire par la loi.\n"
    "4. Contactez l'autorité vétérinaire de la région italienne.\n"
    "\n"
    "Si vous me dites quelle partie du voyage vous inquiète, je peux vous aider."
)


def test_a_cut_obligation_leaves_no_empty_item_and_no_gap() -> None:
    kept = without_unsourced_duties(HORSE, [], no_passport=True)  # a horse, as the chat calls it

    assert "obligatoire" not in kept
    assert "\n3.\n" not in f"{kept}\n" and not kept.rstrip().endswith("3.")
    assert "3. Contactez l'autorité vétérinaire" in kept
    assert "4." not in kept
    assert kept.endswith("je peux vous aider.")


def test_any_cut_by_sentence_tidies_the_list() -> None:
    reply = "Ecco cosa fare:\n\n1. Chiama il veterinario.\n2. Chiama il 112.\n3. Tienilo al caldo."
    kept = without_sentences(reply, lambda s: "112" in s)
    assert kept == "Ecco cosa fare:\n\n1. Chiama il veterinario.\n2. Tienilo al caldo."


def test_a_sub_list_counts_on_its_own() -> None:
    text = "1. Prima\n   1. a\n   3. b\n3. Poi\n-\n4. Infine"
    assert tidy_lists(text) == "1. Prima\n   1. a\n   2. b\n2. Poi\n3. Infine"


def test_a_list_after_some_text_starts_again() -> None:
    assert tidy_lists("1. a\n3. b\n\nTesto.\n\n2. c\n4. d") == "1. a\n2. b\n\nTesto.\n\n2. c\n3. d"


def test_with_no_cut_the_reply_is_untouched() -> None:
    reply = "1. Uno.\n3. Tre, come il modello l'ha scritto."
    assert without_sentences(reply, lambda s: False) == reply
