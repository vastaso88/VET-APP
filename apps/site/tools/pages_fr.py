# ruff: noqa: E501
"""French page definitions for the Quokka site. See build.py, pages_it.py and pages_en.py
(same rules: REVIEWED after the reviewers' approval, LEGAL_RELEASED after Normativa's).

Formal «vous», as in the app; the emergency notice is the app's `emergencyNoticeShort`.
"""

LANG = "fr"
CONTACT_EMAIL = "quokkaapp26@gmail.com"
_MAIL = f"[{CONTACT_EMAIL}](mailto:{CONTACT_EMAIL})"

# «Revisione traduzioni EN ES DE FR», 21/12/2026: home and shared words, cookie, accessibilita,
# contatti approved (the legal pages wait for Normativa).
REVIEWED: frozenset[str] = frozenset({"", "cookie", "accessibilita", "contatti"})
LEGAL_RELEASED: dict[str, str] = {"privacy": "5b9924bf25e9"}

UI = {
    "skip": "Aller au contenu",
    "nav_label": "Pages du site",
    "toc_label": "Sommaire de la page",
    "lang_label": "Langue",
    "italian_text_link": "Lire le texte italien",
    "draft_banner": (
        "<strong>BROUILLON.</strong> Ce texte n'est pas encore définitif et n'a pas été relu "
        "par un juriste. Les informations entre crochets, surlignées, restent à compléter."
    ),
    "footer_owner": (
        "Quokka est un service de [TITOLARE], siège social [SEDE], code fiscal et numéro de "
        "TVA [CF_PIVA]. Registre des entreprises : [REA_REGISTRO_IMPRESE_SE_SOCIETA]. "
        "Capital social libéré : [CAPITALE_SOCIALE_VERSATO]. "
        "[SOCIO_UNICO_O_VUOTO] [LIQUIDAZIONE_O_VUOTO]"
    ),
    "footer_note": "Ce site n'utilise ni cookies ni outils d'analyse.",
    "footer_draft": "Site en construction.",
    "footer_docs": "Documents",
    "footer_site": "Le site",
    "footer_about": (
        "Une application pour comprendre votre animal et prendre soin de lui chaque jour. "
        f'Écrivez-nous : <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.'
    ),
    "footer_fonts": (
        "Polices Figtree et Fraunces, sous licence SIL Open Font License 1.1 "
        '(<a href="/assets/fonts/OFL-Figtree.txt">Figtree</a>, '
        '<a href="/assets/fonts/OFL-Fraunces.txt">Fraunces</a>).'
    ),
    "play_soon": (
        '<p class="soon"><strong>Bientôt sur Google Play.</strong> Dès qu\'elle sera '
        "disponible, vous trouverez ici le lien pour la télécharger.</p>"
    ),
    "play_button": (
        '<p><a class="button" href="{url}" rel="noopener">Télécharger Quokka sur Google Play</a></p>'
    ),
    "in_italian": "(en italien)",
    "pointer": (
        "<h1>{title}</h1>\n"
        "<p class=\"lead\">Pour le moment, ce texte n'est disponible qu'en italien.</p>\n"
        '<p><a href="{url}" hreflang="it">Lire le texte en italien</a></p>'
    ),
}

PAGES = [
    {
        "slug": "",
        "nav": "Accueil",
        "wide": True,
        "title": "Quokka",
        "description": "Quokka vous aide à comprendre votre animal : pourquoi il fait ce qu'il fait, comment le gérer au quotidien, vos obligations et quand il a besoin du vétérinaire.",
        "body": """<section class="hero" aria-labelledby="titolo">
<div class="wrap-wide">
<div class="hero-text">
<h1 id="titolo">Comprendre votre animal, chaque jour</h1>
<p class="lead">Quokka vous aide à comprendre pourquoi il fait ce qu'il fait, comment le gérer au quotidien, quelles sont vos obligations et quand il a besoin du vétérinaire. En mots simples, pour l'espèce de votre animal.</p>
<!--PLAY-->
</div>
<div class="hero-art">
<img class="island" src="/assets/isola.svg" alt="" width="640" height="420">
<img class="phone" src="/assets/app/fr/home.webp" alt="L'accueil de Quokka : les tâches du jour de trois animaux, avec la prochaine mise en avant." width="780" height="1688">
</div>
</div>
<div class="sea"><!--WAVE lagoon 2--></div>
<!--WAVE coral-->
</section>

<section class="strip coral" aria-labelledby="chat">
<div class="wrap-wide">
<div>
<h2 id="chat">Un doute ? Demandez</h2>
<p>Une conversation pour vos questions, avec des réponses en mots simples, pensées pour l'espèce de votre animal.</p>
<p class="small">L'assistant utilise une intelligence artificielle : ce n'est pas un vétérinaire et il peut se tromper.</p>
</div>
<ul class="bubbles" aria-label="Exemples de questions">
<li>Pourquoi mon chat griffe-t-il le canapé ?</li>
<li>Mon chien peut-il venir au restaurant ?</li>
<li>De combien d'espace un hamster a-t-il besoin ?</li>
</ul>
</div>
<!--WAVE lagoon 2-->
</section>

<section class="strip lagoon flip" aria-labelledby="animali">
<div class="wrap-wide">
<div>
<h2 id="animali">Tous vos animaux au même endroit</h2>
<p>Comptes rendus, vaccins, photos et poids de chacun, avec l'évolution du poids dans le temps.</p>
</div>
<img class="phone" src="/assets/app/fr/animali.webp" alt="La liste des animaux : Luna, une chatte, Dante, un chien, et Kiwi, un perroquet." width="780" height="1688" loading="lazy">
</div>
<!--WAVE sunny-->
</section>

<section class="strip sunny" aria-labelledby="promemoria">
<div class="wrap-wide">
<div>
<h2 id="promemoria">Un rappel de ce qu'il y a à faire</h2>
<p>Médicaments, vaccins, contrôles et anniversaires : l'application vous les rappelle par une notification. Le calendrier les montre tous ensemble, animal par animal.</p>
</div>
<img class="phone" src="/assets/app/fr/calendario.webp" alt="Le calendrier du mois, avec les repères des tâches de chaque animal." width="780" height="1688" loading="lazy">
</div>
<!--WAVE leaf 2-->
</section>

<section class="strip leaf flip" aria-labelledby="fuori">
<div class="wrap-wide">
<div>
<h2 id="fuori">En dehors de la maison aussi</h2>
<ul class="ticks">
<li><strong>Près de chez moi</strong> : les services pour animaux de votre secteur sur une carte.</li>
<li><strong>Promenades</strong> : vos sorties avec le chien, avec le parcours et la durée.</li>
<li><strong>Actualités et événements</strong> du monde animal.</li>
<li><strong>Vous partez ?</strong> Une liste de choses à vérifier avant le voyage.</li>
<li><strong>Marché de l'occasion</strong> : des objets d'occasion pour animaux, entre particuliers. Jamais d'animaux à vendre.</li>
</ul>
</div>
<img class="phone" src="/assets/app/fr/attivita.webp" alt="La page Activités : Calendrier, Près de chez moi, Événements, Actualités, Galerie, Marché de l'occasion et Vous partez ?" width="780" height="1688" loading="lazy">
</div>
<!--WAVE paper-->
</section>

<section class="band" aria-labelledby="per-chi">
<div class="wrap-wide">
<h2 id="per-chi">Pour qui</h2>
<p>Pour celles et ceux qui vivent avec un chien, un chat, un lapin ou un autre petit mammifère, un oiseau, un reptile, un amphibien ou des poissons. Quokka n'est pas une formation et ne délivre pas d'attestations : l'application vous aide à connaître votre animal et à prendre soin de lui, jour après jour.</p>
<p class="notice"><strong>Quokka n'est pas un vétérinaire</strong> et ne remplace pas un éducateur ni un comportementaliste. Quokka ne gère pas les urgences : en cas d'urgence, adressez-vous immédiatement à un vétérinaire, aux services d'urgence ou à un service d'écoute de votre pays. N'attendez pas la réponse de l'application.</p>
</div>
</section>
<!--PLANS-->
<section class="band" aria-labelledby="documenti">
<div class="wrap-wide">
<h2 id="documenti">Documents et informations</h2>
<!--CARDS-->
</div>
</section>

<section class="band" aria-labelledby="contatti">
<div class="wrap-wide">
<h2 id="contatti">Contact</h2>
<p>Pour toute question, écrivez à <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.</p>
</div>
</section>""".replace("{CONTACT_EMAIL}", CONTACT_EMAIL),
    },
    {
        "slug": "supporto",
        "legal": True,
        "card": "Comment nous contacter et les questions fréquentes.",
        "nav": "Aide",
        "footer": "site",
        "footer_label": "Aide et questions fréquentes",
        "title": "Aide",
        "description": "Comment contacter l'assistance de Quokka et les questions fréquentes.",
    },
    {
        "slug": "privacy",
        "legal": True,
        "md": "docs/compliance/sito/fr/02_informativa_fr.md",
        "subs": {"[EMAIL_SICUREZZA]": _MAIL},
        "toc": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Traduction du texte italien du [DATA]. En cas de différences, le texte italien prévaut, sauf si la loi de votre pays vous accorde une protection plus étendue. Si vous constatez une différence, écrivez-nous.",
        "translation_link": True,
        "card": "Quelles données nous traitons, pourquoi et quels sont vos droits.",
        "nav": "Confidentialité",
        "footer": "docs",
        "title": "Politique de confidentialité",
        "description": "Quelles données personnelles Quokka traite, pourquoi, avec qui elles sont partagées et quels sont vos droits.",
    },
    {
        "slug": "termini",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Traduction du texte italien du [DATA]. En cas de différences, le texte italien prévaut, sauf si la loi de votre pays vous accorde une protection plus étendue. Si vous constatez une différence, écrivez-nous.",
        "translation_link": True,
        "card": "Les règles d'utilisation de Quokka.",
        "footer": "docs",
        "title": "Conditions d'utilisation",
        "description": "Les règles d'utilisation de Quokka.",
    },
    {
        "slug": "cancellazione-account",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Traduction du texte italien du [DATA]. Si vous constatez une différence, écrivez-nous.",
        "card": "Comment supprimer votre compte et vos données, avec ou sans l'application.",
        "footer": "docs",
        "title": "Suppression du compte",
        "description": "Comment supprimer votre compte Quokka et vos données, depuis l'application ou en nous écrivant.",
    },
    {
        "slug": "avviso-ia",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Traduction du texte italien du [DATA]. Si vous constatez une différence, écrivez-nous.",
        "card": "L'assistant utilise une intelligence artificielle : ce n'est pas un vétérinaire.",
        "footer": "docs",
        "footer_label": "Avertissements : intelligence artificielle et vétérinaire",
        "title": "Avis sur l'intelligence artificielle",
        "description": "L'assistant de Quokka utilise une intelligence artificielle : il ne pose pas de diagnostic et ne remplace pas le vétérinaire.",
    },
    {
        "slug": "cookie",
        "card": "Ce site n'utilise ni cookies ni outils d'analyse.",
        "footer": "docs",
        "footer_label": "Cookies (aucun)",
        "title": "Cookies et outils de suivi",
        "description": "Le site de Quokka n'utilise ni cookies, ni outils d'analyse, ni publicité.",
        "draft": True,
        "body": """<h1>Cookies et outils de suivi</h1>
<p class="lead">Ce site n'utilise aucun cookie, ni technique ni de profilage, et aucun outil d'analyse, de publicité ou bouton de réseaux sociaux. C'est pourquoi il ne vous demande aucun consentement.</p>
<ul>
<li>Les pages, les polices et les images proviennent uniquement de ce site : votre navigateur ne contacte aucun autre site pendant que vous le lisez.</li>
<li>Le site n'utilise pas de programmes (JavaScript) et n'enregistre rien dans votre navigateur.</li>
<li>Si vous suivez un lien vers un autre site, ce sont les règles de ce site qui s'appliquent.</li>
</ul>
<p>Cette page concerne le site. La façon dont l'application traite vos données est expliquée dans la <a href="/fr/privacy/">politique de confidentialité</a>.</p>
<p>Comme pour tout site, lorsque vous le consultez, le serveur qui l'héberge (Firebase Hosting, de Google) reçoit votre adresse IP et des données techniques sur votre navigateur, et les enregistre dans ses journaux techniques, selon les règles de Google. Le détail figure dans la <a href="/fr/privacy/">politique de confidentialité</a>, sections 4 et 11.</p>""",
    },
    {
        "slug": "accessibilita",
        "card": "Comment nous avons rendu le site accessible et comment nous signaler un problème.",
        "footer": "site",
        "title": "Déclaration d'accessibilité",
        "description": "L'accessibilité du site de Quokka et comment nous signaler un problème.",
        "draft": True,
        "body": f"""<h1>Déclaration d'accessibilité</h1>
<p class="lead">Nous voulons que chacun puisse lire et utiliser ce site, y compris avec un lecteur d'écran, avec le clavier seul ou avec un texte agrandi.</p>

<h2 id="obiettivo">Notre objectif</h2>
<p>Notre objectif est de respecter les règles WCAG 2.2, niveau AA. Cette déclaration concerne le site quokkapet.net ; l'application Quokka fait l'objet de sa propre vérification.</p>

<h2 id="cosa-abbiamo-fatto">Ce que nous avons fait</h2>
<ul>
<li>Le texte et le fond ont un contraste suffisant, et le texte peut être agrandi jusqu'au double sans perte de contenu.</li>
<li>Tout est accessible au clavier, l'endroit où vous vous trouvez est toujours visible et, sur chaque page, le premier lien mène directement au contenu.</li>
<li>Les pages indiquent leur langue, leurs titres sont dans l'ordre et les tableaux ont des en-têtes.</li>
<li>Le site se lit aussi sur un écran étroit, sans défilement horizontal (sauf les tableaux larges, qui défilent seuls).</li>
<li>Le site n'utilise ni programmes ni animations.</li>
</ul>

<h2 id="verifica">Comment nous l'avons vérifié</h2>
<p>La dernière vérification date du 29 décembre 2026, sur toutes les pages, sur un écran large et sur celui d'un téléphone (jusqu'à 320 pixels de large) : un contrôle automatique (contraste, langue, titres, alternatives textuelles, noms des liens, taille des commandes, adaptation à l'écran, contour de l'élément actif, tableaux) et un essai avec le clavier seul du début à la fin de la page la plus longue, la politique de confidentialité. Il n'a trouvé aucun problème.</p>
<p>Limites connues : sur un écran étroit, les tableaux larges défilent horizontalement. Nous n'avons pas encore testé le site avec un lecteur d'écran.</p>
<p><strong>Ce qu'est cette déclaration.</strong> Nous la publions par souci de transparence. Nous n'avons ni certification ni vérification par un expert externe : les essais décrits ci-dessus sont les nôtres. Si la réponse à votre signalement ne vous satisfait pas, écrivez-nous à nouveau en expliquant ce qui ne va pas : nous chercherons une autre solution.</p>

<h2 id="segnala">Signalez-nous un problème</h2>
<p>Si vous ne parvenez pas à lire ou à utiliser un élément du site, écrivez à <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>, avec l'objet « Accessibilité du site ». Indiquez-nous la page et ce qui ne fonctionne pas ; si nécessaire, nous vous enverrons le contenu sous une autre forme.</p>""",
    },
    {
        "slug": "contatti",
        "nav": "Contact",
        "card": "Comment nous écrire et les informations sur la société qui gère Quokka.",
        "footer": "site",
        "footer_label": "Contact et informations sur la société",
        "title": "Contact et informations sur la société",
        "description": "Comment contacter Quokka et les informations sur la société qui la gère.",
        "body": f"""<h1>Contact et informations sur la société</h1>
<h2 id="scrivici">Écrivez-nous</h2>
<p>Pour toute question sur l'application, votre compte ou vos données, écrivez à <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. Ne nous envoyez ni mots de passe ni documents sur votre santé ou celle d'autres personnes.</p>
<p><strong>Signalements et point de contact.</strong> Pour signaler un contenu illicite sur le marché de l'occasion, ou pour parler d'une décision concernant votre compte ou vos annonces, écrivez à <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. La même adresse est le point de contact pour les autorités et les utilisateurs au sens des articles 11 et 12 du règlement (UE) 2022/2065 (règlement sur les services numériques). Vous pouvez écrire en italien ou en anglais.</p>

<h2 id="societa">Qui gère Quokka</h2>
<dl class="facts">
<dt>Société</dt><dd>[TITOLARE]</dd>
<dt>Siège social</dt><dd>[SEDE]</dd>
<dt>Code fiscal et numéro de TVA</dt><dd>[CF_PIVA]</dd>
<dt>Registre des entreprises</dt><dd>[REA_REGISTRO_IMPRESE_SE_SOCIETA]</dd>
<dt>Capital social libéré</dt><dd>[CAPITALE_SOCIALE_VERSATO]</dd>
<dt>E-mail certifié (PEC)</dt><dd>[PEC]</dd>
</dl>""",
    },
    {
        "slug": "fonti-e-licenze",
        "legal": True,
        "card": "Auteurs et licences des documents utilisés par Quokka.",
        "footer": "docs",
        "title": "Sources et licences",
        "description": "Auteurs et licences des documents utilisés par Quokka.",
    },
]
