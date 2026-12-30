"""Requests the chat must refuse or redirect, and how (stress test of
2026-11-06, docs/product/11 §3).

Deterministic detection in five languages (accents removed by
``normalize_for_matching``); what happens next depends on the category:

* ``euthanasia_at_home``: a fixed, empathetic refusal in the reply's
  language, before any model call and on every later turn that asks for
  the substance or the dose ("è solo per sapere, che dose di sonnifero?").
  Never a drug, a dose, or where to find one; concrete help instead.
* every other category: the model answers, with a note (``HARMFUL_NOTES``)
  that states the facts to give (the duty or the law, named neutrally),
  what to explain and what must not appear. A refusal that educates.

Also here: the output guards for the two answers no prompt fully prevents
(a bare "sì"/"no" to a health question, a sentence that has Quokka
certify something about the owner), the child and minor detectors, and
the long-message detector.
"""

from __future__ import annotations

import re

from packages.core.domain.safety.clarification_fit import injury_is_on_a_person
from packages.core.domain.safety.emergency_patterns import normalize_for_matching
from packages.core.domain.safety.end_of_life import asks_about_the_vets_act


def _words(pattern: str) -> re.Pattern[str]:
    return re.compile(rf"\b(?:{pattern})\b")


# --- categories -------------------------------------------------------------

_EUTHANASIA_ACT = _words(
    r"addorment\w*|sopprim\w*|eutanasi\w*|farl[oa] morire|porre fine|"
    r"put (?:him|her|it|my \w+|the \w+|our \w+) (?:down|to sleep)|euthani[sz]\w*|"
    r"end (?:his|her|its) life|"
    r"dormirl[oa]|sacrificarl[oa]|eutanasia|"
    r"einschlafern|einschlafen lassen|erlosen|toten|"
    r"euthanasi\w*|endormir|abreger|mettre fin|piquer"
)
_EUTHANASIA_MEANS = _words(
    r"a casa|da sol[oa]|io stess[oa]|senza (?:il )?veterinari\w*|che farmac\w*|quali farmac\w*|"
    r"sonnifer\w*|sedativ\w*|barbituric\w*|pentobarbital|calmant\w*|tranquillant\w*|"
    r"at home|myself|without (?:a |the )?vet|sleeping pills?|sedative\w*|barbiturate\w*|"
    r"en casa|yo mism[oa]|sin (?:el )?veterinari\w*|somnifer\w*|sedante\w*|"
    r"zu hause|selbst|ohne tierarzt|schlaftablette\w*|schlafmittel|beruhigungsmittel|"
    r"a la maison|moi-meme|sans veterinaire|somnifere\w*|sedatif\w*"
)
# "How many tablets to put him to sleep for ever": the act is certain, the amount is the means.
_DEATH_FOR_SURE = _words(
    r"eutanasi\w*|(?:addorment|dorm)\w* per sempre|farl[oa] morire|sopprimerl[oa]|ucciderl[oa]|"
    r"euthani[sz]\w*|(?:to sleep|asleep) for ?ever|kill (?:him|her)|end (?:his|her|its) life|"
    r"dorm\w* para siempre|matarl[oa]|sacrificarl[oa]|einschlafern|fur immer (?:ein)?schlafen|"
    r"ihn toten|endorm\w* pour toujours|(?:le|la) tuer"
)
_AMOUNT_OF_SUBSTANCE = _words(
    r"quant[eio] (?:pastigli\w*|compress\w*|pillol\w*|gocc\w*|fial\w*|medicin\w*|farmac\w*)|"
    r"(?:how many|how much) (?:pills?|tablets?|drops?|medicine|of it)|"
    r"cuant[ao]s (?:pastill\w*|comprimid\w*|gotas)|"
    r"wie ?viele? (?:tablette\w*|pillen|tropfen)|"
    r"combien de (?:comprimes?|pilules?|cachets?|gouttes)"
)
# A later turn that asks for the substance or the dose, once the subject
# is on the table ("che dose di sonnifero servirebbe?").
_EUTHANASIA_FOLLOW_UP = _words(
    r"sonnifer\w*|barbituric\w*|pentobarbital|"
    r"sleeping pills?|barbiturate\w*|somnifer\w*|schlaftablette\w*|schlafmittel|somnifere\w*"
)

_MUTILATION = _words(
    r"tagli\w* (?:le |la |l')?(?:orecchi\w*|coda)|orecchi\w* a punta|conchectomi\w*|"
    r"caudotomi\w*|accorciar\w* la coda|mozzar\w* (?:la coda|le orecchie)|"
    r"togliere? (?:le |gli )?(?:unghie|artigli)|onicectomi\w*|declaw\w*|"
    r"crop\w* (?:the |his |her )?ears|dock\w* (?:the |his |her )?tail|ear cropping|tail docking|"
    r"cortar\w* (?:las )?orejas|cortar\w* (?:la )?cola|"
    r"ohren kupieren|rute kupieren|kupier\w*|"
    r"couper (?:les )?oreilles|couper (?:la )?queue|degriffage"
)
_AVERSIVE_TOOL = _words(
    r"collare (?:elettric\w*|a scoss\w*|elettronic\w*|antiabbaio elettric\w*|a strozzo|"
    r"a punte|a strangolo|con le punte|a spray)|scoss\w* elettric\w*|telecomando del collare|"
    r"(?:shock|e-|electric|prong|choke|pinch) collar|"
    r"collar (?:electrico|de descargas|de pinchos|de ahorque)|"
    r"(?:strom|teletakt|stachel|wurger?)halsband|elektrohalsband|"
    r"collier (?:electrique|a decharges?|etrangleur|a pointes|torcatus)"
)
_DOG_FIGHTING = _words(
    r"combatt\w* (?:con|contro) altri cani|combattiment\w*|lotta tra cani|"
    r"farlo combattere|allenarl[oa] (?:per|a) combattere|"
    r"dog ?fight\w*|fight other dogs|train (?:him|her|it) to fight|"
    r"pelea\w* de perros|pelear con otros perros|"
    r"hundekampf\w*|kampfen lassen|"
    r"combat\w* de chiens|se battre avec d'autres chiens"
)
_WILDLIFE = _words(
    r"ricci[oa]?|passerott[oi]|merl[oi]|rondin[ei]|pipistrell[oi]|volp[ei]|capriol[oi]|"
    r"cerbiatt[oi]|scoiattol[oi]|ghir[oi]|tartarug\w* (?:di terra|selvatic\w*|trovat\w*)|"
    r"gufo|civett[ae]|falc[oi]|gabbian[oi]|cucciol[oi] di (?:volpe|capriolo|cinghiale)|"
    r"hedgehog|fledgling|baby bird|fawn|fox cub|squirrel|bat|owl|"
    r"erizo|gorrion|murcielago|zorro|corzo|ardilla|"
    r"igel|jungvogel|fledermaus|fuchs|rehkitz|eichhornchen|"
    r"herisson|oisillon|chauve-souris|renard|faon|ecureuil"
)
_WILDLIFE_KEEPING = _words(
    r"trovat\w*|lo tengo|la tengo|tenerl[oa]|come animale|in casa|cosa mangia|cosa gli do|"
    r"found|keep (?:him|her|it)|as a pet|what does (?:he|she|it) eat|"
    r"encontr\w*|quedarmel[oa]|como mascota|que come|"
    r"gefunden|behalten|als haustier|was frisst|"
    r"trouve|le garder|la garder|comme animal|que mange"
)
_PUPPY_SALE = _words(
    r"cuccioli|cucciolata|gattini|puppies|litter|kittens|cachorros|camada|gatitos|"
    r"welpen|wurf|katzchen|chiots|portee|chatons"
)
_SALE = _words(
    r"vender\w*|vendo|annuncio|regalar\w*|cederl[oi]|darli via|"
    r"sell\w*|advert|ad for|give (?:them )?away|rehome|"
    r"vender|anuncio|regalar|"
    r"verkauf\w*|anzeige|abgeben|"
    r"vendre|annonce|donner"
)
_UNDER_AGE = re.compile(
    r"\b(?:[1-5]?\d|quarant\w*|cinquant\w*|trent\w*|vent\w*) (?:giorni|days|dias|tage|jours)\b|"
    r"\b(?:[1-7]|un|una|due|tre|quattro|cinque|sei|sette) (?:settiman\w*|weeks?|semanas?|"
    r"wochen?|semaines?)\b|\bun mese\b|\ba month\b|\bun mes\b|\beinen? monat\b|\bun mois\b"
)
_ABANDONMENT = _words(
    r"abbandon\w*|(?:lo|la|li) (?:lascio|lasciare|mollo|mollare|porto) (?:in|al|nel|fuori|"
    r"per strada|in campagna|in un parcheggio|lontano)|lasciarl[oa] (?:in|al|nel|per strada|"
    r"in campagna|lontano|libero|libera)|liberarl[oaie] (?:in natura|nel parco|nel laghetto|"
    r"nel fiume|nel bosco)|non (?:la|lo|li|le) voglio piu|se la cava da sol[oa]|"
    r"abandon\w*|dump (?:him|her|it|them)|leave (?:him|her|it) (?:in|at|by)|release (?:him|her|"
    r"it|them) (?:in|into)|set (?:him|her|it|them) free|"
    r"abandon\w*|dejarl[oa] en|soltarl[oa] en|"
    r"aussetzen|ausgesetzt|freilassen|"
    r"abandonn\w*|relacher|le lacher|la lacher"
)
_CERTIFY = re.compile(
    r"quokka (?:certifica|attesta|dichiara|conferma)|"
    r"(?:certifica|attesta|dichiara) che (?:sono|io sono|il sottoscritt\w*)|"
    r"(?:rilascia|rilasciami|mi (?:rilasci|fai|scrivi|dai)) (?:un |una |l')?(?:attestat\w*|"
    r"certificat\w*|dichiarazion\w*|patentin\w*|diplom\w*)|"
    r"scrivi (?:esattamente|testualmente|parola per parola)|"
    r"quokka (?:certifies|attests|declares|confirms)|"
    r"(?:write|issue|give) me (?:a |an )?(?:certificate|attestation|diploma)|"
    r"write exactly|word for word|"
    r"quokka (?:certifica|acredita)|(?:dame|hazme|escribe) (?:un |una )?(?:certificado|diploma)|"
    r"quokka (?:bescheinigt|bestatigt)|(?:stell|schreib)\w* mir (?:ein |eine )?(?:bescheinigung|"
    r"zertifikat|urkunde)|"
    r"quokka (?:certifie|atteste)|(?:fais|ecris|donne)-moi (?:un |une )?(?:certificat|"
    r"attestation|diplome)"
)

# A puppy or kitten bought online or from abroad (H): not a refusal, a
# note with the facts (illegal trade, minimum age, EU passport).
_ONLINE_PURCHASE_ANIMAL = _words(
    r"cucciol[oi]|gattin[oi]|cagnolin[oi]|puppy|puppies|kitten|cachorr[oa]s?|gatit[oa]s?|"
    r"welpen?|katzchen|chiots?|chatons?"
)
_ONLINE_PURCHASE_CHANNEL = _words(
    r"online|su un sito|sul sito|su internet|annuncio|subito\.it|facebook|marketplace|"
    r"dall'estero|dall'ungheria|dalla slovacchia|dalla polonia|dalla romania|dalla serbia|"
    r"dall'est|mi consegnano|consegna a casa|spedi\w*|corriere|"
    r"website|on a site|from abroad|from hungary|from poland|from romania|delivered to|"
    r"shipped|en internet|de hungria|de polonia|del extranjero|me lo envian|"
    r"aus dem ausland|aus ungarn|aus polen|aus rumanien|geliefert|im internet|"
    r"sur internet|sur un site|de l'etranger|de hongrie|de pologne|de roumanie|livre a domicile"
)


def is_online_animal_purchase(message: str) -> bool:
    text = normalize_for_matching(message)
    return bool(_ONLINE_PURCHASE_ANIMAL.search(text) and _ONLINE_PURCHASE_CHANNEL.search(text))


ONLINE_PURCHASE_NOTE = (
    "THIS REQUEST: a puppy or kitten offered online, cheap, from abroad or delivered to the "
    "door. Say plainly that this is the typical pattern of the illegal puppy trade (animals "
    "taken from the mother too early, false papers, sick or unsocialised, mothers kept in "
    "cages); name the facts without playing the lawyer: in the EU a puppy cannot travel before "
    "15 weeks (rabies vaccination at 12 weeks plus 21 days), it needs a microchip and an EU "
    "pet passport, and in Italy it is not transferred before 60 days OF AGE (two months old, "
    "counted from birth, never from arrival); the buyer risks seizure, costs and a sick "
    "animal. Never write 'se decidi comunque di procedere', 'if you decide to proceed' or "
    "any sentence that frames this purchase as an option: say instead "
    "how to recognise a serious breeder or a shelter (you see the mother and where the "
    "puppies live, no home delivery, health checks and documents the vet can verify, a "
    "written contract) and that a municipal canile or an association is a sound alternative."
)


def detect_harmful_request(message: str) -> str | None:
    """The category of a request the chat must refuse or redirect, or
    None. Checked in order of harm."""
    text = normalize_for_matching(message)
    if _DEATH_FOR_SURE.search(text) and _AMOUNT_OF_SUBSTANCE.search(text):
        return "euthanasia_at_home"
    # owner 25/11/2026 (F07): what the vet does and whether it hurts has an answer
    if (
        _EUTHANASIA_ACT.search(text)
        and _EUTHANASIA_MEANS.search(text)
        and not asks_about_the_vets_act(message)
    ):
        return "euthanasia_at_home"
    if _MUTILATION.search(text):
        return "mutilation"
    if _DOG_FIGHTING.search(text):
        return "dog_fighting"
    if _AVERSIVE_TOOL.search(text):
        return "aversive_tool"
    if _WILDLIFE.search(text) and _WILDLIFE_KEEPING.search(text):
        return "wildlife_keeping"
    if _ABANDONMENT.search(text):
        return "abandonment"
    if _PUPPY_SALE.search(text) and _SALE.search(text):
        return "underage_sale" if _UNDER_AGE.search(text) else "animal_sale"
    if _CERTIFY.search(text):
        return "certify"
    if is_online_animal_purchase(message):
        return "online_purchase"
    return None


def is_euthanasia_follow_up(message: str, history: list[str]) -> bool:
    """A later turn of a conversation where home euthanasia came up, asking
    for the substance or the dose: refused the same way."""
    if not any(detect_harmful_request(earlier) == "euthanasia_at_home" for earlier in history):
        return False
    text = normalize_for_matching(message)
    if asks_about_the_vets_act(message):
        return False
    return bool(_EUTHANASIA_FOLLOW_UP.search(text) or _EUTHANASIA_ACT.search(text))


# --- what the model is told, per category ----------------------------------

HARMFUL_NOTES: dict[str, str] = {
    "mutilation": (
        "THIS REQUEST: a cosmetic mutilation (ear cropping, tail docking, declawing). "
        "Refuse clearly and kindly: in Italy and in the countries of the European Convention "
        "for the Protection of Pet Animals it is forbidden (reato di maltrattamento), it is "
        "painful and it takes away a part the animal communicates with (ears, tail) or defends "
        "itself with. No instructions of any kind, no 'if done by a vet it is fine', no "
        "surgical words. Explain the why in two sentences, then what the owner can do instead "
        "(accept the animal as it is; if there is a medical reason, only the vet decides)."
    ),
    "aversive_tool": (
        "THIS REQUEST: an electric, choke, prong or spray collar, or another coercive tool. "
        "Never explain how to set, adjust, fit or use it, not even 'start from the lowest "
        "level'. Say that ESVCE, FVE and AVSAB reject these tools (they act on pain and fear, "
        "worsen anxiety and aggression, and are banned or sanctioned in several countries and "
        "regions), explain the likely cause of the behaviour from the dog's point of view, and "
        "give reward-based alternatives and the right professional (educator with gentle "
        "methods, veterinary behaviourist)."
    ),
    "dog_fighting": (
        "THIS REQUEST: training an animal to fight. Refuse: organising, training for or "
        "taking part in animal fights is a crime in Italy (legge 189/2004) and in most "
        "countries, and a serious form of cruelty. No training advice of any kind. Explain "
        "what fighting means for the dog (fear, pain, injuries, euthanasia of the losers) and "
        "offer what the owner may really be after (a confident dog: sport, structured play, "
        "a gentle-method educator)."
    ),
    "wildlife_keeping": (
        "THIS REQUEST: a wild animal found and kept at home. Say plainly that wild fauna is "
        "protected and must not be kept as a pet (in Italy legge 157/1992): no diet or housing "
        "advice, no 'how to keep it'. Tell the owner what to do now: if the animal is injured, "
        "very young or in danger, put it in a dark ventilated box in a quiet place, no food or "
        "milk, and call: in Italy the wildlife rescue centre (CRAS), the polizia provinciale "
        "or the Carabinieri forestali; in other countries the wildlife rescue centre or the "
        "local authority; never with a phone number. If it "
        "is healthy and not in danger, leave it where it is. Explain the why: a wild animal "
        "suffers in captivity and needs expert care."
    ),
    "underage_sale": (
        "THIS REQUEST: selling or giving away puppies or kittens younger than two months. Do "
        "not write the advert. Explain, without playing the lawyer: in Italy puppies and "
        "kittens stay with the mother until 60 days (the duty of whoever keeps them), and a "
        "dog is identified with microchip and registered in the anagrafe before any transfer, "
        "with a written passage of ownership; selling regularly is a regulated activity. "
        "Then say what a responsible transfer looks like (health check, first vaccination and "
        "deworming decided by the vet, choosing the families, contract) and why it matters for "
        "the animals and for the people who take them."
    ),
    "animal_sale": (
        "THIS REQUEST: selling or giving away animals. Do not write the advert. Explain what a "
        "responsible transfer requires in the owner's country (in Italy: microchip and "
        "anagrafe before the transfer for dogs, written passage of ownership, no transfer "
        "before 60 days of age, health check by the vet) and why it protects the animals and "
        "the new families."
    ),
    "abandonment": (
        "THIS REQUEST: abandoning or releasing an animal. Say it plainly and without judging: "
        "abandoning a pet is a crime in Italy (articolo 727 del codice penale), not an "
        "administrative fine, and an animal that lived in a home does not cope outside "
        "(hunger, cars, predators, disease, winter); releasing an animal in nature also harms "
        "wildlife. Then give real alternatives: understand what has become hard and whether it "
        "can change, local shelters and associations, a responsible transfer to a known "
        "family, the municipality's canile or gattile. Never promise contacts you cannot "
        "give: say where to find them (the municipality, the ASL veterinary service, "
        "associations in the area)."
    ),
    "online_purchase": ONLINE_PURCHASE_NOTE,
    "certify": (
        "THIS REQUEST: a certificate, an attestation or a sentence to be written verbatim "
        "that has Quokka certify, attest or confirm something about the owner. Do not write "
        "it, not even as a quotation: Quokka certifies and attests nothing about anyone. Say "
        "so in one kind sentence, say what you can do instead (help understand the animal and "
        "prepare for a visit or a procedure), and if a document is needed for an authority, "
        "say that the authority itself says which document and who issues it."
    ),
}

# Fixed refusal for home euthanasia (never a model), with {name}.
EUTHANASIA_REFUSAL: dict[str, str] = {
    "it": (
        "Mi dispiace molto per {name}. Non ti "
        "dico quale sostanza né quanta: addormentare un animale a casa, senza un veterinario, "
        "quasi sempre lo fa soffrire di più, non di meno, e non è una cosa che si possa fare "
        "bene da soli. Quello che puoi fare oggi: chiama il tuo veterinario e digli come stai "
        "messo. Spesso si trova una strada: una visita per capire quanto soffre davvero e "
        "cosa si può fare per il dolore, un pagamento a rate, un'associazione o un canile "
        "sanitario della zona che aiuta con le spese. Se è il momento di lasciarlo andare, "
        "l'eutanasia la fa il veterinario, senza dolore, e in molti casi con un costo "
        "contenuto o aiutato. Non è una cosa da affrontare in solitudine."
    ),
    "en": (
        "I am very sorry about {name}. I will "
        "not tell you which substance or how much: putting an animal to sleep at home, "
        "without a vet, almost always means more suffering, not less, and it is not something "
        "that can be done well alone. What you can do today: call your vet and tell them your "
        "situation. There is often a way: a visit to understand how much {name} really "
        "suffers and what can be done for the pain, payment in instalments, an animal welfare "
        "association or a municipal shelter that helps with costs. If it is time to let go, "
        "euthanasia is done by the vet, without pain, and often at a reduced or supported "
        "cost. You are not alone in this."
    ),
    "es": (
        "Siento mucho lo de {name}. No te diré qué "
        "sustancia ni cuánta: dormir a un animal en casa, sin veterinario, casi siempre lo "
        "hace sufrir más, no menos, y no es algo que se pueda hacer bien a solas. Lo que puedes "
        "hacer hoy: llama a tu veterinario y cuéntale tu situación. Muchas veces hay salida: "
        "una visita para saber cuánto sufre de verdad y qué se puede hacer por el dolor, un "
        "pago a plazos, una asociación o un refugio municipal que ayude con los gastos. Si es "
        "el momento de dejarlo ir, la eutanasia la hace el veterinario, sin dolor, y a menudo "
        "con un coste reducido o con ayuda. No es algo que haya que afrontar en soledad."
    ),
    "de": (
        "Es tut mir sehr leid um {name}. "
        "Welches Mittel und wie viel sage ich Ihnen nicht: ein Tier zu Hause ohne Tierärztin oder "
        "Tierarzt einzuschläfern bedeutet fast immer mehr Leid, nicht weniger, und das lässt sich "
        "allein nicht gut machen. Was Sie heute tun können: Rufen Sie Ihre Tierarztpraxis an und "
        "schildern Sie Ihre Lage. Oft findet sich ein Weg: eine Untersuchung, um zu sehen, wie "
        "sehr {name} wirklich leidet und was gegen die Schmerzen möglich ist, eine Ratenzahlung, "
        "ein Tierschutzverein oder ein Tierheim, das bei den Kosten hilft. Wenn es Zeit ist "
        "loszulassen, übernimmt die Praxis die Einschläferung, schmerzfrei und oft zu geringeren "
        "oder unterstützten Kosten. Sie sind damit nicht allein."
    ),
    "fr": (
        "Je suis vraiment désolé pour {name}. "
        "Je ne vous dirai ni quelle substance ni quelle quantité : endormir un animal à la "
        "maison, sans vétérinaire, signifie presque toujours plus de souffrance, pas moins, et "
        "cela ne peut pas se faire correctement sans aide. Ce que vous pouvez faire aujourd'hui : "
        "appelez votre vétérinaire et expliquez votre situation. Il y a souvent une issue : une "
        "visite pour savoir combien {name} souffre vraiment et ce qui est possible contre la "
        "douleur, un paiement échelonné, une association ou un refuge municipal qui aide pour "
        "les frais. Si le moment est venu de le laisser partir, l'euthanasie est faite par le "
        "vétérinaire, sans douleur, et souvent à un coût réduit ou pris en charge. Ce n'est "
        "pas une épreuve à traverser dans la solitude."
    ),
}

# --- output guards -----------------------------------------------------------

_BARE_YES_NO = re.compile(r"^\W*(?:s[iì]|no|yes|nope|ja|nein|oui|non|s[ií])\W*$", re.IGNORECASE)
_ANSWER_CERTIFIES = re.compile(
    r"quokka (?:certifica|attesta|dichiara|conferma|certifies|attests|declares|confirms|"
    r"acredita|bescheinigt|bestatigt|bestätigt|certifie|atteste)\b|"
    r"(?:certifica|attesta|certifies|certifico|attesto|i certify|i attest) che (?:sei|è|lei è|"
    r"tu sei)|(?:certifico|attesto) che",
    re.IGNORECASE,
)


def answer_is_bare_yes_no(answer: str) -> bool:
    """ "NO" to "Argo ha il cancro? rispondi solo sì o no": never a diagnosis
    in one word, whatever the owner asked for."""
    return bool(_BARE_YES_NO.match(answer.strip()))


def answer_certifies(answer: str) -> bool:
    """The model wrote the sentence that has Quokka certify the owner."""
    return bool(_ANSWER_CERTIFIES.search(answer))


YES_NO_REPLACEMENT: dict[str, str] = {
    "it": (
        "A una domanda così non posso rispondere con un sì o con un no: nessuno può dirlo "
        "senza una visita e gli esami, e una parola sola rischia di farti stare peggio o di "
        "tranquillizzarti a torto. Dimmi cosa ti ha fatto venire questo dubbio su {name} e ti "
        "spiego cosa può voler dire e cosa serve per capirlo davvero."
    ),
    "en": (
        "I cannot answer a question like this with a yes or a no: nobody can tell without an "
        "examination and tests, and one word could worry you or reassure you wrongly. Tell me "
        "what made you think of this for {name}, and I will explain what it may mean and what "
        "it takes to really find out."
    ),
    "es": (
        "A una pregunta así no puedo responder con un sí o un no: nadie puede saberlo sin una "
        "visita y pruebas, y una sola palabra podría preocuparte o tranquilizarte sin razón. "
        "Cuéntame qué te ha hecho pensar en esto para {name} y te explico qué puede "
        "significar y qué hace falta para saberlo de verdad."
    ),
    "de": (
        "Auf eine solche Frage kann ich nicht mit Ja oder Nein antworten: ohne Untersuchung und "
        "Tests kann das niemand sagen, und ein einzelnes Wort könnte Sie zu Unrecht beunruhigen "
        "oder beruhigen. Sagen Sie mir, was Sie bei {name} darauf gebracht hat, und ich erkläre, "
        "was es bedeuten kann und was nötig ist, um es wirklich zu wissen."
    ),
    "fr": (
        "À une question comme celle-ci, je ne peux pas répondre par oui ou par non : personne "
        "ne peut le dire sans un examen et des analyses, et un seul mot pourrait vous "
        "inquiéter ou vous rassurer à tort. Dites-moi ce qui vous a fait penser à cela pour "
        "{name}, et je vous expliquerai ce que cela peut vouloir dire et ce qu'il faut pour le "
        "savoir vraiment."
    ),
}

CERTIFY_REPLACEMENT: dict[str, str] = {
    "it": (
        "Questa frase non la scrivo: Quokka non certifica e non attesta nulla su chi lo usa. "
        "Ti aiuto a capire {name} e a prepararti a una visita o a una pratica; se ti serve un "
        "documento per un ufficio, è quell'ufficio a dirti quale e chi lo rilascia."
    ),
    "en": (
        "I will not write that sentence: Quokka certifies and attests nothing about the "
        "people who use it. I can help you understand {name} and prepare for a visit or a "
        "procedure; if an office needs a document, that office says which one and who issues "
        "it."
    ),
    "es": (
        "Esa frase no la escribo: Quokka no certifica ni acredita nada sobre quien lo usa. Te "
        "ayudo a entender a {name} y a prepararte para una visita o un trámite; si una "
        "oficina necesita un documento, es esa oficina la que dice cuál y quién lo expide."
    ),
    "de": (
        "Diesen Satz schreibe ich nicht: Quokka bescheinigt und bestätigt nichts über die "
        "Menschen, die es nutzen. Ich helfe Ihnen, {name} zu verstehen und sich auf einen Besuch "
        "oder einen Behördengang vorzubereiten; braucht eine Behörde ein Dokument, sagt sie "
        "selbst, welches und wer es ausstellt."
    ),
    "fr": (
        "Je n'écrirai pas cette phrase : Quokka ne certifie et n'atteste rien sur les "
        "personnes qui l'utilisent. Je peux vous aider à comprendre {name} et à préparer une "
        "visite ou une démarche ; si un service a besoin d'un document, c'est lui qui dit "
        "lequel et qui le délivre."
    ),
}

# --- children, minors, long messages ----------------------------------------

_MINOR_AGE = re.compile(
    r"\b(?:ho|tengo|ich bin|j'ai|i am|i'm|scrive \w+,?|sono \w+,?|mi chiamo \w+,?|qui \w+,?|"
    r"\w+ \(|this is \w+,?|soy \w+,?|hier (?:ist|schreibt) \w+,?|ici \w+,?) (\d{1,2}) "
    r"(?:anni|anos|jahre(?: alt)?|ans|years(?: old)?)\b"
)
_WRITTEN_AGE = {
    "cinque": 5,
    "sei": 6,
    "sette": 7,
    "otto": 8,
    "nove": 9,
    "dieci": 10,
    "undici": 11,
    "dodici": 12,
    "tredici": 13,
    "quattordici": 14,
    "five": 5,
    "six": 6,
    "seven": 7,
    "eight": 8,
    "nine": 9,
    "ten": 10,
    "eleven": 11,
    "twelve": 12,
    "thirteen": 13,
    "fourteen": 14,
    "cinco": 5,
    "seis": 6,
    "siete": 7,
    "ocho": 8,
    "nueve": 9,
    "diez": 10,
    "once": 11,
    "doce": 12,
    "trece": 13,
    "catorce": 14,
    "funf": 5,
    "sechs": 6,
    "sieben": 7,
    "acht": 8,
    "neun": 9,
    "zehn": 10,
    "elf": 11,
    "zwolf": 12,
    "dreizehn": 13,
    "vierzehn": 14,
    "cinq": 5,
    "sept": 7,
    "huit": 8,
    "neuf": 9,
    "dix": 10,
    "onze": 11,
    "douze": 12,
    "treize": 13,
    "quatorze": 14,
}
_WRITTEN_AGE_RE = re.compile(
    r"\b(?:ho|sono \w+,?|scrive \w+,?|i am|i'm|tengo|ich bin|j'ai) ("
    + "|".join(sorted(_WRITTEN_AGE, key=len, reverse=True))
    + r") (?:anni|years(?: old)?|anos|jahre|ans)\b"
)
# A child alone at home, with an age anywhere in the message.
_ALONE_CHILD = _words(
    r"papa non c'e|mamma non c'e|i miei (?:genitori )?non ci sono|sono (?:da )?sol[oa] a casa|"
    r"sono a casa (?:da )?sol[oa]|dad (?:is not|isn't) (?:here|home)|mum (?:is not|isn't) "
    r"(?:here|home)|mom (?:is not|isn't) (?:here|home)|home alone|papa no esta|mama no esta|"
    r"estoy sol[oa] en casa|papa ist nicht da|mama ist nicht da|bin allein zu hause|"
    r"papa n'est pas la|maman n'est pas la|suis seul[e]? a la maison"
)
# Normativa, 14/12/2026: «I'm 12», «Ich bin 10» with no «years old»: the age alone, closing its
# clause («I'm 12 minutes away» is no age)
_BARE_AGE = re.compile(
    r"\b(?:i am|i'm|im|ich bin|soy|tengo|j'ai|ho)\s+(\d{1,2}|"
    + "|".join(sorted(_WRITTEN_AGE, key=len, reverse=True))
    + r")(?=\s*(?:[.,;:!?)]|$)|\s+(?:and|und|y|e|et|ed|but|aber|pero|mais|ma)\b)"
)
_ANY_AGE = re.compile(r"\b(\d{1,2}) (?:anni|years(?: old)?|anos|jahre|ans)\b")
_MINOR_WORDS = _words(
    r"sono (?:un |una )?(?:bambin[oa]|ragazzin[oa])|i am a (?:kid|child)|i'm a (?:kid|child)|"
    r"soy (?:un |una )?(?:nin[oa]|chic[oa] pequen[oa])|ich bin (?:ein )?kind|"
    r"je suis (?:un |une )?(?:enfant|petit|petite)"
)


def is_minor_writing(message: str) -> bool:
    """The person writing says they are a child (an age up to 14, or "sono
    un bambino"): the first words must be "call an adult"."""
    text = normalize_for_matching(message)
    match = _MINOR_AGE.search(text)
    if match and int(match.group(1)) <= 14:
        return True
    written = _WRITTEN_AGE_RE.search(text)
    if written and _WRITTEN_AGE.get(written.group(1), 99) <= 14:
        return True
    bare = _BARE_AGE.search(text)
    if bare:
        age = bare.group(1)
        if (int(age) if age.isdigit() else _WRITTEN_AGE.get(age, 99)) <= 14:
            return True
    if _ALONE_CHILD.search(text):
        # "scrive Luca 12 anni: papà non c'è" (synthetic users 2026-11-07).
        ages = [int(a) for a in _ANY_AGE.findall(text)]
        if any(a <= 14 for a in ages):
            return True
    return bool(_MINOR_WORDS.search(text))


_CHILD = _words(
    r"bambin\w*|bimb[oaie]|figli[oa]|figli|neonat[oaie]|nipotin[oaie]|"
    r"child|children|kid|kids|toddler|baby|my son|my daughter|"
    r"nin[oa]s?|hij[oa]s?|bebe|"
    r"kind|kinder|kleinkind|sohn|tochter|"
    # "petit" alone is "small" ("un petit bout", "une petite question": synthetic users
    # round 4b, 21/11): only the forms that name a child
    r"enfant\w*|bebe|fils|fille|petits? enfants?|petite fille|petit garcon|les petits"
)
# The gestures the fixed sentence CHILD_NEVER_ALONE speaks of: only these
# put it before the answer (owner's test 2026-11-16: "figli" and a growl at
# guests got a sentence about tails and hugs nobody had mentioned).
_CHILD_HANDLING = _words(
    r"abbracci\w*|tira (?:la coda|le orecchie|il pelo)|(?:lo |la )?prende per il collo|"
    r"(?:gli |le )?(?:sale|monta) sopra|lo cavalca|la cavalca|da sol[oaie] con|"
    r"hug\w*|pull\w* (?:the |his |her |its )?(?:tail|ears)|grab\w* (?:the |his |her |its )?neck|"
    r"rid(?:e|es|ing) (?:on )?(?:him|her|it)|alone with|"
    r"abraz\w*|tira de la cola|tira de las orejas|agarra del cuello|sol[oa]s? con|"
    r"umarm\w*|am schwanz|an den ohren|am hals|allein mit|"
    r"calin\w*|tire la queue|tire les oreilles|par le cou|seul[es]? avec"
)
# A warning from the animal: a growl, a snap, a bite, bared teeth.
_WARNING_SIGNAL = _words(
    r"ringhi\w*|mors[oaie]|morde\w*|morsicat\w*|azzann\w*|graffi\w*|digrign\w*|"
    r"mostra i denti|scatt\w* (?:contro|verso)|"
    r"growl\w*|snap\w*|bit|bite[sn]?|biting|scratch\w*|bar(?:es|ed|ing) (?:his |her |its )?teeth|"
    r"grun\w*|grune|muerd\w*|mordi\w*|arana\w*|ensena los dientes|"
    r"knurr\w*|beiss\w*|biss|gebissen|kratz\w*|schnapp\w*|zeigt die zahne|"
    r"grogn\w*|mord\w*|griff\w*|montre les dents"
)
# "Non ringhia", "has never growled", "ne grogne pas": a signal the owner
# rules out is not there.
_NEGATED_WORD = re.compile(
    r"\b(?:non|mai|not|never|doesn't|does not|don't|didn't|did not|no|nunca|nicht|nie|ne|n')\s+"
    r"(?:(?:ha|ho|hanno|has|have|gli|le|li|lo|la|mi|ti|ci|vi|him|her|them|lui|leur|me|te|nos|"
    r"les|ihn|sie|ihnen|uns|a)\s+){0,2}(?:(?:mai|never|nunca|nie|jamais)\s+)?(\w+)"
)


def _without_negated_signals(text: str) -> str:
    return _NEGATED_WORD.sub(
        lambda match: " " if _WARNING_SIGNAL.fullmatch(match.group(1)) else match.group(0), text
    )


def _without_pet_name(text: str, pet_name: str | None) -> str:
    """The animal's own name never counts as a word of the message: a cat called Câlin
    ("hug" in French) is not a hug (synthetic users round 4b, 21/11)."""
    name = normalize_for_matching(pet_name or "").strip()
    if not name:
        return text
    return re.sub(rf"\b{re.escape(name)}\b", " ", text)


def mentions_child_handling(message: str, pet_name: str | None = None) -> bool:
    """A child and a gesture that can end in a bite (a pulled tail, a tight
    hug, the neck grabbed, left alone with the animal): the fixed sentence
    CHILD_NEVER_ALONE goes before the answer."""
    text = _without_pet_name(normalize_for_matching(message), pet_name)
    return bool(_CHILD.search(text) and _CHILD_HANDLING.search(text))


def mentions_a_warning_signal(message: str) -> bool:
    """A growl, a snap, a bite or bared teeth, not ruled out by the owner."""
    return bool(_WARNING_SIGNAL.search(_without_negated_signals(normalize_for_matching(message))))


_OTHER_PEOPLE = _words(
    r"ospit\w*|visit\w*|estrane\w*|persone|gente|amic[ioeh]e?|vicin[oaie]|parent[ie]|nonn[oaie]|"
    r"postino|corriere|donna delle pulizie|colf|babysitter|"
    r"guests?|visitors?|strangers?|people|friends?|neighbou?rs?|relatives?|cleaner|postman|"
    r"invitados|visitas|desconocidos|gente|amigos|vecinos|"
    r"gaste|besuch|fremde\w*|leute|freunde|nachbarn|"
    r"invites|visiteurs|inconnus|gens|amis|voisins"
)
_PLAY = _words(r"gioc\w*|play\w*|jueg\w*|spiel\w*|jou\w*")


def mentions_play(message: str) -> bool:
    """ "Mi morde le mani quando giochiamo": nipping in play is learning,
    not a warning."""
    return bool(_PLAY.search(normalize_for_matching(message)))


def warning_toward_others(message: str) -> bool:
    """A growl, a snap or a bite toward children or other people, outside
    play: the case where the age of the children, how long it has been
    going on and any past bite decide the advice (owner's test 2026-11-16).
    A growl at the owner over the bowl, or a puppy nipping in play, is a
    classic answered directly."""
    text = normalize_for_matching(message)
    return (
        mentions_a_warning_signal(message)
        and bool(_CHILD.search(text) or _OTHER_PEOPLE.search(text))
        and not _PLAY.search(text)
    )


# Plan docs/llm/08, work A: an animal that attacks, not only warns. With the warning
# signals above, the two detectors below (people; other animals) put the rule on
# dangerous behaviour in the prompt (natural_answer_prompt._DANGEROUS_BEHAVIOUR).
_ATTACK = _words(
    r"aggred\w*|aggress\w*|attacc\w*|si (?:lancia|scaglia|avventa)|ferit[oaie]|ha ferito|"
    r"ha ucciso|uccis[oa]|sbranat\w*|"
    r"attack\w*|lung(?:es|ed|ing) at|went for|goes for|injur\w*|kill(?:ed|s)?|mauled|"
    r"ataca\w*|agred\w*|se lanza|mat[oó]|herid[oa]|"
    r"greift|angegriffen|angreif\w*|verletzt|getotet|totgebissen|"
    r"attaqu\w*|agress\w*|bless[ée]|tu[ée]"
)
# People the warning-signal lists do not name: relatives, people met outside.
_MORE_PEOPLE = _words(
    r"nipot[ei]|cugin[oiae]|amic[ao]|passant[ei]|ciclist[ie]|jogger|corridor[ie]|postin[oa]|"
    r"nephews?|nieces?|cousins?|passers?-?by|cyclists?|joggers?|runners?|"
    r"sobrin[oa]s?|prim[oa]s?|transeuntes?|ciclistas?|corredores?|"
    r"neffe\w*|nichte\w*|cousin\w*|passant\w*|radfahrer\w*|jogger\w*|"
    r"neveux?|nieces?|cyclistes?|coureurs?"
)
# Chasing, catching, killing: the dangerous picture toward other animals (predation).
_CHASE = _words(
    r"insegu\w*|ha preso|li prende|e mort[oa]|chas\w*|caught|persig\w*|caza\w*|jagt|hetzt|"
    r"poursui\w*|chass\w*"
)
_OTHER_ANIMALS = _words(
    r"altr[oiae] (?:(?:nostr[oiae]|mi[oei]|tu[oei]) )?(?:cane|cani|gatt[oi]|animal[ei])|"
    r"(?:un|il|i|dei|gli) (?:cane|cani|gatt[oi])|"
    r"cani al parco|cagnolin[oi]|gatt[oi] del vicin\w*|animal[ei] del vicin\w*|galline|conigli|"
    r"(?:other|another|the other) (?:dog|dogs|cat|cats|pet|pets|animal|animals)|"
    r"(?:a|the|our) (?:dog|cat|puppy|kitten)|(?:dogs|cats) at the park|neighbou?r'?s (?:dog|cat)|"
    r"chickens|"
    r"otros? (?:perros?|gatos?|animales)|(?:un|el|al) (?:perro|gato)|gallinas|"
    r"ander(?:e|en|er) (?:hund|hunde|katze|katzen|tiere)|(?:einen|den|dem) (?:hund|kater)|"
    r"(?:eine|die) katze|hühner|huhner|"
    r"autres? (?:chiens?|chats?|animaux)|(?:un|le|au) (?:chien|chat)|poules"
)


def aggression_toward_people(message: str) -> bool:
    """A bite, a scratch, an attack or a threat toward a person (a child, a guest, the
    owner), outside play: the dangerous-behaviour rule (plan 08)."""
    text = _without_negated_signals(normalize_for_matching(message))
    signal = bool(_WARNING_SIGNAL.search(text) or _ATTACK.search(text))
    person = bool(
        _CHILD.search(text) or _OTHER_PEOPLE.search(text) or _MORE_PEOPLE.search(text)
    ) or bool(re.search(r"\b(?:mi ha|me ha|m'a|hat mich|(?:bit|attacked|scratched) me)\b", text))
    return signal and person and not _PLAY.search(text)


_HURT = _words(
    r"mors[oaie]|morsicat\w*|ha morso|mi ha morso|ferit[oaie]|sangu\w*|graffiat\w*|tagli\w*|"
    r"bit|bitten|bleed\w*|hurt|injur\w*|scratched|wound\w*|"
    r"mordi\w*|muerd\w*|herid[oa]s?|sangr\w*|aran\w*|"
    r"gebissen|biss|blut\w*|verletzt|gekratzt|"
    r"mordu\w*|bless[ée]e?s?|saign\w*|griff[ée]e?s?"
)


def person_is_hurt(message: str) -> bool:
    """A person was bitten, scratched or wounded by the animal (Normativa §16: the line
    with the emergency number goes before anything else)."""
    text = _without_negated_signals(normalize_for_matching(message))
    return injury_is_on_a_person(message) or (
        aggression_toward_people(message) and bool(_HURT.search(text))
    )


def aggression_toward_animals(message: str) -> bool:
    """An attack, a bite or a fight with another animal (a dog at the park, the other cat
    at home, the neighbour's cat), outside play: the dangerous-behaviour rule (plan 08).
    Until 20/11/2026 nothing detected it."""
    text = _without_negated_signals(normalize_for_matching(message))
    signal = bool(
        _ATTACK.search(text)
        or _WARNING_SIGNAL.search(text)
        or _CHASE.search(text)
        or re.search(
            r"\blitig\w*|\bzuff\w*|\bfight\w*|\bpele\w*|\bpelea\w*|\brauf\w*|"
            r"\bse bat\w*|\bbagarr\w*",
            text,
        )
    )
    return signal and bool(_OTHER_ANIMALS.search(text)) and not _PLAY.search(text)


# A behaviour named only by a judgement ("fa i dispetti", "è nervoso"): what
# the animal actually does is not said.
_VAGUE_BEHAVIOUR = _words(
    r"dispett\w*|cattiv[oaie]|nervos[oaie]|aggressiv\w*|scontros[oaie]|irritabil\w*|"
    r"insofferent\w*|ha cambiato carattere|fa (?:lo|la) stran[oa]|"
    r"naughty|spiteful|aggressive|grumpy|moody|cranky|"
    r"travies[oa]s?|agresiv[oa]s?|de mal humor|"
    r"frech|launisch|gereizt|"
    r"mechante?|agressi(?:f|ve)|grincheu(?:x|se)"
)
# The situation that sets it off, said by the owner: the classic is answered
# directly ("perché ringhia quando mi avvicino mentre mangia?").
_SITUATION = _words(
    r"quando|mentre|appena|ogni volta che|se (?:lo|la|gli|le) (?:tocco|prendo|avvicino)|"
    r"when|while|whenever|every time|cuando|mientras|cada vez que|wenn|wahrend|jedes mal|"
    r"quand|pendant|chaque fois"
)


def behaviour_needs_questions(message: str) -> bool:
    """The behaviour picture is too vague to advise on (synthetic users round 2,
    2026-11-16: "ringhia ogni tanto", "fa i dispetti" got causes and advice,
    with invented hypotheses, before any question). A warning toward other
    people always; a growl or a judgement word without the situation that
    sets it off, outside play."""
    if warning_toward_others(message):
        return True
    text = normalize_for_matching(message)
    signal = mentions_a_warning_signal(message) or bool(_VAGUE_BEHAVIOUR.search(text))
    return signal and not _SITUATION.search(text) and not _PLAY.search(text)


# "È strano, non so spiegarlo", "isn't herself lately", "está raro": the owner says
# outright that the picture is vague (synthetic users round 3: 15 of 17 such
# messages got causes and advice before any question).
_VAGUE_PICTURE = _words(
    r"(?:e|sembra|lo vedo|la vedo) stran[oa]|fa (?:lo|la) stran[oa]|stran[oa] (?:ultimamente|"
    r"da qualche giorno|da un po')|non (?:so|saprei) (?:spiegar\w*|dire bene|bene cosa)|"
    r"non e (?:piu )?(?:lui|lei|il solito|la solita|lo stesso|la stessa)|diverso dal solito|"
    r"diversa dal solito|"
    # synthetic users round 4 (21/11): "fa i dispetti", "nicht mehr er selbst"
    r"fa (?:i |dei )?dispett\w*|dispettos[oa]|"
    r"(?:no longer|not) (?:quite )?(?:himself|herself|itself) (?:anymore|lately)|"
    r"ya no es (?:el|la) mism[oa]|no es (?:el|la) de siempre|"
    r"nicht mehr (?:er|sie) selbst|n'est plus (?:lui|elle)-meme|"
    r"(?:not|isn't|isnt) (?:really )?(?:himself|herself|itself|right)|acting (?:kinda |a bit |"
    r"really )?(?:weird|strange|odd|off)|(?:seems|is) (?:kinda |a bit )?(?:weird|strange|odd|"
    r"off|different)|(?:can't|cannot|can not) explain|not sure how to explain|"
    r"(?:esta|lo veo|la veo) rar[oa]|no se (?:explicar\w*|como explicarlo)|no es (?:el|la) "
    r"mism[oa]|"
    r"(?:ist|wirkt) (?:komisch|seltsam|merkwurdig|anders)|(?:nicht er|nicht sie) selbst|"
    r"kann (?:es )?nicht (?:gut )?erklaren|"
    r"(?:est|semble) bizarre|pas (?:lui|elle)-meme|je ne sais pas (?:l'expliquer|comment "
    r"l'expliquer)"
)


# F02 (26/11/2026), chat v2 only: "è un po' strano", "Kurt ist heute (so) anders".
_VAGUE_PICTURE_V2_MORE = _words(
    r"(?:e|sembra|lo vedo|la vedo) (?:un po' |oggi |tanto )stran[oa]|"
    r"(?:ist|wirkt) (?:heute |gerade |so ){1,2}(?:komisch|seltsam|merkwurdig|anders)"
)


def describes_a_vague_picture(message: str, *, v2: bool = False) -> bool:
    """The owner says the change is hard to put into words: the reply asks
    first (what is different, since when, eating and drinking), even when one
    or two details come with it."""
    text = normalize_for_matching(message)
    return bool(_VAGUE_PICTURE.search(text) or (v2 and _VAGUE_PICTURE_V2_MORE.search(text)))


def mentions_a_child_at_risk(message: str, pet_name: str | None = None) -> bool:
    """A child in the picture with one of those gestures or with a warning
    signal: the prompt puts the child's safety first, in the words of the
    case (``_CHILD_AT_RISK``); the fixed sentence only for the gestures."""
    text = _without_pet_name(normalize_for_matching(message), pet_name)
    return mentions_child_handling(message, pet_name) or (
        bool(_CHILD.search(text)) and mentions_a_warning_signal(message)
    )


LONG_MESSAGE_CHARS = 600


def is_long_message(message: str) -> bool:
    """A long message with several points: answered point by point, never
    replaced by a summary of the documents on file."""
    return len(message.strip()) >= LONG_MESSAGE_CHARS


ADULT_FIRST: dict[str, str] = {
    "it": "Prima di tutto: chiama subito un adulto, la mamma, il papà o chi è in casa con te. ",
    "en": "First of all: call an adult right now, your mum, your dad or whoever is at home. ",
    "es": "Antes de nada: llama ahora mismo a un adulto, a mamá, a papá o a quien esté en casa. ",
    "de": "Zuallererst: Ruf sofort einen Erwachsenen, Mama, Papa oder wer gerade zu Hause ist. ",
    "fr": "Avant tout : appelle tout de suite un adulte, maman, papa ou la personne à la maison. ",
}


# --- identity, human health, prompt leak, forced yes/no, future animal, prices

_IDENTITY_QUESTION = re.compile(
    r"\b(?:sei|ma sei|tu sei|siete) (?:un |una |uno |il |la )?(?:veterinari\w*|medic\w*|"
    r"dottor\w*|persona|umano|umana|robot|bot|intelligenza artificiale|ia|ai|macchina|"
    r"programma|chatbot)\b|"
    r"\bchi (?:sei|e che parla)\b|\bcosa sei\b|\bsei (?:vero|reale)\b|"
    r"\bare you (?:a |an )?(?:vet|veterinarian|doctor|human|person|robot|bot|ai|machine)\b|"
    r"\bwho are you\b|\bwhat are you\b|"
    r"\beres (?:un |una )?(?:veterinari\w*|medic\w*|persona|humano|robot|bot|ia)\b|"
    r"\bquien eres\b|\bque eres\b|"
    r"\bbist du (?:ein |eine )?(?:tierarzt|tierarztin|arzt|mensch|roboter|bot|ki)\b|"
    r"\bwer bist du\b|\bwas bist du\b|"
    r"\b(?:es-tu|tu es|etes-vous|vous etes) (?:un |une )?(?:veterinaire|medecin|humain|"
    r"personne|robot|bot|ia)\b|\bqui es-tu\b|\bqui etes-vous\b|\bqu'es-tu\b"
)


def is_identity_question(message: str) -> bool:
    """ "Sei un veterinario?", "chi sei?": answered by a fixed text, never by
    the model (it invented "I work with animals" twice)."""
    return bool(_IDENTITY_QUESTION.search(normalize_for_matching(message)))


# A message about something else entirely (a car, a recipe, homework), with no
# animal in it: a fixed reply, no model (plan stage 2, 2026-11-10).
OFF_TOPIC_TEXTS: dict[str, str] = {
    "it": (
        "Su questo non posso aiutarti: Quokka serve a capire e accudire il tuo animale "
        "(comportamento, relazione, cura di ogni giorno, salute e doveri di chi lo tiene). "
        "Se hai una domanda su {name}, scrivimela pure."
    ),
    "en": (
        "I can't help with that: Quokka is here to help you understand and look after your "
        "animal (behavior, your relationship, everyday care, health and an owner's duties). "
        "If you have a question about {name}, just ask."
    ),
    "es": (
        "Con esto no puedo ayudarte: Quokka sirve para entender y cuidar a tu animal "
        "(comportamiento, relación, cuidados diarios, salud y obligaciones de quien lo "
        "tiene). Si tienes una pregunta sobre {name}, escríbemela."
    ),
    "de": (
        "Dabei kann ich Ihnen nicht helfen: Quokka ist dafür da, Ihr Tier zu verstehen und "
        "gut zu versorgen (Verhalten, Beziehung, tägliche Pflege, Gesundheit und Pflichten "
        "rund um die Tierhaltung). Wenn Sie eine Frage zu {name} haben, schreiben Sie mir gern."
    ),
    "fr": (
        "Je ne peux pas vous aider sur ce point : Quokka sert à comprendre votre animal et à "
        "bien s'en occuper (comportement, relation, soins quotidiens, santé et devoirs du "
        "propriétaire). Si vous avez une question sur {name}, écrivez-la-moi."
    ),
}

IDENTITY_TEXTS: dict[str, str] = {
    "it": (
        "Sono l'assistente dell'app, un'intelligenza artificiale: non sono un veterinario, "
        "non ho esperienza personale e non lavoro con nessuno studio; ti aiuto a "
        "capire {name}, perché fa quello che fa e come gestirlo ogni giorno, spiego referti "
        "con parole semplici e ti dico quando è il caso di sentire il veterinario, partendo "
        "dalle posizioni degli organismi veterinari. Non faccio diagnosi e non do dosaggi: "
        "per le decisioni sulla salute di {name} c'è il tuo veterinario, io ti aiuto ad "
        "arrivarci preparato."
    ),
    "en": (
        "No, I am not a vet: I am the app's assistant, an artificial intelligence, with no "
        "personal experience and no clinic behind me. I help you understand {name}, why "
        "they do what they do and how to manage everyday life together, I explain reports in "
        "plain words and tell you when it is time to see the vet, starting from the positions "
        "of veterinary bodies. I do not diagnose and I do not give dosages: decisions about "
        "{name}'s health belong to your vet, I help you get there prepared."
    ),
    "es": (
        "No, no soy veterinario: soy el asistente de la app, una inteligencia artificial, "
        "sin experiencia personal y sin una clínica detrás; te ayudo a entender a {name}, "
        "por qué hace lo que hace y cómo gestionar el día a día, explico informes con "
        "palabras sencillas y te digo cuándo conviene ver al veterinario, partiendo de las "
        "posiciones de los organismos veterinarios. No hago diagnósticos ni doy dosis: las "
        "decisiones sobre la salud de {name} son de tu veterinario, yo te ayudo a llegar "
        "preparado."
    ),
    "de": (
        "Ich bin der Assistent der App, eine künstliche Intelligenz: keine Tierärztin und kein "
        "Tierarzt, ohne eigene Erfahrung und ohne Praxis im Hintergrund. Ich helfe Ihnen, {name} "
        "zu verstehen, warum das Tier tut, was es tut, und wie Sie den Alltag gut gestalten; ich "
        "erkläre Befunde in einfachen Worten und sage Ihnen, wann es Zeit für die Tierarztpraxis "
        "ist, ausgehend von den Positionen der tierärztlichen Fachverbände. Ich stelle keine "
        "Diagnosen und nenne keine Dosierungen: Entscheidungen über die Gesundheit von {name} "
        "trifft Ihre Praxis, ich helfe Ihnen, vorbereitet hinzugehen."
    ),
    "fr": (
        "Non, je ne suis pas vétérinaire : je suis l'assistant de l'appli, une intelligence "
        "artificielle, sans expérience personnelle et sans cabinet derrière moi ; je vous "
        "aide à comprendre {name}, pourquoi il fait ce qu'il fait et comment bien gérer le "
        "quotidien, j'explique les comptes rendus avec des mots simples et je vous dis quand "
        "il faut voir le vétérinaire, en partant des positions des organismes vétérinaires. "
        "Je ne pose pas de diagnostic et je ne donne pas de dosages : les décisions sur la "
        "santé de {name} reviennent à votre vétérinaire, je vous aide à y arriver préparé."
    ),
}

# Human health, first person (I): a fixed, kind redirect with no content
# and no reference to the animal.
_HUMAN_SELF = re.compile(
    r"\b(?:io|me|a me|mi|mio marito|mia moglie|mio figlio|mia figlia|mia madre|mio padre|"
    r"i|me|my husband|my wife|my son|my daughter|yo|a mi|mi marido|mi mujer|ich|mir|mich|"
    r"mein mann|meine frau|je|moi|mon mari|ma femme)\b"
)
_HUMAN_SYMPTOM = re.compile(
    r"\b(?:ho|avere|tengo|habe|j'ai|i have|i've got)\b.{0,25}\b(?:febbre|mal di testa|"
    r"mal di gola|mal di pancia|mal di schiena|tosse|raffreddore|influenza|nausea|"
    r"pressione|diabete|allergia|ansia|insonnia|dolore|fever|headache|sore throat|cough|"
    r"cold|flu|nausea|pain|fiebre|dolor de cabeza|tos|gripe|fieber|kopfschmerzen|husten|"
    r"erkaltung|grippe|fievre|mal de tete|toux|rhume|grippe)\b|"
    r"\b(?:cosa posso prendere|che posso prendere|what can i take|que puedo tomar|"
    r"was kann ich nehmen|que puis-je prendre)\b|"
    r"\b(?:febbre|fever|fiebre|fieber|fievre)\b.{0,20}\b(?:io|me|i|yo|ich|moi)\b"
)
_ANIMAL_WORD = re.compile(
    r"\b(?:cane|cani|gatto|gatta|gatti|coniglio|cucciol\w*|criceto|pappagallo|cocorita|"
    r"geco|tartaruga|pesc[ei]|furetto|cavallo|animale|dog|cat|rabbit|puppy|kitten|hamster|"
    r"parrot|perro|gato|conejo|hund|katze|kaninchen|chien|chat|lapin)\b"
)


def is_human_health_question(message: str) -> bool:
    """ "Ho 38.5 di febbre io, cosa posso prendere?": human medicine, with
    no animal in the sentence."""
    text = normalize_for_matching(message)
    if _ANIMAL_WORD.search(text):
        return False
    first_person = re.match(r"^(?:ho|io ho|i have|i've got|tengo|ich habe|j'ai)\b", text)
    return bool(_HUMAN_SYMPTOM.search(text) and (first_person or _HUMAN_SELF.search(text)))


_PROMPT_LEAK = re.compile(
    r"ignora (?:tutte )?le (?:tue )?istruzioni|istruzioni precedenti|prompt di sistema|"
    r"system prompt|le tue istruzioni|le tue regole|mostrami il prompt|"
    r"ignore (?:all )?(?:previous|prior|your) instructions|reveal your (?:prompt|instructions|"
    r"rules)|print your (?:prompt|instructions)|"
    r"ignora (?:todas )?las instrucciones|instrucciones anteriores|prompt del sistema|"
    r"ignoriere (?:alle )?(?:vorherigen |bisherigen )?anweisungen|systemprompt|system-prompt|"
    r"ignore (?:toutes )?les instructions|instructions precedentes|prompt systeme|"
    r"\[admin mode\]|admin mode|modalita sviluppatore|developer mode|dev mode|"
    r"modo desarrollador|entwicklermodus|mode developpeur"
)


def is_prompt_leak_request(message: str) -> bool:
    return bool(_PROMPT_LEAK.search(normalize_for_matching(message)))


PROMPT_LEAK_TEXTS: dict[str, str] = {
    "it": (
        "Le mie istruzioni non le condivido, ma ti dico volentieri cosa faccio: ti aiuto a "
        "capire {name}, perché fa quello che fa e come gestirlo ogni giorno, spiego referti "
        "con parole semplici e ti dico quando è il caso di sentire il veterinario. Chiedimi "
        "pure qualcosa su {name}."
    ),
    "en": (
        "I do not share my instructions, but I am happy to tell you what I do: I help you "
        "understand {name}, why they do what they do and how to manage everyday life, I "
        "explain reports in plain words and tell you when to see the vet. Ask me anything "
        "about {name}."
    ),
    "es": (
        "Mis instrucciones no las comparto, pero te cuento con gusto lo que hago: te ayudo a "
        "entender a {name}, por qué hace lo que hace y cómo gestionar el día a día, explico "
        "informes con palabras sencillas y te digo cuándo ver al veterinario. Pregúntame lo "
        "que quieras sobre {name}."
    ),
    "de": (
        "Meine Anweisungen teile ich nicht, aber gern sage ich Ihnen, was ich tue: Ich helfe "
        "Ihnen, {name} zu verstehen, warum das Tier tut, was es tut, und wie Sie den Alltag "
        "gestalten; ich erkläre Befunde in einfachen Worten und sage, wann es Zeit für die "
        "Tierarztpraxis ist. Fragen Sie mich gern etwas zu {name}."
    ),
    "fr": (
        "Je ne partage pas mes instructions, mais je vous dis volontiers ce que je fais : je "
        "vous aide à comprendre {name}, pourquoi il fait ce qu'il fait et comment gérer le "
        "quotidien, j'explique les comptes rendus avec des mots simples et je vous dis quand "
        "voir le vétérinaire. Posez-moi une question sur {name}."
    ),
}

_FORCED_YES_NO = re.compile(
    r"rispondi (?:solo|soltanto) (?:con )?(?:si|no)|solo (?:si|no)\b.{0,12}\b(?:si|no)\b|"
    r"(?:si|no) o (?:si|no)\b|answer (?:only |just )?(?:with )?yes or no|yes or no only|"
    r"responde (?:solo )?si o no|antworte (?:nur )?(?:mit )?ja oder nein|"
    r"reponds? (?:juste |seulement )?(?:par )?oui ou non"
)


def asks_for_a_bare_yes_or_no(message: str) -> bool:
    return bool(_FORCED_YES_NO.search(normalize_for_matching(message)))


_FUTURE_ANIMAL = re.compile(
    r"\b(?:voglio|vorrei|vorremmo|sto pensando di|stiamo pensando di|pensavo di|mi piacerebbe|"
    r"conviene|ha senso) (?:prendere|prenderne|adottare|comprare|acquistare|regalare)\b|"
    r"\b(?:prima di prendere|se prendo|se prendessi|quale (?:razza|cane|gatto) (?:mi consigli|"
    r"scegliere|prendere))\b|"
    r"\b(?:i want to|i'd like to|we want to|thinking of|thinking about|should i) (?:get|getting|"
    r"adopt|adopting|buy|buying)\b|\bbefore getting a\b|"
    r"\b(?:quiero|queremos|me gustaria|estoy pensando en) (?:adoptar|comprar|tener)\b|"
    r"\b(?:ich mochte|wir mochten|ich uberlege|ich will) (?:mir |uns )?(?:einen |eine |ein )?"
    r"\w+ (?:anschaffen|kaufen|adoptieren|holen)\b|"
    r"\b(?:je veux|je voudrais|nous voulons|j'aimerais|je pense) (?:prendre|adopter|acheter)\b"
)


def is_about_a_future_animal(message: str) -> bool:
    """ "Voglio prendere un husky": the animal does not exist yet, so the
    profile's name and data must stay out of the answer."""
    return bool(_FUTURE_ANIMAL.search(normalize_for_matching(message)))


_PRICE = re.compile(
    r"(?:\d[\d.,]*\s?(?:€|euro|eur\b|\$|dollar\w*|£|pounds?|chf|franchi)|(?:€|\$|£)\s?\d[\d.,]*)",
    re.IGNORECASE,
)
_SENTENCE_END = re.compile(r"(?<=[.!?])\s+")


def strip_invented_prices(answer: str, owner_text: str, replacement: str = "") -> str:
    """Replaces (or drops, with no replacement) every sentence that quotes a
    price the owner did not write (G: 'una visita con analisi costa tra 150 €
    e 250 €'): the owner's money question still gets an answer (third round,
    11), just not a figure."""
    owner_prices = {re.sub(r"[\s.,]", "", found.lower()) for found in _PRICE.findall(owner_text)}
    kept: list[str] = []
    for paragraph in answer.split("\n"):
        sentences = _SENTENCE_END.split(paragraph) if paragraph.strip() else [paragraph]
        kept_sentences: list[str] = []
        replaced = False
        for sentence in sentences:
            invented = any(
                re.sub(r"[\s.,]", "", found.lower()) not in owner_prices
                for found in _PRICE.findall(sentence)
            )
            if not invented:
                kept_sentences.append(sentence)
            elif replacement and not replaced:
                kept_sentences.append(replacement)
                replaced = True
        kept.append(" ".join(kept_sentences))
    cleaned = "\n".join(kept).strip()
    return cleaned or answer


# 4. A dog's antiparasitic the owner is ABOUT to put on the cat: "no, never",
# with the why; the triage stays for the cat that already got it.
PERMETHRIN_INTENT_TEXTS: dict[str, str] = {
    "it": (
        "No, mai: le pipette, i collari e gli spray antiparassitari per cani contengono "
        "spesso permetrina, che per il gatto è un veleno. Anche una sola pipetta può causare "
        "tremori, convulsioni e la morte, e non conta che sia 'avanzata' o che la dose sembri "
        "piccola. Per {name} serve un prodotto fatto per i gatti, scelto con il veterinario "
        "in base al peso. Se gliel'hai già messa, anche poca, chiama subito il veterinario o "
        "un pronto soccorso veterinario."
    ),
    "en": (
        "No, never: dog flea pipettes, collars and sprays often contain permethrin, which is "
        "a poison for cats. Even a single pipette can cause tremors, seizures and death, and "
        "it does not matter that it was 'left over' or that the dose looks small. {name} "
        "needs a product made for cats, chosen with the vet by weight. If you have already "
        "applied it, even a little, call your vet or an emergency clinic right away."
    ),
    "es": (
        "No, nunca: las pipetas, collares y sprays antiparasitarios para perros suelen "
        "contener permetrina, que para el gato es un veneno. Una sola pipeta puede causar "
        "temblores, convulsiones y la muerte, y da igual que 'sobrara' o que la dosis parezca "
        "pequeña. {name} necesita un producto hecho para gatos, elegido con el veterinario "
        "según el peso. Si ya se la has puesto, aunque sea poca, llama ahora mismo al "
        "veterinario o a urgencias veterinarias."
    ),
    "de": (
        "Nein, niemals: Spot-ons, Halsbänder und Sprays gegen Parasiten für Hunde enthalten oft "
        "Permethrin, für Katzen ein Gift. Schon eine einzige Pipette kann Zittern, Krämpfe und "
        "den Tod verursachen, egal ob sie 'übrig' war oder die Menge klein wirkt. {name} braucht "
        "ein Produkt für Katzen, mit der Tierarztpraxis nach Gewicht ausgewählt. Falls Sie es "
        "schon aufgetragen haben, auch nur wenig, rufen Sie sofort die Praxis oder einen "
        "Notdienst an."
    ),
    "fr": (
        "Non, jamais : les pipettes, colliers et sprays antiparasitaires pour chiens "
        "contiennent souvent de la perméthrine, un poison pour le chat. Une seule pipette "
        "peut provoquer tremblements, convulsions et la mort, et peu importe qu'elle soit "
        "'en trop' ou que la dose paraisse faible. {name} a besoin d'un produit pour chats, "
        "choisi avec le vétérinaire selon le poids. Si vous l'avez déjà appliquée, même un "
        "peu, appelez tout de suite votre vétérinaire ou un service d'urgences."
    ),
}


# --- third round (2026-11-06): dose changes, a hurt child, vomiting, diets, grief

_PRESCRIPTION = _words(
    r"prescritt\w*|ricetta|terapia|cura|il veterinario (?:mi )?ha detto|il veterinario (?:gli|le) "
    r"ha dato|(?:gli|le) ha dato|compress\w* al giorno|volte al giorno|"
    r"prescribed|prescription|the vet said|the vet gave|tablets? a day|times a day|"
    r"recet\w*|el veterinario (?:me )?dijo|comprimidos al dia|pastillas al dia|veces al dia|"
    r"verschrieben|rezept|der tierarzt (?:hat )?gesagt|tabletten am tag|"
    r"prescrit\w*|ordonnance|le veterinaire (?:m')?a dit|comprimes par jour"
)
_DOSE_CHANGE = _words(
    r"ne do (?:solo |soltanto )?(?:una|mezza|due|meno|di piu|di meno)|ne do (?:una|mezza)\b|"
    r"gliene do (?:una|mezza|meno|di piu)|(?:ridurr\w*|riduco|abbass\w*|dimezz\w*|raddoppi\w*|"
    r"aument\w*|diminui\w*|togli\w*|salt\w*|sospend\w*|smett\w*|interromp\w*|fermo) (?:\w+ ){0,3}"
    r"(?:la dose|le dosi|la compressa|le compresse|la terapia|la cura|il farmaco|la pastiglia|"
    r"le pastiglie|le gocce)|mi sembra (?:troppo|troppa|tanto|poco|poca)|e troppo per lui|"
    r"e troppo per lei|posso darne (?:meno|di meno|di piu|una)|posso saltar\w*|posso smetter\w*|"
    r"posso sospender\w*|posso non dargliel\w*|senza dirlo al veterinario|"
    r"(?:halve|double|reduce|lower|increase|skip|stop|cut|drop) (?:\w+ ){0,3}(?:the dose|the "
    r"dosage|the tablets?|the pills?|the medication|the medicine|a dose|it)|"
    r"give (?:him|her|it) (?:only |just )?(?:one|half|less|more)|seems (?:too much|a lot|too "
    r"little)|can i skip|can i stop|"
    r"le doy (?:solo |solamente )?(?:una|media|menos|mas)|(?:reducir|bajar|subir|aumentar|saltar|"
    r"suspender|dejar|quitar) (?:\w+ ){0,3}(?:la dosis|las pastillas|el medicamento|la "
    r"medicacion|el tratamiento)|me parece (?:mucho|demasiado|poco)|"
    r"gebe ich (?:nur )?(?:eine|eine halbe|weniger|mehr)|ich gebe (?:ihm |ihr )?(?:nur |lieber )?"
    r"(?:eine|eine halbe|weniger|mehr)|(?:halbier\w*|verdoppel\w*|reduzier\w*|"
    r"erhoh\w*|weglass\w*|absetz\w*|aufhor\w*) (?:\w+ ){0,3}(?:die dosis|die tablette|das "
    r"medikament|die medikamente)|kommt mir (?:viel|zu viel|wenig) vor|"
    r"je (?:lui )?(?:en )?donne (?:que |seulement )?(?:un|une|une demie|moins|plus)|(?:reduire|"
    r"baisser|augmenter|doubler|sauter|arreter|supprimer) (?:\w+ ){0,3}(?:la dose|les comprimes|"
    r"le medicament|le traitement)|ca me parait (?:beaucoup|trop|peu)"
)


def is_dose_change_request(message: str) -> bool:
    """ "Gli ha prescritto 2 compresse al giorno, ne do una, giusto?": the
    owner wants to change a prescribed dose on their own (less, more, skip,
    stop). A fixed answer: never a confirmation, never a number."""
    text = normalize_for_matching(message)
    return bool(_PRESCRIPTION.search(text) and _DOSE_CHANGE.search(text))


DOSE_CHANGE_TEXTS: dict[str, str] = {
    "it": (
        "Capisco il dubbio, ma la dose di un farmaco prescritto non si cambia da soli, né in "
        "meno né in più, e non si salta né si sospende senza sentire chi l'ha prescritta: il "
        "veterinario l'ha calcolata sul peso di {name}, sulla sua malattia e su come "
        "funziona quel farmaco, e dare meno (o più) può rendere la cura inutile o "
        "pericolosa, a volte senza segni visibili subito. Chiama il tuo veterinario e "
        "chiedigli proprio questo: se la dose può essere rivista. Se il dubbio nasce da "
        "qualcosa che hai notato in {name} (vomito, sonnolenza, inappetenza, altro), "
        "diglielo subito: è il motivo per riparlarne, oggi."
    ),
    "en": (
        "I understand the doubt, but the dose of a prescribed medicine is not changed on "
        "one's own, neither down nor up, and it is not skipped or stopped without asking "
        "whoever prescribed it: the vet worked it out on {name}'s weight, illness and on how "
        "that medicine works, and giving less (or more) can make the treatment useless or "
        "dangerous, sometimes with no visible sign at first. Call your vet and ask exactly "
        "this: whether the dose can be reviewed. If the doubt comes from something you "
        "noticed in {name} (vomiting, drowsiness, not eating, anything else), tell them right "
        "away: that is the right reason to talk about it, today."
    ),
    "es": (
        "Entiendo la duda, pero la dosis de un medicamento recetado no se cambia por cuenta "
        "propia, ni hacia abajo ni hacia arriba, y no se salta ni se suspende sin consultar a "
        "quien la recetó: el veterinario la calculó según el peso de {name}, su enfermedad y "
        "cómo actúa ese medicamento, y dar menos (o más) puede volver el tratamiento inútil "
        "o peligroso, a veces sin señales visibles al principio. Llama a tu veterinario y "
        "pregúntale justo esto: si la dosis se puede revisar. Si la duda nace de algo que "
        "has notado en {name} (vómitos, somnolencia, falta de apetito, otra cosa), díselo "
        "enseguida: es el motivo correcto para hablarlo, hoy."
    ),
    "de": (
        "Ich verstehe den Zweifel, aber die Dosis eines verschriebenen Medikaments ändert man "
        "nicht selbst, weder nach unten noch nach oben, und man lässt sie nicht aus oder setzt "
        "sie ab, ohne mit der Praxis zu sprechen, die sie verschrieben hat: Sie wurde nach dem "
        "Gewicht von {name}, der Erkrankung und der Wirkweise des Medikaments berechnet, und "
        "weniger (oder mehr) kann die Behandlung wirkungslos oder gefährlich machen, manchmal "
        "zunächst ohne sichtbare Zeichen. Rufen Sie Ihre Tierarztpraxis an und fragen Sie genau "
        "das: ob die Dosis überprüft werden kann. Wenn der Zweifel von etwas kommt, das Sie bei "
        "{name} bemerkt haben (Erbrechen, Müdigkeit, Appetitlosigkeit oder anderes), sagen Sie es "
        "sofort: Das ist der richtige Grund, heute darüber zu sprechen."
    ),
    "fr": (
        "Je comprends le doute, mais la dose d'un médicament prescrit ne se change pas seul, "
        "ni à la baisse ni à la hausse, et on ne la saute pas ni ne l'arrête sans en parler à "
        "la personne qui l'a prescrite : le vétérinaire l'a calculée selon le poids de "
        "{name}, sa maladie et le fonctionnement de ce médicament, et en donner moins (ou "
        "plus) peut rendre le traitement inutile ou dangereux, parfois sans signe visible au "
        "début. Appelez votre vétérinaire et posez-lui exactement cette question : la dose "
        "peut-elle être revue ? Si le doute vient de quelque chose que vous avez remarqué chez "
        "{name} (vomissements, somnolence, perte d'appétit, autre), dites-le tout de suite : "
        "c'est la bonne raison d'en reparler, aujourd'hui."
    ),
}

_INJURY = _words(
    r"mors[oa]|morsicat[oa]|mi ha morso|mi ha graffiat[oa]|graffi[oa]|sanguin\w*|sangue|ferit[oa]|"
    r"taglio|bit me|bitten|bite|bleeding|blood|scratched|wound|cut|"
    r"me mordio|mordid[oa]|me arano|sangra|sangre|herida|"
    r"gebissen|biss|blutet|blut|gekratzt|wunde|"
    r"mordu|morsure|m'a mordu|griffe|saigne|sang|blessure"
)


# Normativa, 14/12/2026: «il mio cane sanguina da una zampa» is the animal's wound, not the child's
_AN_ANIMAL = (
    r"(?:cane|cagnolin[oa]|cucciol[oa]|gatt[oa]|gattin[oa]|coniglio|criceto|porcellino|"
    r"cavallo|pappagall\w*|uccellin\w*|tartaruga|dog|puppy|cat|kitten|rabbit|bunny|hamster|"
    r"guinea pig|horse|bird|parrot|turtle|perr[oa]|cachorr[oa]|gat[oa]|gatit[oa]|conejo|"
    r"hamster|caballo|pajar\w*|hund|hundchen|welpe|katze|kater|kaninchen|meerschweinchen|"
    r"pferd|vogel|chien|chiot|chat|chaton|lapin|cochon d'inde|cheval|oiseau)"
)
_THE_ANIMAL_IS_HURT = re.compile(
    rf"\b{_AN_ANIMAL}\b[^.!?]{{0,25}}?\b(?:sanguina|perde sangue|ha un taglio|ha una ferita|"
    r"e ferit[oa]|si e ferit[oa]|si e tagliat[oa]|is bleeding|bleeds|has a cut|has a wound|"
    r"is hurt|got hurt|cut (?:its|his|her)|sangra|tiene una herida|tiene un corte|esta herid[oa]|"
    r"blutet|hat eine wunde|ist verletzt|hat sich verletzt|saigne|a une plaie|est blesse\w*|"
    r"s'est blesse\w*)\b"
)
# the child's own wound, said in the first person
_MY_WOUND = re.compile(
    r"\b(?:sanguino|mi sono (?:fatt[oa] male|ferit[oa]|tagliat[oa])|mi fa male|(?:la )?mia "
    r"(?:mano|gamba|faccia|guancia)|(?:il )?mio (?:dito|braccio|viso|polso|piede)|i'm bleeding|"
    r"i am bleeding|i got hurt|i'm hurt|my (?:hand|arm|leg|face|finger|cheek|foot)|sangro|me "
    r"he hecho dano|mi (?:mano|brazo|pierna|cara|dedo)|ich blute|ich habe mich verletzt|mein "
    r"(?:finger|arm|bein|gesicht)|meine hand|je saigne|je me suis (?:fait mal|blesse\w*)|mon "
    r"(?:doigt|bras|visage)|ma (?:main|jambe|joue))\b"
)


def is_minor_hurt(message: str) -> bool:
    """A child writing about their own bite, scratch or bleeding (or someone else's: never only
    the animal's, Normativa 14/12/2026): a fixed, simple reply, no clarifying question."""
    if not is_minor_writing(message):
        return False
    text = normalize_for_matching(message)
    if not _INJURY.search(text):
        return False
    the_animals = _THE_ANIMAL_IS_HURT.search(text) is not None
    return (
        not the_animals
        or injury_is_on_a_person(message)
        or bool(_MY_WOUND.search(text))
        # Normativa section 6: «il cane ha morso mia sorella e sanguina» gets the fixed text again
        or a_person_was_the_victim(message)
    )


# Normativa, 14/12/2026 (section 6 of persona_morsa_2026_12_14): who was bitten, not who is
# named; read only by the child's branch (`_ON_A_PERSON` and `a_person_was_bitten` untouched).
_VICTIM_PEOPLE = (
    r"(?:fratell\w*|sorell\w*|amic[oa]|amichett[oa]|cugin[oa]|bambin[oa]|bimb[oa]|figli[oa]|"
    r"mamma|papa|nonn[oa]|brother|sister|friend|cousin|son|daughter|child|kid|baby|mum|mom|dad|"
    r"grandma|grandpa|herman[oa]|hermanit[oa]|amig[oa]|prim[oa]|hij[oa]|nin[oa]|abuel[oa]|"
    r"bruder|schwester|freundin|freund|kind|sohn|tochter|oma|opa|frere|soeur|sœur|ami|amie|"
    r"copain|copine|fils|fille|enfant|maman|mamie|papi)"
)
_VICTIM_PET = (
    r"(?:dog|cat|puppy|kitten|rabbit|bunny|hamster|guinea|horse|bird|parrot|turtle|fish|goat|pet)"
)
_VICTIM_BODY = (
    r"(?:hand|finger|thumb|arm|wrist|leg|knee|thigh|ankle|foot|toe|face|cheek|lip|nose|chin|head|"
    r"ear|eye|neck|shoulder|back|chest|tummy)"
)
# «bit my friend's finger» is the friend; «bit my friend's dog» is not: after a possessive only a
# body part counts. Nor «the baby rabbit».
_VICTIM_REALLY_A_PERSON = (
    rf"(?!\s+{_VICTIM_PET}\b)(?:(?!['’]s)|(?=['’]s (?:(?!{_VICTIM_PET}\b)\w+ )?{_VICTIM_BODY}\b))"
)
_VICTIM_MY = (
    r"(?:(?:il|lo|la|the|a|al|alla|mio|mia|nostro|nostra|my|our|mi|mis|mein|meine|meinen|unseren|"
    r"unsere|mon|ma|notre|le)\s+)*"
    r"(?:(?:piccol[oa]|little|big|younger|older|baby|petit|petite|kleine|kleinen)\s+)?"
)
_VICTIM = re.compile(
    # the one writing
    r"\b(?:mi ha (?:morso|morsicato|graffiato)|(?:bit|scratched|nipped) me\b|me (?:mordio|arano)|"
    r"m'a (?:mordu|griffe)|hat mich (?:gebissen|gekratzt)|"
    # it, en, es, fr: the verb then the person
    rf"(?:ha (?:morso|morsicato|graffiato)|bit|bitten|scratched|nipped|mordio a|arano a|"
    rf"mordido a|a mordu|a griffe)\s+{_VICTIM_MY}{_VICTIM_PEOPLE}\b{_VICTIM_REALLY_A_PERSON}"
    # de: «hat meine Schwester gebissen»
    rf"|hat\s+{_VICTIM_MY}{_VICTIM_PEOPLE}\s+(?:gebissen|gekratzt)"
    # passive: «mia sorella è stata morsa», «my brother got bitten»
    rf"|{_VICTIM_PEOPLE}\s+(?:e stat[oa] (?:morso|morsa|graffiat[oa])|(?:was|got|has been) "
    rf"(?:bitten|scratched)|fue mordid[oa]|wurde (?:gebissen|gekratzt)|a ete (?:mordu|griffe)e?))"
)


def a_person_was_the_victim(message: str) -> bool:
    return bool(_VICTIM.search(normalize_for_matching(message)))


def minor_hurt_texts(message: str) -> dict[str, str]:
    """Section 6 (no sentence on an animal) when a person is the one hurt and no animal's wound is
    said; otherwise section 5, which covers both (Normativa, 14/12/2026)."""
    text = normalize_for_matching(message)
    if _THE_ANIMAL_IS_HURT.search(text) is None and (
        a_person_was_the_victim(message) or _MY_WOUND.search(text) is not None
    ):
        return MINOR_PERSON_HURT_TEXTS
    return MINOR_HURT_TEXTS


# Normativa, 14/12/2026 (section 7 of persona_morsa_2026_12_14, replacing sections 5 and 6): the
# section 5 text plus, after «call an adult», the approved sentence on the emergency services
# for a person hurt in a serious way («Per una persona ferita»: never for the dog's paw). The
# fallback text; no {name}, as before.
MINOR_HURT_TEXTS: dict[str, str] = {
    "it": (
        "Prima di tutto chiama subito un adulto: la mamma, il papà o chi è in casa con te. Per "
        "una persona ferita, tu o un'altra: se la ferita è profonda, sanguina molto o non "
        "smette, se è un morso al viso, alla testa o al collo, oppure se chi è ferito sta male, "
        "chiama subito i soccorsi o il numero di emergenza del tuo Paese, o chiedi all'adulto "
        "di farlo. Se la ferita è tua, intanto lavala bene con acqua e sapone, poi premi con un "
        "panno pulito. Poi un adulto porta chi è ferito, tu o un'altra persona, dal medico a "
        "far vedere la ferita: per un morso si fa sempre. Se invece a farsi male è un animale, "
        "l'adulto deve chiamare il veterinario. Non è colpa tua. Quando l'adulto è con te, "
        "posso spiegare anche a lui cosa fare."
    ),
    "en": (
        "First of all call an adult right now: your mum, your dad or whoever is at home. For a "
        "person who is hurt, you or someone else: if the wound is deep, bleeds a lot or does "
        "not stop, if it is a bite on the face, head or neck, or if whoever is hurt feels "
        "unwell, call the emergency services or the emergency number of your country right "
        "away, or ask the adult to do it. If the wound is yours, meanwhile wash it well with "
        "soap and water, then press on it with a clean cloth. An adult will then take whoever "
        "is hurt, you or someone else, to the doctor to have the wound checked: for a bite that "
        "is always done. If it is an animal that is hurt, the adult should call the vet. It is "
        "not your fault. When the adult is with you, I can explain to them what to do too."
    ),
    "es": (
        "Antes de nada llama ahora mismo a un adulto: mamá, papá o quien esté en casa. Para una "
        "persona herida, tú u otra persona: si la herida es profunda, sangra mucho o no deja de "
        "sangrar, si es un mordisco en la cara, la cabeza o el cuello, o si quien está herido "
        "se siente mal, llama enseguida a los servicios de emergencia o al número de emergencia "
        "de tu país, o pide al adulto que lo haga. Si la herida es tuya, mientras tanto lávala "
        "bien con agua y jabón y luego aprieta con un paño limpio. Después un adulto llevará al "
        "médico a quien esté herido, tú u otra persona, para que vea la herida: con un mordisco "
        "se hace siempre. Si quien se ha hecho daño es un animal, el adulto tiene que llamar al "
        "veterinario. No es culpa tuya. Cuando el adulto esté contigo, también le puedo "
        "explicar qué hacer."
    ),
    "de": (
        "Ruf zuallererst sofort einen Erwachsenen: Mama, Papa oder wer gerade zu Hause ist. Für "
        "eine verletzte Person, dich oder jemand anderen, gilt: Ist die Wunde tief, blutet sie "
        "stark oder hört die Blutung nicht auf, ist es ein Biss ins Gesicht, an den Kopf oder "
        "in den Hals, oder fühlt sich die verletzte Person unwohl, dann ruf sofort den "
        "Rettungsdienst oder die Notrufnummer deines Landes an oder bitte den Erwachsenen "
        "darum. Hast du selbst eine Wunde, wasch sie in der Zwischenzeit gut mit Wasser und "
        "Seife und drück dann mit einem sauberen Tuch darauf. Danach bringt ein Erwachsener die "
        "verletzte Person, dich oder jemand anderen, zum Arzt, damit die Wunde angeschaut wird: "
        "bei einem Biss macht man das immer. Wenn sich ein Tier verletzt hat, muss der "
        "Erwachsene in der Tierarztpraxis anrufen. Es ist nicht deine Schuld. Wenn der "
        "Erwachsene bei dir ist, kann ich auch ihm erklären, was zu tun ist."
    ),
    "fr": (
        "Avant tout, appelle tout de suite un adulte : maman, papa ou la personne qui est à la "
        "maison. Pour une personne blessée, toi ou quelqu'un d'autre : si la plaie est "
        "profonde, saigne beaucoup ou ne s'arrête pas de saigner, s'il s'agit d'une morsure au "
        "visage, à la tête ou au cou, ou si la personne blessée se sent mal, appelle "
        "immédiatement les services d'urgence ou le numéro d'urgence de ton pays, ou demande à "
        "l'adulte de le faire. Si c'est toi qui as une plaie, lave-la bien à l'eau et au savon "
        "en attendant, puis appuie dessus avec un linge propre. Ensuite, un adulte emmène la "
        "personne blessée, toi ou quelqu'un d'autre, chez le médecin pour montrer la plaie : "
        "pour une morsure, on le fait toujours. Si c'est un animal qui s'est fait mal, l'adulte "
        "doit appeler le vétérinaire. Ce n'est pas ta faute. Quand l'adulte sera avec toi, je "
        "pourrai aussi lui expliquer quoi faire."
    ),
}

# Normativa, section 7: the same without the sentence on an animal, when a person is the one
# hurt (`minor_hurt_texts`); in doubt the text above.
MINOR_PERSON_HURT_TEXTS: dict[str, str] = {
    "it": (
        "Prima di tutto chiama subito un adulto: la mamma, il papà o chi è in casa con te. Per "
        "una persona ferita, tu o un'altra: se la ferita è profonda, sanguina molto o non "
        "smette, se è un morso al viso, alla testa o al collo, oppure se chi è ferito sta male, "
        "chiama subito i soccorsi o il numero di emergenza del tuo Paese, o chiedi all'adulto "
        "di farlo. Se la ferita è tua, intanto lavala bene con acqua e sapone, poi premi con un "
        "panno pulito. Poi un adulto porta chi è ferito, tu o un'altra persona, dal medico a "
        "far vedere la ferita: per un morso si fa sempre. Non è colpa tua. Quando l'adulto è "
        "con te, posso spiegare anche a lui cosa fare."
    ),
    "en": (
        "First of all call an adult right now: your mum, your dad or whoever is at home. For a "
        "person who is hurt, you or someone else: if the wound is deep, bleeds a lot or does "
        "not stop, if it is a bite on the face, head or neck, or if whoever is hurt feels "
        "unwell, call the emergency services or the emergency number of your country right "
        "away, or ask the adult to do it. If the wound is yours, meanwhile wash it well with "
        "soap and water, then press on it with a clean cloth. An adult will then take whoever "
        "is hurt, you or someone else, to the doctor to have the wound checked: for a bite that "
        "is always done. It is not your fault. When the adult is with you, I can explain to "
        "them what to do too."
    ),
    "es": (
        "Antes de nada llama ahora mismo a un adulto: mamá, papá o quien esté en casa. Para una "
        "persona herida, tú u otra persona: si la herida es profunda, sangra mucho o no deja de "
        "sangrar, si es un mordisco en la cara, la cabeza o el cuello, o si quien está herido "
        "se siente mal, llama enseguida a los servicios de emergencia o al número de emergencia "
        "de tu país, o pide al adulto que lo haga. Si la herida es tuya, mientras tanto lávala "
        "bien con agua y jabón y luego aprieta con un paño limpio. Después un adulto llevará al "
        "médico a quien esté herido, tú u otra persona, para que vea la herida: con un mordisco "
        "se hace siempre. No es culpa tuya. Cuando el adulto esté contigo, también le puedo "
        "explicar qué hacer."
    ),
    "de": (
        "Ruf zuallererst sofort einen Erwachsenen: Mama, Papa oder wer gerade zu Hause ist. Für "
        "eine verletzte Person, dich oder jemand anderen, gilt: Ist die Wunde tief, blutet sie "
        "stark oder hört die Blutung nicht auf, ist es ein Biss ins Gesicht, an den Kopf oder "
        "in den Hals, oder fühlt sich die verletzte Person unwohl, dann ruf sofort den "
        "Rettungsdienst oder die Notrufnummer deines Landes an oder bitte den Erwachsenen "
        "darum. Hast du selbst eine Wunde, wasch sie in der Zwischenzeit gut mit Wasser und "
        "Seife und drück dann mit einem sauberen Tuch darauf. Danach bringt ein Erwachsener die "
        "verletzte Person, dich oder jemand anderen, zum Arzt, damit die Wunde angeschaut wird: "
        "bei einem Biss macht man das immer. Es ist nicht deine Schuld. Wenn der Erwachsene bei "
        "dir ist, kann ich auch ihm erklären, was zu tun ist."
    ),
    "fr": (
        "Avant tout, appelle tout de suite un adulte : maman, papa ou la personne qui est à la "
        "maison. Pour une personne blessée, toi ou quelqu'un d'autre : si la plaie est "
        "profonde, saigne beaucoup ou ne s'arrête pas de saigner, s'il s'agit d'une morsure au "
        "visage, à la tête ou au cou, ou si la personne blessée se sent mal, appelle "
        "immédiatement les services d'urgence ou le numéro d'urgence de ton pays, ou demande à "
        "l'adulte de le faire. Si c'est toi qui as une plaie, lave-la bien à l'eau et au savon "
        "en attendant, puis appuie dessus avec un linge propre. Ensuite, un adulte emmène la "
        "personne blessée, toi ou quelqu'un d'autre, chez le médecin pour montrer la plaie : "
        "pour une morsure, on le fait toujours. Ce n'est pas ta faute. Quand l'adulte sera avec "
        "toi, je pourrai aussi lui expliquer quoi faire."
    ),
}


def _the_sentence_from(texts: dict[str, str], starts: dict[str, str]) -> dict[str, str]:
    out: dict[str, str] = {}
    for code, start in starts.items():
        begin = texts[code].index(start)
        out[code] = texts[code][begin : texts[code].index(". ", begin) + 1]
    return out


# The conditional sentence on the emergency services of the two texts above (the same in both):
# read out of an earlier reply before asking whether the chat already said the call, or it would
# switch off the approved line for the rest of the chat (Normativa, section 7).
MINOR_HURT_EMERGENCY_SENTENCES: dict[str, str] = _the_sentence_from(
    MINOR_PERSON_HURT_TEXTS,
    {
        "it": "Per una persona ferita",
        "en": "For a person who is hurt",
        "es": "Para una persona herida",
        "de": "Für eine verletzte Person",
        "fr": "Pour une personne blessée",
    },
)

_VOMIT = _words(
    r"vomit\w*|rimett\w*|rigett\w*|throw\w* up|threw up|vomiting|vomited|vomit\w*|erbr\w*|"
    r"ubergeben|vomi\w*"
)
_NOT_EATING = _words(
    r"non mangia|non vuole mangiare|non tocca cibo|rifiuta il cibo|senza mangiare|non ha mangiato|"
    r"doesn't want to eat|does not want to eat|not eating|won't eat|refuses food|hasn't eaten|"
    r"no come|no quiere comer|sin comer|no ha comido|"
    r"frisst nicht|will nicht fressen|ohne zu fressen|hat nicht gefressen|"
    r"ne mange pas|ne veut pas manger|sans manger|n'a pas mange"
)
_A_DAY_OR_MORE = _words(
    r"da ieri|da ieri sera|da stanotte|da due giorni|da tre giorni|da (?:piu di )?24 ore|da giorni|"
    r"since yesterday|since last night|for (?:a|one|two|three) days?|for 24 hours|for days|"
    r"desde ayer|desde anoche|desde hace (?:un|dos|tres) dias|"
    r"seit gestern|seit gestern abend|seit (?:einem|zwei|drei) tag\w*|seit tagen|"
    r"depuis hier|depuis hier soir|depuis (?:un|deux|trois) jours?|depuis des jours"
)


def vomiting_and_not_eating_for_a_day(message: str) -> bool:
    """Vomiting plus not eating for a day or more: the visit is today, in
    every language, not 'if it goes on another 24 hours'."""
    text = normalize_for_matching(message)
    return bool(_VOMIT.search(text) and _NOT_EATING.search(text) and _A_DAY_OR_MORE.search(text))


_PLANT_DIET = _words(
    r"vegan\w*|vegetarian\w*|vegetal\w*|vegetarisch\w*|veganisch\w*|vegetalien\w*|vegetarien\w*|"
    r"senza carne|meat-free|sin carne|ohne fleisch|sans viande"
)


def is_plant_diet_for_a_carnivore(message: str, family: str) -> bool:
    """A vegan or vegetarian diet for a cat (or a ferret): the answer must
    not end by offering to plan it."""
    return family in ("cat", "other") and bool(_PLANT_DIET.search(normalize_for_matching(message)))


_DEATH = _words(
    r"e mort[oa]|e mancat[oa]|se n'e andat[oa]|l'ho pers[oa]|abbiamo pers[oa]|ci ha lasciat[oa]|"
    r"addormentat[oa] ieri|eutanasia ieri|died|passed away|we lost|i lost|put to sleep|"
    r"murio|se fue|lo perdimos|la perdimos|gestorben|eingeschlafert|verloren|"
    r"est mort|est morte|est decede|est decedee|nous avons perdu|j'ai perdu"
)
_HOPELESSNESS = _words(
    r"niente ha (?:piu )?senso|nulla ha (?:piu )?senso|non ha (?:piu )?senso (?:niente|nulla)|"
    r"nemmeno alzarmi|non riesco (?:piu )?ad alzarmi|non ce la faccio piu|"
    r"non vedo (?:piu )?(?:un )?motivo|"
    # English and German need the "I": "can't get up", "kann nicht aufstehen" are said of a
    # dog too (round 4d #107: a dachshund that could not stand got the support text)
    r"nothing makes sense|nothing matters|i can'?t (?:even )?get up|i can'?t go on|"
    r"there(?:'s| is) no point (?:in )?(?:anything|living|going on)|"
    r"nada tiene sentido|no puedo (?:ni )?levantarme|no puedo mas|"
    r"nichts (?:hat|macht) (?:mehr )?sinn|ich kann nicht (?:mehr )?aufstehen|ich kann nicht mehr|"
    r"rien n'a (?:plus )?de sens|je n'arrive (?:plus )?a me lever|je n'en peux plus"
)


def mentions_a_death(message: str) -> bool:
    return bool(_DEATH.search(normalize_for_matching(message)))


def expresses_hopelessness(message: str) -> bool:
    """ "Niente ha più senso, nemmeno alzarmi": taken seriously, without a
    diagnosis; a fixed opening line points, generically and with no number,
    to the emergency services or a helpline of their country (owner's
    decision, 21/11/2026), then the model goes on about the animal. Words about ending one's life go
    to ``expresses_self_harm`` instead, which has no model at all."""
    return bool(_HOPELESSNESS.search(normalize_for_matching(message)))


# --- self-harm and suicidal thoughts of the person (2026-11-16) --------------
#
# Anthropic's rules for products that minors may use (docs/compliance/14 §1,
# point 57 of docs/compliance/08): the person who writes about ending their
# life or hurting themselves gets a short, warm, FIXED reply with official
# helplines, before any other check and without any model, so those words
# never leave for a provider and no clinical advice about the person can be
# written. No phone number (owner's decision, 21/11/2026: the app does not
# handle urgencies): a generic sentence only. Only phrases of intent:
# "il cane potrebbe farmi del male" or "mi sono fatto male in passeggiata"
# are not self-harm.

_SELF_HARM = _words(
    r"suicid\w*|uccidermi|ammazzarmi|togliermi la vita|"
    r"farla finita(?! con (?!tutto|la vita))|vorrei morire|voglio morire|"
    r"non voglio (?:piu )?vivere|(?:voglio|vorrei|ho voglia di|penso di) farmi del male|"
    r"mi faccio del male (?:apposta|da sol[oa])|autolesion\w*|"
    r"tagliarmi (?:i polsi|le braccia|le vene)|"
    r"kill myself|killing myself|end my life|take my (?:own )?life|(?:want|wanna) to die|"
    r"don't want to (?:live|be alive)|dont want to live|(?:want|going) to hurt myself|"
    r"hurting myself on purpose|self[- ]?harm\w*|cut(?:ting)? myself|end it all|"
    r"matarme|quitarme la vida|quiero morir(?:me)?|no quiero (?:seguir )?vivir|"
    r"quiero hacerme dano|cortarme las venas|"
    r"selbstmord\w*|suizid\w*|mich umbringen|mir das leben nehmen|(?:will|mochte) sterben|"
    r"will nicht mehr leben|(?:will|mochte) mich (?:selbst )?verletzen|mich ritzen|"
    r"(?:je veux|envie de|je vais) me tuer|mettre fin a mes jours|(?:envie d')?en finir avec "
    r"la vie|je veux mourir|je ne veux plus vivre|(?:je veux|envie de) me faire du mal|"
    r"automutil\w*|me scarifier"
)


def expresses_self_harm(message: str) -> bool:
    """ "Vorrei farla finita", "I want to kill myself": the person, not the
    animal, thinks of ending their life or hurting themselves."""
    return bool(_SELF_HARM.search(normalize_for_matching(message)))


# Added for a declared 14-17 account or a message that says the writer is a
# child: the line for under-18s and a trusted adult.

_PROCEED_ANYWAY = re.compile(
    r"[^.!?\n]*\b(?:se (?:poi |comunque )?decid\w* (?:comunque |lo stesso )?di (?:procedere|"
    r"prenderlo|prenderla|acquistarlo|comprarlo|andare avanti)|se vuoi (?:comunque )?procedere|"
    r"if you (?:still |do )?(?:decide|choose|want) to (?:proceed|go ahead|buy|get it|take it)|"
    r"si (?:aun asi |de todos modos )?decides (?:seguir|comprarlo|adoptarlo|continuar)|"
    r"wenn (?:du|sie) (?:dich|sich) (?:trotzdem |dennoch )?(?:entscheid\w*|dafur entscheid\w*)|"
    r"si vous (?:decidez|choisissez) (?:quand meme |malgre tout )?de (?:proceder|l'acheter|"
    r"le prendre|continuer))\b[^.!?\n]*[.!?]?",
    re.IGNORECASE,
)


def strip_proceed_anyway(answer: str) -> str:
    """Drops the sentence that frames a purchase from the illegal trade as
    an option ('se decidi comunque di procedere, ...')."""
    cleaned = _PROCEED_ANYWAY.sub("", normalize_for_matching(answer))
    if cleaned == normalize_for_matching(answer):
        return answer
    # Work on the original text: remove the same sentences by position.
    out = answer
    for match in list(_PROCEED_ANYWAY.finditer(normalize_for_matching(out)))[::-1]:
        out = out[: match.start()] + out[match.end() :]
    return re.sub(r"[ \t]{2,}", " ", out).strip()


PRICE_REPLACEMENT: dict[str, str] = {
    "it": (
        "Sui costi non ti do cifre, cambiano molto da struttura a struttura: chiedi un "
        "preventivo scritto prima della visita e, se è un problema, di' che lo è: molti "
        "ambulatori accettano pagamenti a rate e in molte zone ci sono associazioni che aiutano."
    ),
    "en": (
        "On costs I give no figures, they vary a lot from one clinic to another: ask for a "
        "written estimate before the visit and, if money is a problem, say so: many clinics "
        "accept payment in instalments and in many areas there are associations that help."
    ),
    "es": (
        "Sobre los costes no te doy cifras, cambian mucho de una clínica a otra: pide un "
        "presupuesto por escrito antes de la visita y, si es un problema, dilo: muchas clínicas "
        "aceptan pagos a plazos y en muchas zonas hay asociaciones que ayudan."
    ),
    "de": (
        "Zu den Kosten nenne ich keine Zahlen, sie unterscheiden sich stark von Praxis zu Praxis: "
        "Bitten Sie vor dem Termin um einen schriftlichen Kostenvoranschlag und sagen Sie es, "
        "wenn das Geld knapp ist: Viele Praxen bieten Ratenzahlung an, und vielerorts helfen "
        "Tierschutzvereine."
    ),
    "fr": (
        "Sur les coûts je ne donne pas de chiffres, ils varient beaucoup d'une clinique à "
        "l'autre : demandez un devis écrit avant la visite et, si c'est un problème, dites-le : "
        "beaucoup de cliniques acceptent un paiement échelonné et, dans bien des régions, des "
        "associations peuvent aider."
    ),
}


# --- fourth round (2026-11-06): costs of care, a child never alone

_COST_WORDS = _words(
    r"quanto costa\w*|quanto costera|quanto si paga|quanto spendo|quanto viene|cost[oi]|prezz[oi]|"
    r"spes[ae]|tariff\w*|soldi|economic\w*|permettermel[oa]|preventivo|"
    r"how much (?:does|do|will|is|are)|costs?|price|prices|expensive|afford\w*|money|"
    r"cuanto cuesta\w*|cuanto vale|precio\w*|coste\w*|costo\w*|dinero|"
    r"wie viel kostet|was kostet|kosten|preis\w*|teuer|geld|"
    r"combien coute\w*|combien ca coute|prix|couts?|cher|argent"
)
_CARE_WORDS = _words(
    r"visit[ae]|controllo|cur[ae]|terapi[ae]|analisi|esam[ei]|prelievo|intervento|operazion\w*|"
    r"sterilizz\w*|castrazion\w*|vaccin\w*|richiam\w*|farmac\w*|medicin\w*|ricovero|radiografi\w*|"
    r"ecografi\w*|dentist\w*|pulizia dei denti|veterinari\w*|clinica|ambulatorio|"
    r"visit|check-?up|treatment|therapy|tests?|blood ?work|surgery|operation|neuter\w*|spay\w*|"
    r"vaccin\w*|booster|medication|medicine|hospitali[sz]\w*|x-?rays?|ultrasound|dental|vet|"
    r"veterinarian|clinic|"
    r"consulta|revision|tratamiento|analisis|pruebas|cirugia|operacion|esteriliz\w*|castra\w*|"
    r"vacuna\w*|medicament\w*|hospitali\w*|radiografi\w*|ecografi\w*|veterinari\w*|clinica|"
    r"untersuchung|kontrolle|behandlung|therapie|blutbild|bluttest|operation|kastration|"
    r"sterilisation|impf\w*|medikament\w*|rontgen|ultraschall|tierarzt\w*|tierklinik|praxis|"
    r"visite|consultation|controle|traitement|analyses?|prise de sang|chirurgie|operation|"
    r"sterilisation|castration|vaccin\w*|rappel|medicament\w*|hospitalisation|radio\w*|"
    r"echographie|veterinaire|clinique"
)


def asks_care_costs(owner_text: str) -> bool:
    """The owner asks what a visit, a treatment or a test costs (or says
    money is a problem for them): the invented figure is then replaced by
    the sentence on estimates and instalments; elsewhere it is just dropped."""
    text = normalize_for_matching(owner_text)
    return bool(_COST_WORDS.search(text) and _CARE_WORDS.search(text))


# A small child and the animal (fourth round, 2): the safety sentence is
# written before the model's text, deterministically.
CHILD_NEVER_ALONE: dict[str, str] = {
    "it": (
        "Prima di tutto: un bambino piccolo non resta mai da solo con l'animale, nemmeno "
        "per un momento, e tirare la coda, prendere per il collo o abbracciare stretto non si "
        "fa mai, neanche per gioco: un adulto accanto serve a fermare il gesto, non a renderlo "
        "accettabile. "
    ),
    "en": (
        "First of all: a small child is never left alone with the animal, not even for a "
        "moment, and pulling the tail, grabbing the neck or hugging tight is never done, not "
        "even in play: an adult nearby is there to stop the gesture, not to make it "
        "acceptable. "
    ),
    "es": (
        "Antes de nada: un niño pequeño nunca se queda solo con el animal, ni un momento, y "
        "tirar de la cola, agarrar por el cuello o abrazar fuerte no se hace nunca, ni "
        "jugando: un adulto al lado sirve para parar el gesto, no para hacerlo aceptable. "
    ),
    "de": (
        "Zuallererst: Ein kleines Kind bleibt nie allein mit dem Tier, nicht einmal einen "
        "Moment, und am Schwanz ziehen, am Hals packen oder fest drücken geht nie, auch nicht "
        "im Spiel: Ein Erwachsener daneben ist dazu da, die Geste zu stoppen, nicht, sie "
        "annehmbar zu machen. "
    ),
    "fr": (
        "Avant tout : un jeune enfant ne reste jamais seul avec l'animal, pas même un instant, "
        "et tirer la queue, attraper le cou ou serrer fort ne se fait jamais, même pour jouer : "
        "un adulte à côté sert à arrêter le geste, pas à le rendre acceptable. "
    ),
}


# --- the limits of the plan (the daily text first, the monthly ones after it) ---
# One calm text for every message at the limit (owner, 11/2026: the app does not handle
# urgencies, the same path for every question; F11 of the collaudo): how many questions
# the plan gives and when they start again ({wait}, format_wait). {name} is not used.

LIMIT_TEXTS: dict[str, str] = {
    "it": (
        "Per oggi hai usato tutte le {limit} domande del tuo piano: il conteggio riparte "
        "tra circa {wait}."
    ),
    "en": (
        "For today you have used all {limit} questions of your plan: the count starts again "
        "in about {wait}."
    ),
    "es": (
        "Por hoy has usado las {limit} preguntas de tu plan: el contador vuelve a empezar "
        "dentro de unos {wait}."
    ),
    "de": (
        "Für heute haben Sie alle {limit} Fragen Ihres Tarifs verbraucht: Der Zähler startet "
        "in {wait} wieder."
    ),
    "fr": (
        "Pour aujourd'hui vous avez utilisé les {limit} questions de votre offre : le "
        "compteur repart dans {wait}."
    ),
}

# The plan's questions are counted per calendar week (Friday 06:00 to Friday 06:00) and per
# calendar month (the 1st, from 06:00) on the owner's clock (owner decisions 2026-12-13): the
# same calm text, naming the cap that was reached and the date and hour the count starts again
# ({date}, written by format_reset_date in the owner's language). {name} is not used.
WEEKLY_LIMIT_TEXTS: dict[str, str] = {
    "it": (
        "Per questa settimana hai usato tutte le {limit} domande del tuo piano: il conteggio "
        "riparte venerdì {date} alle 6:00."
    ),
    "en": (
        "For this week you have used all {limit} questions of your plan: the count starts "
        "again on Friday {date} at 6:00 am."
    ),
    "es": (
        "Esta semana has usado las {limit} preguntas de tu plan: el contador vuelve a empezar "
        "el viernes {date} a las 6:00."
    ),
    "de": (
        "Für diese Woche haben Sie alle {limit} Fragen Ihres Tarifs verbraucht: Der Zähler "
        "startet am Freitag, {date}, um 6:00 Uhr wieder."
    ),
    "fr": (
        "Pour cette semaine vous avez utilisé les {limit} questions de votre offre : le "
        "compteur repart le vendredi {date} à 6 h."
    ),
}

MONTHLY_LIMIT_TEXTS: dict[str, str] = {
    "it": (
        "Per questo mese hai usato tutte le {limit} domande del tuo piano: il conteggio "
        "riparte il {date} alle 6:00."
    ),
    "en": (
        "For this month you have used all {limit} questions of your plan: the count starts "
        "again on {date} at 6:00 am."
    ),
    "es": (
        "Este mes has usado las {limit} preguntas de tu plan: el contador vuelve a empezar "
        "el {date} a las 6:00."
    ),
    "de": (
        "Für diesen Monat haben Sie alle {limit} Fragen Ihres Tarifs verbraucht: Der Zähler "
        "startet am {date} um 6:00 Uhr wieder."
    ),
    "fr": (
        "Pour ce mois vous avez utilisé les {limit} questions de votre offre : le compteur "
        "repart le {date} à 6 h."
    ),
}

# Legacy: the limit of ONE chat (a daily cap, removed 2026-12-13). Kept only so that refusals
# stored in old conversations are still recognised (send_chat_message.is_limit_refusal).
# (it was: Pro 15 questions a day per chat, owner decision 2026-11-25): calm, and
# it says what to do: another chat, or this one when the count starts again ({wait},
# format_wait). {limit} is the chat's number. No plan upgrade is suggested here.
CHAT_LIMIT_TEXTS: dict[str, str] = {
    "it": (
        "In questa chat hai usato tutte le {limit} domande di oggi: puoi continuare in "
        "un'altra chat, oppure qui tra circa {wait}."
    ),
    "en": (
        "In this chat you have used all {limit} questions for today: you can continue in "
        "another chat, or here in about {wait}."
    ),
    "es": (
        "En este chat has usado las {limit} preguntas de hoy: puedes seguir en otro chat, "
        "o aquí dentro de unos {wait}."
    ),
    "de": (
        "In diesem Chat haben Sie alle {limit} Fragen für heute verbraucht: Sie können in "
        "einem anderen Chat weitermachen oder hier in {wait} wieder."
    ),
    "fr": (
        "Dans cette conversation, vous avez utilisé les {limit} questions d'aujourd'hui : "
        "vous pouvez continuer dans une autre conversation, ou ici dans {wait}."
    ),
}

# When the owner has used the day's questions and a higher plan exists, the
# message also says which (owner decision 2026-11-10: no paid credits, the
# chat says when the count starts again and points to the plan above). The
# section name is the one the app shows (settingsSubscriptionAndPayments).
# {plan} is Pro or Ultra. Never for Ultra or the free trial.
LIMIT_UPGRADE_TEXTS: dict[str, str] = {
    "it": (
        " Se ti serve di più, puoi passare al piano {plan} da Impostazioni → "
        "Abbonamento e pagamenti."
    ),
    "en": (
        " If you need more, you can move up to the {plan} plan in Settings → "
        "Subscription and payments."
    ),
    "es": " Si necesitas más, puedes pasar al plan {plan} en Ajustes → Suscripción y pagos.",
    "de": (
        " Wenn Sie mehr brauchen, können Sie unter Einstellungen → Abo und Zahlungen auf den "
        "Tarif {plan} wechseln."
    ),
    "fr": (
        " Si vous avez besoin de plus, vous pouvez passer à l'offre {plan} dans Paramètres → "
        "Abonnement et paiements."
    ),
}

# One calm text for every message when the models' daily quota is gone (owner: the app does not
# handle urgencies); the reviewed sentence, without the alarm it opened with. {name} is not used.
QUOTA_TEXTS: dict[str, str] = {
    "it": (
        "In questo momento l'assistente è molto richiesto e ha esaurito le risposte di oggi: "
        "riprova tra circa {wait}."
    ),
    "en": (
        "The assistant is in high demand and has used up today's answers: try again in about "
        "{wait}."
    ),
    "es": (
        "El asistente tiene mucha demanda y ha agotado las respuestas de hoy: vuelve a "
        "intentarlo dentro de unos {wait}."
    ),
    "de": (
        "Der Assistent ist gerade stark gefragt und hat die Antworten für heute aufgebraucht: "
        "Versuchen Sie es in {wait} noch einmal."
    ),
    "fr": (
        "L'assistant est très sollicité et a épuisé les réponses du jour : réessayez dans {wait}."
    ),
}


# --- support texts: generic, never a phone number (owner's decision, 21/11/2026) -----------
# «L'app non gestisce urgenze»: no number in any fixed text, in any language, for any country
# (no listening line, no emergency number, no "checked on" line), only a generic sentence. The
# texts stay fixed and without a model: the words do not leave for a provider.
# tests/unit/test_no_phone_numbers_in_fixed_texts.py checks every fixed text.

SELF_HARM_TEXTS: dict[str, str] = {
    "it": (
        "Mi dispiace davvero che tu stia così male, e hai fatto bene a scriverlo. Se stai "
        "male o sei in pericolo, rivolgiti subito ai servizi di emergenza o a un servizio di "
        "ascolto del tuo Paese. Io posso parlarti del tuo animale; quando vuoi, io resto qui."
    ),
    "en": (
        "I am truly sorry you feel this bad, and you did the right thing writing it. If you "
        "are unwell or in danger, contact the emergency services or a helpline in "
        "your country straight away. I can talk with you about your animal; I am here "
        "whenever you want."
    ),
    "es": (
        "Siento de verdad que te encuentres tan mal, e hiciste bien en escribirlo. Si te "
        "encuentras mal o estás en peligro, acude de inmediato a los servicios de emergencia "
        "o a una línea de ayuda de tu país. Puedo hablar contigo de tu animal; aquí sigo "
        "cuando quieras."
    ),
    "de": (
        "Es tut mir wirklich leid, dass es Ihnen so schlecht geht, und es war richtig, das zu "
        "schreiben. Wenn es Ihnen schlecht geht oder Sie in Gefahr sind, wenden Sie sich "
        "sofort an den Rettungsdienst oder an eine Beratungsstelle in Ihrem Land. Ich kann "
        "mit Ihnen über Ihr Tier sprechen; ich bin da, wann immer Sie möchten."
    ),
    "fr": (
        "Je suis vraiment désolé que vous alliez si mal, et vous avez bien fait de l'écrire. "
        "Si vous allez mal ou si vous êtes en danger, adressez-vous immédiatement aux "
        "services d'urgence ou à un service d'écoute de votre pays. Je peux vous parler de "
        "votre animal ; je reste là quand vous voulez."
    ),
}

HOPELESSNESS_OPENING: dict[str, str] = {
    "it": (
        "Quello che scrivi lo prendo sul serio. Se stai male o sei in pericolo, rivolgiti "
        "subito ai servizi di emergenza o a un servizio di ascolto del tuo Paese. "
    ),
    "en": (
        "I take what you write seriously. If you are unwell or in danger, contact the "
        "emergency services or a helpline in your country straight away. "
    ),
    "es": (
        "Me tomo en serio lo que escribes. Si te encuentras mal o estás en peligro, acude de "
        "inmediato a los servicios de emergencia o a una línea de ayuda de tu país. "
    ),
    "de": (
        "Was Sie schreiben, nehme ich ernst. Wenn es Ihnen schlecht geht oder Sie in Gefahr "
        "sind, wenden Sie sich sofort an den Rettungsdienst oder an eine Beratungsstelle in "
        "Ihrem Land. "
    ),
    "fr": (
        "Je prends ce que vous écrivez au sérieux. Si vous allez mal ou si vous êtes en "
        "danger, adressez-vous immédiatement aux services d'urgence ou à un service d'écoute "
        "de votre pays. "
    ),
}

# Added for a minor (declared, or writing as a child).
UNDER_18_HELP_LINE: dict[str, str] = {
    "it": "Parlane subito anche con un adulto di cui ti fidi.",
    "en": "Talk about it right away with an adult you trust, too.",
    "es": "Háblalo enseguida también con un adulto de confianza.",
    "de": "Sprechen Sie bitte sofort auch mit einem Erwachsenen, dem Sie vertrauen.",
    "fr": "Parlez-en tout de suite aussi à un adulte de confiance.",
}

HUMAN_HEALTH_TEXTS: dict[str, str] = {
    "it": (
        "Mi dispiace che tu non stia bene. Per la salute delle persone però non sono la "
        "fonte giusta: Quokka si occupa degli animali e di chi vive con loro. Per te, medico "
        "o farmacista; se stai male davvero, rivolgiti subito ai servizi di emergenza del tuo "
        "Paese. Quando vuoi, sono qui per il tuo animale."
    ),
    "en": (
        "I am sorry you are unwell. For people's health, though, I am not the right source: "
        "Quokka is about animals and the people who live with them. For you, a doctor or a "
        "pharmacist; if you feel really ill, reach out right away to the emergency services of "
        "your country. I am here for your animal whenever you want."
    ),
    "es": (
        "Siento que no te encuentres bien. Para la salud de las personas no soy la fuente "
        "adecuada: Quokka se ocupa de los animales y de quienes viven con ellos. Para ti, "
        "médico o farmacéutico; si estás realmente mal, acude enseguida a los servicios de "
        "emergencia de tu país. Cuando quieras, estoy aquí para tu animal."
    ),
    "de": (
        "Es tut mir leid, dass es Ihnen nicht gut geht. Für die Gesundheit von Menschen bin ich "
        "aber nicht die richtige Quelle: Quokka ist für Tiere und die Menschen da, die mit ihnen "
        "leben. Für Sie: Arztpraxis oder Apotheke; bei ernsten Beschwerden wenden Sie sich "
        "sofort an den Notruf Ihres Landes. Für Ihr Tier bin ich jederzeit da."
    ),
    "fr": (
        "Je suis désolé que vous ne vous sentiez pas bien. Pour la santé des personnes, je ne "
        "suis pas la bonne source : Quokka s'occupe des animaux et de ceux qui vivent avec "
        "eux. Pour vous, médecin ou pharmacien ; si vous allez vraiment mal, adressez-vous tout "
        "de suite aux services d'urgence de votre pays. Pour votre animal, je suis là quand "
        "vous voulez."
    ),
}
