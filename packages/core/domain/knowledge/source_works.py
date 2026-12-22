"""The documents behind the chat's fixed notes, as structured data, for the site page «Fonti e
licenze» (docs/compliance/20 §4.3 and §4.5, owner's choice of 12/12/2026).

One entry per document, keyed by the Cercafonti registry id; a note names its documents in
`EvidenceSource.work_ids`. The values were copied from the notes' source lines and from the
Cercafonti registry (bibliographic data only); nothing is guessed. A field nobody has recorded
stays None and the page shows «[da verificare: …]», which keeps the page from being published
(apps/site/tools/build.py --release). CC BY versions (Normativa, 13/12/2026, §4.5): read in the
document's licence sentence or XML where that was read; otherwise the version the publisher
declares in Crossref for the version of record, to be checked at the first reading of the XML
(Cercafonti delivery `dati_fonti_2026_12_12.jsonl`). Without either, no version is recorded.
"""

from __future__ import annotations

from typing import Literal

from pydantic import BaseModel

WorkKind = Literal["cc_by", "ogl", "official"]
# An official text as published, or a consolidated version with later changes merged in.
TextKind = Literal["original", "consolidated"]

CC_BY_LICENCE_URLS = {
    "2.0": "https://creativecommons.org/licenses/by/2.0/",
    "2.5": "https://creativecommons.org/licenses/by/2.5/",
    "3.0": "https://creativecommons.org/licenses/by/3.0/",
    "4.0": "https://creativecommons.org/licenses/by/4.0/",
}
OGL_LICENCE_URL = "https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/"
# The statement OGL v3.0 asks for when the body names none of its own: English and verbatim.
OGL_STATEMENT = (
    "Contains public sector information licensed under the Open Government Licence v3.0."
)


class WorkPage(BaseModel):
    """One page of a body's site behind a fact-only entry (strada B2, doc 20 §23.13): its own
    title as printed, the date the page shows, and its address, written out in full on the site
    page where the body asks for it (WHO «Copyright notice»)."""

    title: str
    dated: str  # ISO date printed on the page
    url: str


class SourceWork(BaseModel):
    """One document, with what its entry on the page needs (§4.3).

    cc_by: authors (or `body`, who the holder names for attribution), real title, journal (or
    `body`), year, link, licence version, copyright notice if the document has one.
    ogl: title, publishing body, link; `attribution_statement` only if the body names its own.
    official (laws, official acts, guides of public bodies): body, title, the site it was read on
    (`via`), its notice about which text is authoritative (`source_note`), date read, link; plus
    what the site's own terms ask for: a sentence verbatim with a link and the date of the last
    update (`attribution_statement`, its words `attribution_linked` linked to `attribution_url`,
    `updated_on`; `adapted`: the entry says «modificato»: BOE), or its own citation form
    «(Kilde: <kilde>, <address>, <date read>)» (`kilde`: Mattilsynet). Forms: §4.3.

    Date of the last update (BOE, §4.5, 13/12/2026): due for a consolidated text; an original
    text may go without it only when the page read shows none (`text_kind="original"` and
    `update_date_absent`). In every other case a missing `updated_on` keeps the page back.
    """

    kind: WorkKind
    title: str | None = None
    authors: tuple[str, ...] = ()
    # True when the document has more authors than `authors` lists (the page then shows the first
    # and «e altri», with the link to the full list)
    more_authors: bool = False
    body: str | None = None
    journal: str | None = None
    year: int | None = None
    # cc_by: no year to cite, so the page writes «s.d.» (§4.5: the licence does not ask for it);
    # without this flag a missing year keeps the page back
    no_year: bool = False
    url: str | None = None
    licence_version: str | None = None
    copyright_notice: str | None = None
    # cc_by: the document carries no copyright notice (recorded after reading it);
    # without this flag a 2.0/3.0 entry with no notice keeps the page back (doc 20, 13/12/2026)
    copyright_notice_absent: bool = False
    attribution_statement: str | None = None
    attribution_url: str | None = None
    attribution_linked: str | None = None
    adapted: bool = False
    updated_on: str | None = None  # ISO date of the text's last update, where the terms ask
    text_kind: TextKind | None = None
    update_date_absent: bool = False  # the page read shows no update date (original texts)
    kilde: str | None = None
    via: str | None = None
    source_note: str | None = None
    read_on: str | None = None  # ISO date
    # official, fact-only entry (strada B2): one entry per body, one line per page used, «fatti
    # riscritti da Quokka» instead of «riassunto/modificato» (owner, 21/12/2026: WHO)
    pages: tuple[WorkPage, ...] = ()
    # points someone must still settle; each shows as «[da verificare: …]» and holds the page back
    open_points: tuple[str, ...] = ()

    @property
    def licence_url(self) -> str | None:
        if self.kind == "ogl":
            return OGL_LICENCE_URL
        if self.kind == "cc_by" and self.licence_version:
            return CC_BY_LICENCE_URLS.get(self.licence_version)
        return None


_RIS = "RIS, Rechtsinformationssystem des Bundes"
_RIS_NOTE = "fa fede il Bundesgesetzblatt"
_RIS_URL = (
    "https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20003860"
    "&Artikel=&Paragraf=&Anlage={}&Uebergangsrecht="
)
_MATTILSYNET = "Mattilsynet (Norvegia)"
_MATTILSYNET_NOTE = "guida e non un obbligo"
_MATTILSYNET_URL = "https://www.mattilsynet.no/dyr/kjaeledyr/"
# BOE's legal notice (Normativa, 12/12/2026): the sentence verbatim in Spanish, a link to
# www.boe.es, no hint of official status, the date of the last update.
_BOE_STATEMENT = "Basado en datos de la Agencia Estatal Boletín Oficial del Estado"
_BOE_URL = "https://www.boe.es"
_BOE_AGENCY = "Agencia Estatal Boletín Oficial del Estado"
_GOV_SCOT = "Scottish Government"
_SCOT_RABBITS_YEAR = 2018  # «Published 6 April 2018» on the publication page (read 13/12/2026)
_UK = "GOV.UK (Inghilterra)"  # the notes' source line: «Fonte: gov.uk (Inghilterra)»


def _ris(anlage: int, title: str) -> SourceWork:
    return SourceWork(
        kind="official",
        body="Austria",
        title=f"2. Tierhaltungsverordnung, Anlage {anlage}: {title}",
        via=_RIS,
        source_note=_RIS_NOTE,
        read_on="2026-12-08",
        url=_RIS_URL.format(anlage),
    )


def _mattilsynet(title: str, path: str, read_on: str = "2026-12-09") -> SourceWork:
    # read_on = the day in the Cercafonti request log (checked 13/12/2026): most pages on 9 Dec,
    # some main guides on 8 Dec or 2 Dec.
    return SourceWork(
        kind="official",
        body=_MATTILSYNET,
        title=title,
        via="mattilsynet.no",
        source_note=_MATTILSYNET_NOTE,
        kilde="Mattilsynet",
        read_on=read_on,
        url=_MATTILSYNET_URL + path,
    )


def _cc_by(
    title: str,
    authors: tuple[str, ...],
    journal: str,
    year: int,
    doi: str,
    *,
    more_authors: bool = False,
    version: str | None = None,
    copyright_notice: str | None = None,
    copyright_notice_absent: bool = False,
) -> SourceWork:
    return SourceWork(
        kind="cc_by",
        title=title,
        authors=authors,
        more_authors=more_authors,
        journal=journal,
        year=year,
        url=f"https://doi.org/{doi}",
        licence_version=version,
        copyright_notice=copyright_notice,
        copyright_notice_absent=copyright_notice_absent,
    )


_ANIMALS = "Animals"
_ANIMAL_WELFARE = "Animal Welfare"

WORKS: dict[str, SourceWork] = {
    # --- CC BY (Europe PMC open-access articles). Version and copyright notice from the Europe
    # PMC XML for sand flies (12/12/2026), Salmonella 2021, Dirofilaria 2018 and the two Betta
    # articles 2024 (13/12/2026); for the others the version is the one declared in Crossref for
    # the version of record (content-version «vor», to check at the first XML reading). The
    # copyright notices of those 10 were read in the Europe PMC XML (<copyright-statement>,
    # Cercafonti 13/12, confirmed 21/12); coprophagy 2018 has none. Every entry now has its
    # version. Out on 13/12/2026: Curin 2017
    # (XML «CC BY» without version, no licence in Crossref) and Boseret 2013 (CC BY 2.0, replaced
    # by the UKHSA psittacosis page, OGL).
    "epmc-sand-flies-basic-information-on-the-vectors-of-leishmaniasis": _cc_by(
        "Sand flies: Basic information on the vectors of leishmaniasis and their interactions "
        "with Leishmania parasites",
        ("Cecílio P", "Cordeiro-da-Silva A", "Oliveira F"),
        "Communications Biology",
        2022,
        "10.1038/s42003-022-03240-z",
        version="4.0",
        copyright_notice=(
            "© This is a U.S. government work and not under copyright protection in the "
            "U.S.; foreign copyright protection may apply 2022"
        ),
    ),
    "epmc-amino-acid-nutrition-and-metabolism-in-domestic-cats-and-dog": _cc_by(
        "Amino acid nutrition and metabolism in domestic cats and dogs",
        ("Li P", "Wu G"),
        "Journal of Animal Science and Biotechnology",
        2023,
        "10.1186/s40104-022-00827-8",
        version="4.0",
        copyright_notice="© The Author(s) 2023",
    ),
    "epmc-vaccination-and-antibody-testing-in-cats": _cc_by(
        "Vaccination and Antibody Testing in Cats",
        (
            "Egberink H",
            "Frymus T",
            "Hartmann K",
            "Möstl K",
            "Addie DD",
            "Belák S",
            "Boucraut-Baralon C",
            "Hofmann-Lehmann R",
            "Lloret A",
            "Marsilio F",
            "Pennisi MG",
            "Tasker S",
            "Thiry E",
            "Truyen U",
            "Hosie MJ",
        ),
        "Viruses",
        2022,
        "10.3390/v14081602",
        version="4.0",
        copyright_notice="© 2022 by the authors.",
    ),
    "epmc-potential-drivers-for-the-re-emergence-of-canine-leptospiros": _cc_by(
        "Potential Drivers for the Re-Emergence of Canine Leptospirosis in the United States and "
        "Canada",
        ("Smith AM", "Stull JW", "Moore GE"),
        "Tropical Medicine and Infectious Disease",
        2022,
        "10.3390/tropicalmed7110377",
        version="4.0",
        copyright_notice="© 2022 by the authors.",
    ),
    "epmc-zoonotic-potential-and-prevalence-of-salmonella-serovars-iso": _cc_by(
        "Zoonotic potential and prevalence of Salmonella serovars isolated from pets",
        ("Dróżdż M", "Małaszczuk M", "Paluch E", "Pawlak A"),
        "Infection Ecology & Epidemiology",
        2021,
        "10.1080/20008686.2021.1975530",
        version="4.0",  # Europe PMC XML PMC8439213, read 13/12/2026
        copyright_notice=(
            "© 2021 The Author(s). Published by Informa UK Limited, trading as Taylor & Francis "
            "Group."
        ),
    ),
    "epmc-equine-social-behaviour-love-war-and-tolerance": _cc_by(
        "Equine Social Behaviour: Love, War and Tolerance",
        ("Torres Borda L", "Auer U", "Jenner F"),
        _ANIMALS,
        2023,
        "10.3390/ani13091473",
        version="4.0",
        copyright_notice="© 2023 by the authors.",
    ),
    "epmc-early-weaning-increases-aggression-and-stereotypic-behaviour": _cc_by(
        "Early weaning increases aggression and stereotypic behaviour in cats",
        ("Ahola MK", "Vapalahti K", "Lohi H"),
        "Scientific Reports",
        2017,
        "10.1038/s41598-017-11173-5",
        version="4.0",
        copyright_notice="© The Author(s) 2017",
    ),
    "epmc-using-owner-return-as-a-reinforcer-to-operantly-treat-separa": _cc_by(
        "Using Owner Return as a Reinforcer to Operantly Treat Separation-Related Problem "
        "Behavior in Dogs",
        ("Feuerbacher EN", "Muir KL"),
        _ANIMALS,
        2020,
        "10.3390/ani10071110",
        version="4.0",
        copyright_notice="© 2020 by the authors.",
    ),
    # The registry's author list is cut after the eighteenth name: the page shows the first one
    # and «e altri», with the link to the full list. Version and notice from the Europe PMC XML
    # PMC6299983 (13/12/2026); its CC0 waiver covers the data only and is not on the page.
    "epmc-recent-advances-on-dirofilaria-repens-in-dogs-and-humans-in": _cc_by(
        "Recent advances on Dirofilaria repens in dogs and humans in Europe",
        ("Capelli G",),
        "Parasites & Vectors",
        2018,
        "10.1186/s13071-018-3205-x",
        more_authors=True,
        version="4.0",
        copyright_notice="© The Author(s). 2018",
    ),
    "epmc-life-beyond-a-jar-effects-of-tank-size-and-furnishings-on-th": _cc_by(
        "Life beyond a jar: Effects of tank size and furnishings on the behaviour and welfare of "
        "Siamese fighting fish (Betta splendens)",
        ("Clark-Shen N", "Tariel-Adam J", "Gajanur A", "Brown C"),
        _ANIMAL_WELFARE,
        2024,
        "10.1017/awf.2024.67",
        version="4.0",  # Europe PMC XML PMC11704571, read 13/12/2026
        copyright_notice="© The Author(s) 2024",
    ),
    "epmc-life-in-a-fishbowl-space-and-environmental-enrichment-affect": _cc_by(
        "Life in a fishbowl: Space and environmental enrichment affect behaviour of Betta "
        "splendens",
        ("Oldfield RG", "Murphy EK"),
        _ANIMAL_WELFARE,
        2024,
        "10.1017/awf.2024.1",
        version="4.0",  # Europe PMC XML PMC10936361, read 13/12/2026
        copyright_notice="© The Author(s) 2024",
    ),
    "epmc-the-paradox-of-canine-conspecific-coprophagy": _cc_by(
        "The paradox of canine conspecific coprophagy",
        ("Hart BL", "Hart LA", "Thigpen AP", "Tran A", "Bain MJ"),
        "Veterinary Medicine and Science",
        2018,
        "10.1002/vms3.92",
        version="4.0",
        copyright_notice_absent=True,
    ),
    "epmc-using-principles-from-applied-behaviour-analysis-to-address": _cc_by(
        "Using Principles from Applied Behaviour Analysis to Address an Undesired Behaviour: "
        "Functional Analysis and Treatment of Jumping Up in Companion Dogs",
        ("Pfaller-Sadovsky N", "Arnott G", "Hurtado-Parrado C"),
        _ANIMALS,
        2019,
        "10.3390/ani9121091",
        version="4.0",
        copyright_notice="© 2019 by the authors.",
    ),
    "epmc-coast-development-group-s-international-consensus-guidelines": _cc_by(
        "COAST Development Group's international consensus guidelines for the treatment of "
        "canine osteoarthritis",
        (
            "Cachon T",
            "Frykman O",
            "Innes JF",
            "Lascelles BDX",
            "Okumura M",
            "Sousa P",
            "Staffieri F",
            "Steagall PV",
            "Van Ryssen B",
        ),
        "Frontiers in Veterinary Science",
        2023,
        "10.3389/fvets.2023.1137888",
        # the XML says «CC BY» without a version: 4.0 is the Crossref licence for the vor
        version="4.0",
        copyright_notice=(
            "Copyright © 2023 Cachon, Frykman, Innes, Lascelles, Okumura, Sousa, "
            "Staffieri, Steagall and Van Ryssen."
        ),
    ),
    "epmc-physiotherapeutic-strategies-and-their-current-evidence-for": _cc_by(
        "Physiotherapeutic Strategies and Their Current Evidence for Canine Osteoarthritis",
        ("Mille MA", "McClement J", "Lauer S"),
        "Veterinary Sciences",
        2022,
        "10.3390/vetsci10010002",
        version="4.0",
        copyright_notice="© 2022 by the authors.",
    ),
    # A government page: «CC BY 4.0» on the site's copyright page (read 13/12/2026). No year of
    # the document is recorded (the © year there is the site's): «s.d.» (Normativa, 13/12).
    "daff-protect-aquatic-animal-health": SourceWork(
        kind="cc_by",
        title="How you can protect Australia's aquatic animal health",
        # attribution in the manner the site's copyright page asks (CC BY 4.0 §3(a)(1)(A)(i);
        # Normativa, 21/12/2026), not «Commonwealth of Australia (…)»
        body="Department of Agriculture, Fisheries and Forestry",
        url=(
            "https://www.agriculture.gov.au/agriculture-land/animal/aquatic/"
            "how-you-can-protect-aquatic-animal-health"
        ),
        licence_version="4.0",
        # the site's own notice, on its copyright page (Cercafonti, read 13/12/2026, given
        # 21/12): its year is the site's, not the document's, which stays «s.d.»
        copyright_notice="© Department of Agriculture, Fisheries and Forestry 2026",
        no_year=True,
    ),
    # --- Open Government Licence v3.0. No body-specific statement recorded: the standard one.
    "scot-conigli-dieta": SourceWork(
        kind="ogl",
        title="Pet rabbit welfare guidance - Section 4: the need for a suitable diet",
        body=_GOV_SCOT,
        year=_SCOT_RABBITS_YEAR,
        url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/5/",
    ),
    # Sections 5 and 6: titles as on the pages (Cercafonti, 13/12/2026).
    "scot-conigli-comportamento": SourceWork(
        kind="ogl",
        title=(
            "Pet rabbit welfare guidance - Section 5: The need to be able to exhibit normal "
            "behaviour patterns"
        ),
        body=_GOV_SCOT,
        year=_SCOT_RABBITS_YEAR,
        url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/6/",
    ),
    "scot-conigli-convivenza": SourceWork(
        kind="ogl",
        title=(
            "Pet rabbit welfare guidance - Section 6: The need to be housed with, or apart from, "
            "other animals"
        ),
        body=_GOV_SCOT,
        year=_SCOT_RABBITS_YEAR,
        url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/7/",
    ),
    "scot-conigli-salute": SourceWork(
        kind="ogl",
        title=(
            "Pet rabbit welfare guidance - Section 7: protected from suffering, injury and disease"
        ),
        body=_GOV_SCOT,
        year=_SCOT_RABBITS_YEAR,
        url="https://www.gov.scot/publications/pet-rabbit-welfare-guidance/pages/8/",
    ),
    "rel-nidirect-igiene-animali-casa": SourceWork(
        kind="ogl",
        title="Pet hygiene",
        body="nidirect (Irlanda del Nord)",
        url="https://www.nidirect.gov.uk/articles/pet-hygiene",
    ),
    "ne-blog-cane-vacanza": SourceWork(
        kind="ogl",
        title="Happy holidays for you and your dog",
        body="Natural England",
        url="https://naturalengland.blog.gov.uk/2025/08/01/happy-holidays-for-you-and-your-dog/",
    ),
    "daera-ni-gov-uk-daera-safe-interactions-with-dogs-bambini-e-cani": SourceWork(
        kind="ogl",
        title="Safe interactions with dogs",
        body="DAERA (Irlanda del Nord)",
        url="https://www.daera-ni.gov.uk/articles/safe-interactions-dogs",
    ),
    "gbeng-bambini-cani-vietati-casa": SourceWork(
        kind="ogl",
        title="Keeping children safe around banned breed dogs in the home",
        body="Defra (GOV.UK)",
        url=(
            "https://www.gov.uk/government/publications/keeping-children-safe-around-banned-breed"
            "-dogs-in-the-home/keeping-children-safe-around-banned-breed-dogs-in-the-home"
        ),
    ),
    "gov-uk-code-of-practice-for-the-welfare-of-dogs-england": SourceWork(
        kind="ogl",
        title="Code of practice for the welfare of dogs (England)",
        body=_UK,
        url=(
            "https://assets.publishing.service.gov.uk/government/uploads/system/uploads/"
            "attachment_data/file/697953/pb13333-cop-dogs-091204.pdf"
        ),
    ),
    "gov-uk-code-of-practice-for-the-welfare-of-cats-england": SourceWork(
        kind="ogl",
        title="Code of practice for the welfare of cats (England)",
        body=_UK,
        url=(
            "https://assets.publishing.service.gov.uk/media/5ac77fa4ed915d76a313cd4e/"
            "pb13332-cop-cats-091204.pdf"
        ),
    ),
    "gov-uk-permethrin-don-t-put-your-cat-at-risk-vmd": SourceWork(
        kind="ogl",
        title="Permethrin: don't put your cat at risk",
        body="Veterinary Medicines Directorate (GOV.UK)",
        url=(
            "https://assets.publishing.service.gov.uk/media/5a806a3640f0b62305b8b03d/"
            "Permethrin_spot-ons.pdf"
        ),
    ),
    # Read 13/12/2026 (WebFetch): «Published 1 April 2013», «Last updated 28 November 2024», «All
    # content is available under the Open Government Licence v3.0». The OGL entry shows no date.
    "gov-uk-ukhsa-psittacosis": SourceWork(
        kind="ogl",
        title="Psittacosis",
        body="UK Health Security Agency (GOV.UK)",
        url="https://www.gov.uk/guidance/psittacosis",
        read_on="2026-12-13",
        updated_on="2024-11-28",
    ),
    "scot-cani-codice-comportamento": SourceWork(
        kind="ogl",
        title="Welfare of dogs: code of practice - Section 3: normal behaviour patterns",
        body=_GOV_SCOT,
        year=2010,  # «Published 4 March 2010» on the publication page (read 13/12/2026)
        url="https://www.gov.scot/publications/code-practice-welfare-dogs/pages/6/",
    ),
    "gov-wales-code-of-practice-for-the-welfare-of-dogs-wales": SourceWork(
        kind="ogl",
        title="Code of practice for the welfare of dogs (Wales)",
        body="Welsh Government",
        url=(
            "https://www.gov.wales/sites/default/files/publications/2021-02/"
            "code-of-practice-for-the-welfare-of-dogs.pdf"
        ),
    ),
    "gov-wales-cat-welfare-code-of-practice-wales": SourceWork(
        kind="ogl",
        title="Cat welfare: code of practice (Wales)",
        body="Welsh Government",
        url=(
            "https://www.gov.wales/sites/default/files/publications/2021-02/"
            "cat-welfare-code-of-practice.pdf"
        ),
    ),
    # --- Laws, official acts and guides of public bodies
    "at-ris-thv2-anlage2-uccelli": _ris(2, "Mindestanforderungen an die Haltung von Vögeln"),
    "at-ris-thv2-anlage3-rettili": _ris(3, "Mindestanforderungen an die Haltung von Reptilien"),
    "at-ris-thv2-anlage4-anfibi": _ris(4, "Mindestanforderungen an die Haltung von Amphibien"),
    "at-ris-thv2-anlage5-pesci": _ris(5, "Mindestanforderungen an die Haltung von Fischen"),
    "it-cp-659": SourceWork(
        kind="official",
        body="Italia",
        title="Codice penale, art. 659: Disturbo delle occupazioni o del riposo delle persone",
        via="Normattiva",
        source_note="testo non ufficiale e gratuito; fa fede la Gazzetta Ufficiale a stampa",
        read_on="2026-11-22",
        url=(
            "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:regio.decreto:1930-10-19;"
            "1398:1~art659!vig="
        ),
    ),
    # Re-read in full from the Publications Office (Cellar, CELEX 32026R1818, Italian text,
    # 13/12/2026), no longer from the BOE copy (owner's choice, 13/12/2026). ELI written in the act:
    # http://data.europa.eu/eli/reg/2026/1818/oj. Reuse: Decision 2011/833/EU.
    "eu-reg-2026-1818-benessere-cani-gatti": SourceWork(
        kind="official",
        body="Unione europea",
        title=(
            "Regolamento (UE) 2026/1818 del Parlamento europeo e del Consiglio, del 17 giugno "
            "2026, relativo al benessere di cani e gatti e alla loro tracciabilità"
        ),
        # No attribution sentence: EUR-Lex's notice asks none for acts; no «modificato» (an act
        # read in Italian is only summarised); no update line (Normativa, 13/12/2026).
        via="Ufficio delle pubblicazioni dell'Unione europea",
        source_note=(
            "GU L 2026/1818 del 10.8.2026, testo italiano; copia non ufficiale: fa fede solo la "
            "Gazzetta ufficiale dell'Unione europea"
        ),
        read_on="2026-12-13",
        url="https://data.europa.eu/eli/reg/2026/1818/oj",
    ),
    "es-ley-7-2023": SourceWork(
        kind="official",
        body="Spagna",
        title="Ley 7/2023 de protección de los derechos y el bienestar de los animales",
        via="BOE, Boletín Oficial del Estado",
        source_note="texto original publicado en el BOE",
        read_on="2026-12-13",
        attribution_statement=_BOE_STATEMENT,
        attribution_url=_BOE_URL,
        attribution_linked=_BOE_AGENCY,
        adapted=True,
        # The original text, not the consolidated one: art. 3 z) is identical in both and has no
        # amendment note (Normativa, 13/12/2026, doc 20 §4.5); the page read shows no update date.
        text_kind="original",
        update_date_absent=True,
        url="https://www.boe.es/buscar/doc.php?id=BOE-A-2023-7936",
    ),
    "de-tierschg-4": SourceWork(
        kind="official",
        body="Germania",
        title="Tierschutzgesetz § 4: Tötung von Tieren",
        via="gesetze-im-internet.de",
        source_note="nicht amtliche Fassung; maßgeblich ist das Bundesgesetzblatt",
        read_on="2026-11-22",
        url="https://www.gesetze-im-internet.de/tierschg/__4.html",
    ),
    "mattilsynet-akvarium-guida": _mattilsynet(
        "Veiledning om hold av akvarium", "veiledning-om-hold-av-akvarium"
    ),
    "mattilsynet-cane-guida": _mattilsynet(
        "Veiledning om hold av hund", "hund/veiledning-om-hold-av-hund", read_on="2026-12-08"
    ),
    "mattilsynet-cane-cibo": _mattilsynet(
        "Hva skal hunden spise og ikke spise?",
        "hund/veiledning-om-hold-av-hund/hva-skal-hunden-spise",
    ),
    "mattilsynet-gatto-guida": _mattilsynet(
        "Veiledning om hold av katt", "katt/veiledning-om-hold-av-katt", read_on="2026-12-08"
    ),
    "mattilsynet-gatto-cibo": _mattilsynet(
        "Hva skal en katt spise?", "katt/veiledning-om-hold-av-katt/hva-skal-en-katt-spise"
    ),
    "mattilsynet-gatto-ferie": _mattilsynet(
        "Katten i ferien", "katt/veiledning-om-hold-av-katt/katten-i-ferien"
    ),
    "mattilsynet-undulat-cibo": _mattilsynet(
        "Fôring av undulater", "burfugl/veiledning-om-hold-av-undulat/foring-av-undulater"
    ),
    "mattilsynet-undulat-ferie": _mattilsynet(
        "Undulatene i ferien", "burfugl/veiledning-om-hold-av-undulat/undulatene-i-ferien"
    ),
    "mattilsynet-undulat-salute": _mattilsynet(
        "Helse og sykdom hos undulaten",
        "burfugl/veiledning-om-hold-av-undulat/helse-og-sykdom-hos-undulaten",
    ),
    "mattilsynet-pappagallo-guida": _mattilsynet(
        "Veiledning om hold av papegøye",
        "burfugl/veiledning-om-hold-av-papegoye",
        read_on="2026-12-08",
    ),
    "mattilsynet-papegoye-salute": _mattilsynet(
        "Helse og sykdom hos papegøyer",
        "burfugl/veiledning-om-hold-av-papegoye/helse-og-sykdom-hos-papegoyer",
    ),
    "mattilsynet-finkefugler-salute": _mattilsynet(
        "Helse og sykdom hos finkefugler",
        "burfugl/veiledning-om-hold-av-finkefugler/helse-og-sykdom-hos-finkefugler",
    ),
    "mattilsynet-marsvin-guida": _mattilsynet(
        "Veiledning om hold av marsvin",
        "gnagere/veiledning-om-hold-av-marsvin",
        read_on="2026-12-08",
    ),
    "mattilsynet-marsvin-salute": _mattilsynet(
        "Helse og sykdom hos marsvin",
        "gnagere/veiledning-om-hold-av-marsvin/helse-og-sykdom-hos-marsvin",
    ),
    "mattilsynet-topo-salute": _mattilsynet(
        "Helse og sykdom", "gnagere/veiledning-om-hold-av-mus/helse-og-sykdom"
    ),
    "mattilsynet-rotte-miljo": _mattilsynet(
        "Veiledning om hold av rotte: krav til miljø og nødvendig utstyr",
        "gnagere/veiledning-om-hold-av-rotte?kapittel=5-krav-til-milj-og-ndvendig-utstyr",
        read_on="2026-12-02",
    ),
    "mattilsynet-kanin": _mattilsynet(
        "Veiledning om hold av kanin", "kanin/veiledning-om-hold-av-kanin", read_on="2026-12-02"
    ),
    "mattilsynet-kanin-velferd": _mattilsynet(
        "Slik vurderer du om kaninen har god velferd",
        "kanin/veiledning-om-hold-av-kanin/slik-vurderer-du-om-kaninen-har-god-velferd",
    ),
    "mattilsynet-skilpadde": _mattilsynet(
        "Veiledning om hold av skilpadde",
        "reptiler-og-eksotiske-dyr/veiledning-om-hold-av-skilpadde",
        read_on="2026-12-02",
    ),
    "mattilsynet-skilpadde-salute": _mattilsynet(
        "Helse og sykdom hos skilpadder",
        "reptiler-og-eksotiske-dyr/veiledning-om-hold-av-skilpadde/helse-og-sykdom-hos-skilpadder",
    ),
    "mattilsynet-furetto-attivazione": _mattilsynet(
        "Veiledning om hold av ilder - Aktivisering av ilder",
        "ilder/veiledning-om-hold-av-ilder?kapittel=7-aktivisering-av-ilder",
        read_on="2026-12-08",
    ),
    # Owner, 21/12/2026: the WHO facts behind the texts for a person bitten or scratched get an
    # entry here (way (a) of Normativa's delivery of 18/12; the WHO «Copyright notice» asks that
    # each use credit WHO with the page's address). Facts only, rewritten (strada B2, host
    # www.who.int admitted 18/12/2026, terms to recheck by 18/03/2027); WHO's name never in the
    # fixed texts or the prompt. Pages read on 18/12/2026 (Normativa, from the Cercafonti log).
    "oms-morsi-rabbia": SourceWork(
        kind="official",
        body="Organizzazione mondiale della sanità (OMS)",
        pages=(
            WorkPage(
                title="Animal bites",
                dated="2024-01-12",
                url="https://www.who.int/news-room/fact-sheets/detail/animal-bites",
            ),
            WorkPage(
                title="Rabies",
                dated="2026-09-17",
                url="https://www.who.int/news-room/fact-sheets/detail/rabies",
            ),
        ),
        # Two pages only: a fact taken from any other WHO page is not loaded (Normativa, 21/12).
        # Form and section confirmed by Normativa (21/12/2026); WHO «Linking» read by the
        # Cercafonti (21/12): whole pages may be linked, no emblem, informative purpose only.
        read_on="2026-12-18",
    ),
}
