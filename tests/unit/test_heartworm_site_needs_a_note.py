"""The filaria "in the heart and the lungs" is Dirofilaria immitis, and no note has a source on it
yet (Orchestrator, 9/12/2026; the note on filaria is on D. repens). Until one does, the part that
puts the filaria in the heart or the lungs goes; the filaria carried by mosquitoes stays.
"""

from __future__ import annotations

from packages.core.domain.knowledge.vector_claims import without_an_unsourced_heartworm_site


def test_the_heart_as_the_filarias_site_goes_and_the_rest_stays() -> None:
    marco = (
        "Zanzare possono trasmettere la filaria, un verme che si annida nel cuore e nei vasi del "
        "polmone. Tieni l'erba corta."
    )
    assert without_an_unsourced_heartworm_site(marco) == (
        "Zanzare possono trasmettere la filaria. Tieni l'erba corta."
    )
    assert without_an_unsourced_heartworm_site(
        "Mosquitoes can carry heartworm, a worm which lives in the heart and lungs."
    ) == ("Mosquitoes can carry heartworm.")


def test_a_sentence_that_is_only_the_claim_goes_whole() -> None:
    assert without_an_unsourced_heartworm_site(
        "La filaria vive nel cuore del cane. Usa un antiparassitario."
    ) == ("Usa un antiparassitario.")


def test_what_is_not_the_claim_stays() -> None:
    for kept in (
        "Mosquitoes can carry heartworm.",
        "Il cuore del cane è sano. La filaria la trasmettono le zanzare.",
    ):
        assert without_an_unsourced_heartworm_site(kept) == kept


def test_a_note_on_dirofilaria_immitis_keeps_it() -> None:
    claim = "La filaria vive nel cuore del cane."
    note = "Dirofilaria immitis lives in the heart and pulmonary arteries."
    assert without_an_unsourced_heartworm_site(claim, note) == claim
