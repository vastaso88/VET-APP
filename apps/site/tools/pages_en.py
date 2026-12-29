# ruff: noqa: E501
"""English page definitions for the Quokka site. See build.py and pages_it.py.

Translated from the Italian pages, with the app's own reviewed wording where it exists (the
emergency notice is the app's `emergencyNoticeShort`). Nothing here goes public until the
reviewers of the «Revisione traduzioni EN ES DE FR» session approve it: add the slug to
REVIEWED ("" = the home and the words every page shares).

The legal pages (legal: True) never show a translation of their own until Normativa releases
the English text: LEGAL_RELEASED = {slug: fingerprint of the Italian text it translates}
(build.italian_fingerprint), together with an "md" key or a "body" with the released text.
If the Italian text changes, the fingerprint no longer matches and the page goes back to the
pointer until the translation is realigned. Until then the site shows a short page that leads
to the Italian text. A released page opens with its "translation_note" (Normativa's wording).
"""

LANG = "en"
CONTACT_EMAIL = "quokkaapp26@gmail.com"  # the same as pages_it.CONTACT_EMAIL (a test checks it)
_MAIL = f"[{CONTACT_EMAIL}](mailto:{CONTACT_EMAIL})"

# «Revisione traduzioni EN ES DE FR», 21/12/2026: home and shared words, cookie, accessibilita,
# contatti approved (the legal pages wait for Normativa).
REVIEWED: frozenset[str] = frozenset({"", "cookie", "accessibilita", "contatti"})
LEGAL_RELEASED: dict[str, str] = {"privacy": "5b9924bf25e9"}

UI = {
    "skip": "Skip to content",
    "nav_label": "Site pages",
    "toc_label": "Contents of this page",
    "lang_label": "Language",
    "italian_text_link": "Read the Italian text",
    "draft_banner": (
        "<strong>DRAFT.</strong> This text is not final yet and has not been checked by a "
        "lawyer. The highlighted details in square brackets are still to be filled in."
    ),
    "footer_owner": (
        "Quokka is a service provided by [TITOLARE], registered office [SEDE], tax code and VAT number "
        "[CF_PIVA]. Companies register: [REA_REGISTRO_IMPRESE_SE_SOCIETA]. "
        "Paid-up share capital: [CAPITALE_SOCIALE_VERSATO]. "
        "[SOCIO_UNICO_O_VUOTO] [LIQUIDAZIONE_O_VUOTO]"
    ),
    "footer_note": "This site uses no cookies and no analytics tools.",
    "footer_draft": "Site under construction.",
    "footer_docs": "Documents",
    "footer_site": "This site",
    "footer_about": (
        "An app to understand your animal and take care of it every day. "
        f'Write to us: <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.'
    ),
    "footer_fonts": (
        "Figtree and Fraunces typefaces, under the SIL Open Font License 1.1 "
        '(<a href="/assets/fonts/OFL-Figtree.txt">Figtree</a>, '
        '<a href="/assets/fonts/OFL-Fraunces.txt">Fraunces</a>).'
    ),
    "play_soon": (
        '<p class="soon"><strong>Coming soon to Google Play.</strong> When it is available, '
        "you will find the download link here.</p>"
    ),
    "play_button": (
        '<p><a class="button" href="{url}" rel="noopener">Get Quokka on Google Play</a></p>'
    ),
    # after the label of a link that leads to a page whose text is in Italian only
    "in_italian": "(in Italian)",
    # the page shown for a legal text not yet released in English
    "pointer": (
        "<h1>{title}</h1>\n"
        '<p class="lead">For now this text is available in Italian only.</p>\n'
        '<p><a href="{url}" hreflang="it">Read the text in Italian</a></p>'
    ),
}

PAGES = [
    {
        "slug": "",
        "nav": "Home",
        "wide": True,
        "title": "Quokka",
        "description": "Quokka helps you understand your animal: why it does what it does, how to manage it day by day, your duties and when it needs a vet.",
        "body": """<section class="hero" aria-labelledby="titolo">
<div class="wrap-wide">
<div class="hero-text">
<h1 id="titolo">Understand your animal, every day</h1>
<p class="lead">Quokka helps you understand why it does what it does, how to manage it day by day, what your duties are and when it needs a vet. In plain words, for your animal's species.</p>
<!--PLAY-->
</div>
<div class="hero-art">
<img class="island" src="/assets/isola.svg" alt="" width="640" height="420">
<img class="phone" src="/assets/app/en/home.webp" alt="Quokka's Home page: today's tasks for three animals, with the next one highlighted." width="780" height="1688">
</div>
</div>
<div class="sea"><!--WAVE lagoon 2--></div>
<!--WAVE coral-->
</section>

<section class="strip coral" aria-labelledby="chat">
<div class="wrap-wide">
<div>
<h2 id="chat">Not sure? Ask</h2>
<p>A chat for your questions, with answers in plain words written for your animal's species.</p>
<p class="small">The chat uses artificial intelligence: it is not a vet and it can make mistakes.</p>
</div>
<ul class="bubbles" aria-label="Example questions">
<li>Why does my cat scratch the sofa?</li>
<li>Can my dog come to a restaurant?</li>
<li>How much space does a hamster need?</li>
</ul>
</div>
<!--WAVE lagoon 2-->
</section>

<section class="strip lagoon flip" aria-labelledby="animali">
<div class="wrap-wide">
<div>
<h2 id="animali">All your animals, in one place</h2>
<p>Reports, vaccinations, photos and weight for each one, with the weight trend over time.</p>
</div>
<img class="phone" src="/assets/app/en/animali.webp" alt="The list of animals: Luna, a cat, Dante, a dog, and Kiwi, a parrot." width="780" height="1688" loading="lazy">
</div>
<!--WAVE sunny-->
</section>

<section class="strip sunny" aria-labelledby="promemoria">
<div class="wrap-wide">
<div>
<h2 id="promemoria">It reminds you what to do</h2>
<p>Medicines, vaccinations, check-ups and birthdays: the app reminds you with a notification. The calendar shows them all together, animal by animal.</p>
</div>
<img class="phone" src="/assets/app/en/calendario.webp" alt="The calendar for the month, with a mark for each animal's tasks." width="780" height="1688" loading="lazy">
</div>
<!--WAVE leaf 2-->
</section>

<section class="strip leaf flip" aria-labelledby="fuori">
<div class="wrap-wide">
<div>
<h2 id="fuori">Out and about too</h2>
<ul class="ticks">
<li><strong>Near me</strong>: pet services in your area on a map.</li>
<li><strong>Walks</strong>: your outings with the dog, with route and duration.</li>
<li><strong>News and events</strong> from the animal world.</li>
<li><strong>Going away?</strong> A list of things to check before the trip.</li>
<li><strong>Marketplace</strong>: used items for animals, between private people. Never animals for sale.</li>
</ul>
</div>
<img class="phone" src="/assets/app/en/attivita.webp" alt="The Activities page: Calendar, Near me, Events, News, Gallery, Second-hand marketplace and Going away?" width="780" height="1688" loading="lazy">
</div>
<!--WAVE paper-->
</section>

<section class="band" aria-labelledby="per-chi">
<div class="wrap-wide">
<h2 id="per-chi">Who it is for</h2>
<p>For people who live with a dog, a cat, a rabbit or another small mammal, a bird, a reptile, an amphibian or fish. Quokka is not a course and does not issue certificates: it helps you get to know your animal and take care of it, one day at a time.</p>
<p class="notice"><strong>Quokka is not a vet</strong> and does not replace a trainer or a behaviorist. Quokka does not handle emergencies: in an emergency, contact a vet, the emergency services or a helpline in your country right away. Do not wait for the app's reply.</p>
</div>
</section>
<!--PLANS-->
<section class="band" aria-labelledby="documenti">
<div class="wrap-wide">
<h2 id="documenti">Documents and information</h2>
<!--CARDS-->
</div>
</section>

<section class="band" aria-labelledby="contatti">
<div class="wrap-wide">
<h2 id="contatti">Contact</h2>
<p>For any question, write to <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.</p>
</div>
</section>""".replace("{CONTACT_EMAIL}", CONTACT_EMAIL),
    },
    {
        "slug": "supporto",
        "legal": True,
        "card": "How to contact us and frequently asked questions.",
        "nav": "Help",
        "footer": "site",
        "footer_label": "Help and frequently asked questions",
        "title": "Help",
        "description": "How to contact Quokka support and the frequently asked questions.",
    },
    {
        "slug": "privacy",
        "legal": True,
        "md": "docs/compliance/sito/en/02_informativa_en.md",
        "subs": {"[EMAIL_SICUREZZA]": _MAIL},
        "toc": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Translation of the Italian text of [DATA]. If there are differences, the Italian text prevails, unless the law of your country gives you greater protection. If you find a difference, write to us.",
        "translation_link": True,
        "card": "What data we process, why, and what your rights are.",
        "nav": "Privacy",
        "footer": "docs",
        "title": "Privacy policy",
        "description": "What personal data Quokka processes, why, who it shares it with and what your rights are.",
    },
    {
        "slug": "termini",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Translation of the Italian text of [DATA]. If there are differences, the Italian text prevails, unless the law of your country gives you greater protection. If you find a difference, write to us.",
        "translation_link": True,
        "card": "The rules for using Quokka.",
        "footer": "docs",
        "title": "Terms of service",
        "description": "The rules for using Quokka.",
    },
    {
        "slug": "cancellazione-account",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Translation of the Italian text of [DATA]. If you find a difference, write to us.",
        "card": "How to delete your account and your data, with or without the app.",
        "footer": "docs",
        "title": "Account deletion",
        "description": "How to delete your Quokka account and your data, from the app or by writing to us.",
    },
    {
        "slug": "avviso-ia",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Translation of the Italian text of [DATA]. If you find a difference, write to us.",
        "card": "The chat uses artificial intelligence: it is not a vet.",
        "footer": "docs",
        "footer_label": "Notices: artificial intelligence and vets",
        "title": "Notice on artificial intelligence",
        "description": "Quokka's chat uses artificial intelligence: it does not diagnose and does not replace a vet.",
    },
    {
        "slug": "cookie",
        "card": "This site uses no cookies and no analytics tools.",
        "footer": "docs",
        "footer_label": "Cookies (none)",
        "title": "Cookies and tracking tools",
        "description": "Quokka's website uses no cookies, analytics or advertising tools.",
        "draft": True,
        "body": """<h1>Cookies and tracking tools</h1>
<p class="lead">This site uses no cookies, neither technical nor profiling ones, and no analytics tools, advertising or social network buttons. That is why it does not ask for your consent.</p>
<ul>
<li>Pages, typefaces and images come only from this site: your browser contacts no other site while you read it.</li>
<li>The site runs no programs (JavaScript) and stores nothing in your browser.</li>
<li>If you follow a link to another site, that site's rules apply.</li>
</ul>
<p>This page is about the website. How the app processes your data is explained in the <a href="/en/privacy/">privacy policy</a>.</p>
<p>Like any website, when you visit it the server that hosts it (Firebase Hosting, by Google) receives your IP address and technical data about your browser and records them in its technical logs, under Google's rules. The details are in the <a href="/en/privacy/">privacy policy</a>, sections 4 and 11.</p>""",
    },
    {
        "slug": "accessibilita",
        "card": "How we made the site accessible and how to report a problem.",
        "footer": "site",
        "title": "Accessibility statement",
        "description": "The accessibility of Quokka's website and how to report a problem.",
        "draft": True,
        "body": f"""<h1>Accessibility statement</h1>
<p class="lead">We want everyone to be able to read and use this site, including with a screen reader, with the keyboard alone or with enlarged text.</p>

<h2 id="obiettivo">Our goal</h2>
<p>Our goal is to meet the WCAG 2.2 guidelines, level AA. This statement covers the website quokkapet.net; the Quokka app has its own check.</p>

<h2 id="cosa-abbiamo-fatto">What we did</h2>
<ul>
<li>Text and background have enough contrast, and text can be enlarged up to twice its size without losing content.</li>
<li>Everything can be reached with the keyboard, the place where you are is always visible, and on every page the first link goes straight to the content.</li>
<li>Pages declare their language, have headings in order, and tables have headers.</li>
<li>The site can be read on a narrow screen without scrolling sideways (except wide tables, which scroll on their own).</li>
<li>The site uses no programs and no animations.</li>
</ul>

<h2 id="verifica">How we checked it</h2>
<p>The last check was on 29 December 2026, on every page, on a wide screen and on a phone screen (down to 320 pixels wide): an automatic check (contrast, language, headings, text alternatives, link names, size of controls, fit to the screen, focus outline, tables) and a test with the keyboard alone from the beginning to the end of the longest page, the privacy policy. It found no problems.</p>
<p>Known limits: on a narrow screen, wide tables scroll sideways. We have not yet tested the site with a screen reader.</p>
<p><strong>What this statement is.</strong> We publish it for transparency. We have no certification and no check by an outside expert: the tests described above are our own. If the answer to your report does not satisfy you, write to us again explaining what is wrong: we will look for another solution.</p>

<h2 id="segnala">Report a problem</h2>
<p>If you cannot read or use something on the site, write to <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a> with the subject “Website accessibility”. Tell us which page and what does not work; if needed, we will send you the content in another form.</p>""",
    },
    {
        "slug": "contatti",
        "nav": "Contact",
        "card": "How to write to us and the details of the company that runs Quokka.",
        "footer": "site",
        "footer_label": "Contact and company details",
        "title": "Contact and company details",
        "description": "How to contact Quokka and the details of the company that runs it.",
        "body": f"""<h1>Contact and company details</h1>
<h2 id="scrivici">Write to us</h2>
<p>For questions about the app, your account or your data, write to <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. Do not send us passwords or documents about your own health or anyone else's.</p>
<p><strong>Reports and point of contact.</strong> To report illegal content on the second-hand marketplace, or to discuss a decision about your account or your listings, write to <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. The same address is the point of contact for authorities and users under Articles 11 and 12 of Regulation (EU) 2022/2065 (Digital Services Act). You can write in Italian or English.</p>

<h2 id="societa">Who runs Quokka</h2>
<dl class="facts">
<dt>Company</dt><dd>[TITOLARE]</dd>
<dt>Registered office</dt><dd>[SEDE]</dd>
<dt>Tax code and VAT number</dt><dd>[CF_PIVA]</dd>
<dt>Companies register</dt><dd>[REA_REGISTRO_IMPRESE_SE_SOCIETA]</dd>
<dt>Paid-up share capital</dt><dd>[CAPITALE_SOCIALE_VERSATO]</dd>
<dt>Certified email (PEC)</dt><dd>[PEC]</dd>
</dl>""",
    },
    {
        "slug": "fonti-e-licenze",
        "legal": True,
        "card": "Authors and licenses of the documents Quokka uses.",
        "footer": "docs",
        "title": "Sources and licenses",
        "description": "Authors and licenses of the documents Quokka uses.",
    },
]
