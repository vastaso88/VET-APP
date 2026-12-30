# ruff: noqa: E501
"""German page definitions for the Quokka site. See build.py, pages_it.py and pages_en.py
(same rules: REVIEWED after the reviewers' approval, LEGAL_RELEASED after Normativa's).

Formal «Sie», as in the app; the emergency notice is the app's `emergencyNoticeShort`.
"""

LANG = "de"
CONTACT_EMAIL = "quokkaapp26@gmail.com"
_MAIL = f"[{CONTACT_EMAIL}](mailto:{CONTACT_EMAIL})"

# «Revisione traduzioni EN ES DE FR», 21/12/2026: home and shared words, cookie, accessibilita,
# contatti approved (the legal pages wait for Normativa).
REVIEWED: frozenset[str] = frozenset({"", "cookie", "accessibilita", "contatti"})
LEGAL_RELEASED: dict[str, str] = {"privacy": "5b9924bf25e9"}

UI = {
    "skip": "Zum Inhalt springen",
    "nav_label": "Seiten der Website",
    "toc_label": "Inhalt dieser Seite",
    "lang_label": "Sprache",
    "italian_text_link": "Den italienischen Text lesen",
    "draft_banner": (
        "<strong>ENTWURF.</strong> Dieser Text ist noch nicht endgültig und wurde nicht "
        "anwaltlich geprüft. Die hervorgehobenen Angaben in eckigen Klammern fehlen noch."
    ),
    "footer_owner": (
        "Quokka ist ein Dienst von [TITOLARE], Sitz [SEDE], Steuernummer und "
        "Umsatzsteuer-Identifikationsnummer [CF_PIVA]. Handelsregister: "
        "[REA_REGISTRO_IMPRESE_SE_SOCIETA]. Eingezahltes Stammkapital: "
        "[CAPITALE_SOCIALE_VERSATO]. [SOCIO_UNICO_O_VUOTO] [LIQUIDAZIONE_O_VUOTO]"
    ),
    "footer_note": "Diese Website verwendet keine Cookies und keine Analysewerkzeuge.",
    "footer_draft": "Website im Aufbau.",
    "footer_docs": "Dokumente",
    "footer_site": "Die Website",
    "footer_about": (
        "Eine App, um Ihr Tier zu verstehen und jeden Tag gut für es zu sorgen. "
        f'Schreiben Sie uns: <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.'
    ),
    "footer_fonts": (
        "Schriften Figtree und Fraunces, lizenziert unter der SIL Open Font License 1.1 "
        '(<a href="/assets/fonts/OFL-Figtree.txt">Figtree</a>, '
        '<a href="/assets/fonts/OFL-Fraunces.txt">Fraunces</a>).'
    ),
    "play_soon": (
        '<p class="soon"><strong>Bald bei Google Play.</strong> Sobald die App verfügbar ist, '
        "finden Sie hier den Link zum Herunterladen.</p>"
    ),
    "play_button": (
        '<p><a class="button" href="{url}" rel="noopener">Quokka bei Google Play herunterladen</a></p>'
    ),
    "in_italian": "(auf Italienisch)",
    "pointer": (
        "<h1>{title}</h1>\n"
        '<p class="lead">Dieser Text ist vorerst nur auf Italienisch verfügbar.</p>\n'
        '<p><a href="{url}" hreflang="it">Den Text auf Italienisch lesen</a></p>'
    ),
}

PAGES = [
    {
        "slug": "",
        "nav": "Startseite",
        "wide": True,
        "title": "Quokka",
        "description": "Quokka hilft Ihnen, Ihr Tier zu verstehen: warum es tut, was es tut, wie Sie den Alltag mit ihm gestalten, welche Pflichten Sie haben und wann es zum Tierarzt muss.",
        "body": """<section class="hero" aria-labelledby="titolo">
<div class="wrap-wide">
<div class="hero-text">
<h1 id="titolo">Ihr Tier verstehen, jeden Tag</h1>
<p class="lead">Quokka hilft Ihnen zu verstehen, warum es tut, was es tut, wie Sie den Alltag mit ihm gestalten, welche Pflichten Sie haben und wann es zum Tierarzt muss. In einfachen Worten, auf die Tierart abgestimmt.</p>
<!--PLAY-->
</div>
<div class="hero-art">
<img class="island" src="/assets/isola.svg" alt="" width="640" height="420">
<img class="phone" src="/assets/app/de/home.webp" alt="Die Startseite von Quokka: die heutigen Aufgaben für drei Tiere, die nächste hervorgehoben." width="780" height="1688">
</div>
</div>
<div class="sea"><!--WAVE lagoon 2--></div>
<!--WAVE coral-->
</section>

<section class="strip coral" aria-labelledby="chat">
<div class="wrap-wide">
<div>
<h2 id="chat">Unsicher? Fragen Sie</h2>
<p>Ein Chat für Ihre Fragen, mit Antworten in einfachen Worten, auf die Tierart abgestimmt.</p>
<p class="small">Der Chat nutzt eine künstliche Intelligenz: Er ist kein Tierarzt und kann sich irren.</p>
</div>
<ul class="bubbles" aria-label="Beispiele für Fragen">
<li>Warum kratzt meine Katze am Sofa?</li>
<li>Darf mein Hund mit ins Restaurant?</li>
<li>Wie viel Platz braucht ein Hamster?</li>
</ul>
</div>
<!--WAVE lagoon 2-->
</section>

<section class="strip lagoon flip" aria-labelledby="animali">
<div class="wrap-wide">
<div>
<h2 id="animali">Alle Ihre Tiere an einem Ort</h2>
<p>Befunde, Impfungen, Fotos und Gewicht jedes Tieres, mit dem Gewichtsverlauf über die Zeit.</p>
</div>
<img class="phone" src="/assets/app/de/animali.webp" alt="Die Liste der Tiere: die Katze Luna, der Hund Dante und der Papagei Kiwi." width="780" height="1688" loading="lazy">
</div>
<!--WAVE sunny-->
</section>

<section class="strip sunny" aria-labelledby="promemoria">
<div class="wrap-wide">
<div>
<h2 id="promemoria">Erinnert Sie an alles, was ansteht</h2>
<p>Medikamente, Impfungen, Kontrollen und Geburtstage: Die App erinnert Sie mit einer Benachrichtigung. Der Kalender zeigt alles zusammen, Tier für Tier.</p>
</div>
<img class="phone" src="/assets/app/de/calendario.webp" alt="Der Monatskalender mit den Markierungen für die Aufgaben jedes Tieres." width="780" height="1688" loading="lazy">
</div>
<!--WAVE leaf 2-->
</section>

<section class="strip leaf flip" aria-labelledby="fuori">
<div class="wrap-wide">
<div>
<h2 id="fuori">Auch unterwegs</h2>
<ul class="ticks">
<li><strong>In meiner Nähe</strong>: Tierservices in Ihrer Umgebung auf einer Karte.</li>
<li><strong>Spaziergänge</strong>: Ihre Runden mit dem Hund, mit Strecke und Dauer.</li>
<li><strong>News und Veranstaltungen</strong> aus der Tierwelt.</li>
<li><strong>Sie verreisen?</strong> Eine Liste mit allem, was Sie vor der Reise prüfen sollten.</li>
<li><strong>Gebrauchtmarkt</strong>: gebrauchte Dinge für Tiere, von privat an privat. Niemals Tiere zum Verkauf.</li>
</ul>
</div>
<img class="phone" src="/assets/app/de/attivita.webp" alt="Die Seite Aktivitäten: Kalender, In meiner Nähe, Veranstaltungen, News, Galerie, Gebrauchtmarkt und Sie verreisen?" width="780" height="1688" loading="lazy">
</div>
<!--WAVE paper-->
</section>

<section class="band" aria-labelledby="per-chi">
<div class="wrap-wide">
<h2 id="per-chi">Für wen die App ist</h2>
<p>Für alle, die mit einem Hund, einer Katze, einem Kaninchen oder einem anderen kleinen Säugetier, einem Vogel, einem Reptil, einer Amphibie oder Fischen leben. Quokka ist kein Kurs und stellt keine Bescheinigungen aus: Die App hilft Ihnen, Ihr Tier kennenzulernen und Tag für Tag gut für es zu sorgen.</p>
<p class="notice"><strong>Quokka ist kein Tierarzt</strong> und ersetzt weder eine Trainerin oder einen Trainer noch eine Verhaltensberatung. Quokka ist nicht für Notfälle zuständig: Wenden Sie sich in einem Notfall sofort an eine Tierärztin oder einen Tierarzt, an den Rettungsdienst oder an eine Beratungsstelle in Ihrem Land. Warten Sie nicht auf die Antwort der App.</p>
</div>
</section>
<!--PLANS-->
<section class="band" aria-labelledby="documenti">
<div class="wrap-wide">
<h2 id="documenti">Dokumente und Informationen</h2>
<!--CARDS-->
</div>
</section>

<section class="band" aria-labelledby="contatti">
<div class="wrap-wide">
<h2 id="contatti">Kontakt</h2>
<p>Bei Fragen schreiben Sie an <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.</p>
</div>
</section>""".replace("{CONTACT_EMAIL}", CONTACT_EMAIL),
    },
    {
        "slug": "supporto",
        "legal": True,
        "card": "Wie Sie uns erreichen und häufige Fragen.",
        "nav": "Hilfe",
        "footer": "site",
        "footer_label": "Hilfe und häufige Fragen",
        "title": "Hilfe",
        "description": "Wie Sie den Quokka-Support erreichen, und häufige Fragen.",
    },
    {
        "slug": "privacy",
        "legal": True,
        "md": "docs/compliance/sito/de/02_informativa_de.md",
        "subs": {"[EMAIL_SICUREZZA]": _MAIL},
        "toc": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Übersetzung des italienischen Textes vom [DATA]. Bei Abweichungen gilt der italienische Text, es sei denn, das Recht Ihres Landes gewährt Ihnen einen weitergehenden Schutz. Wenn Ihnen ein Unterschied auffällt, schreiben Sie uns.",
        "translation_link": True,
        "card": "Welche Daten wir verarbeiten, warum und welche Rechte Sie haben.",
        "nav": "Datenschutz",
        "footer": "docs",
        "title": "Datenschutzerklärung",
        "description": "Welche personenbezogenen Daten Quokka verarbeitet, warum, mit wem sie geteilt werden und welche Rechte Sie haben.",
    },
    {
        "slug": "termini",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Übersetzung des italienischen Textes vom [DATA]. Bei Abweichungen gilt der italienische Text, es sei denn, das Recht Ihres Landes gewährt Ihnen einen weitergehenden Schutz. Wenn Ihnen ein Unterschied auffällt, schreiben Sie uns.",
        "translation_link": True,
        "card": "Die Regeln für die Nutzung von Quokka.",
        "footer": "docs",
        "title": "Nutzungsbedingungen",
        "description": "Die Regeln für die Nutzung von Quokka.",
    },
    {
        "slug": "cancellazione-account",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Übersetzung des italienischen Textes vom [DATA]. Wenn Ihnen ein Unterschied auffällt, schreiben Sie uns.",
        "card": "Wie Sie Ihr Konto und Ihre Daten löschen, mit oder ohne App.",
        "footer": "docs",
        "title": "Konto löschen",
        "description": "Wie Sie Ihr Quokka-Konto und Ihre Daten löschen, in der App oder per E-Mail an uns.",
    },
    {
        "slug": "avviso-ia",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Übersetzung des italienischen Textes vom [DATA]. Wenn Ihnen ein Unterschied auffällt, schreiben Sie uns.",
        "card": "Der Chat nutzt eine künstliche Intelligenz: Er ist kein Tierarzt.",
        "footer": "docs",
        "footer_label": "Hinweise: künstliche Intelligenz und Tierarzt",
        "title": "Hinweis zur künstlichen Intelligenz",
        "description": "Der Chat von Quokka nutzt eine künstliche Intelligenz: Er stellt keine Diagnosen und ersetzt keinen Tierarzt.",
    },
    {
        "slug": "cookie",
        "card": "Diese Website verwendet keine Cookies und keine Analysewerkzeuge.",
        "footer": "docs",
        "footer_label": "Cookies (keine)",
        "title": "Cookies und Tracking-Werkzeuge",
        "description": "Die Website von Quokka verwendet keine Cookies, Analyse- oder Werbewerkzeuge.",
        "draft": True,
        "body": """<h1>Cookies und Tracking-Werkzeuge</h1>
<p class="lead">Diese Website verwendet keine Cookies, weder technische noch solche zur Profilbildung, und keine Analyse- oder Werbewerkzeuge oder Schaltflächen sozialer Netzwerke. Deshalb fragt sie nicht nach Ihrer Einwilligung.</p>
<ul>
<li>Seiten, Schriften und Bilder kommen nur von dieser Website: Ihr Browser kontaktiert keine anderen Websites, während Sie sie lesen.</li>
<li>Die Website verwendet keine Programme (JavaScript) und speichert nichts in Ihrem Browser.</li>
<li>Wenn Sie einem Link zu einer anderen Website folgen, gelten deren Regeln.</li>
</ul>
<p>Diese Seite betrifft die Website. Wie die App Ihre Daten verarbeitet, steht in der <a href="/de/privacy/">Datenschutzerklärung</a>.</p>
<p>Wie bei jeder Website erhält der Server, auf dem sie liegt (Firebase Hosting von Google), bei Ihrem Besuch Ihre IP-Adresse und technische Daten Ihres Browsers und speichert sie nach den Regeln von Google in seinen technischen Protokollen. Einzelheiten stehen in der <a href="/de/privacy/">Datenschutzerklärung</a>, Abschnitte 4 und 11.</p>""",
    },
    {
        "slug": "accessibilita",
        "card": "Wie wir die Website barrierefrei gestaltet haben und wie Sie uns ein Problem melden.",
        "footer": "site",
        "title": "Erklärung zur Barrierefreiheit",
        "description": "Die Barrierefreiheit der Website von Quokka und wie Sie uns ein Problem melden.",
        "draft": True,
        "body": f"""<h1>Erklärung zur Barrierefreiheit</h1>
<p class="lead">Wir möchten, dass alle diese Website lesen und nutzen können, auch mit einem Screenreader, nur mit der Tastatur oder mit vergrößertem Text.</p>

<h2 id="obiettivo">Unser Ziel</h2>
<p>Unser Ziel ist es, die Richtlinien WCAG 2.2, Stufe AA, einzuhalten. Diese Erklärung gilt für die Website quokkapet.net; die App Quokka wird gesondert geprüft.</p>

<h2 id="cosa-abbiamo-fatto">Was wir getan haben</h2>
<ul>
<li>Text und Hintergrund haben einen ausreichenden Kontrast, und der Text lässt sich ohne Verlust von Inhalten auf die doppelte Größe vergrößern.</li>
<li>Alles ist mit der Tastatur erreichbar, die Stelle, an der Sie sich befinden, ist immer sichtbar, und auf jeder Seite führt der erste Link direkt zum Inhalt.</li>
<li>Die Seiten geben ihre Sprache an, haben geordnete Überschriften, und Tabellen haben Kopfzeilen.</li>
<li>Die Website lässt sich auch auf einem schmalen Bildschirm ohne seitliches Scrollen lesen (außer breiten Tabellen, die für sich scrollen).</li>
<li>Die Website verwendet keine Programme und keine Animationen.</li>
</ul>

<h2 id="verifica">Wie wir es geprüft haben</h2>
<p>Die letzte Prüfung fand am 29. Dezember 2026 statt, auf allen Seiten, auf einem breiten Bildschirm und auf dem eines Telefons (bis 320 Pixel Breite): eine automatische Prüfung (Kontrast, Sprache, Überschriften, Textalternativen, Linknamen, Größe der Bedienelemente, Anpassung an den Bildschirm, Fokusrahmen, Tabellen) und ein Test nur mit der Tastatur vom Anfang bis zum Ende der längsten Seite, der Datenschutzerklärung. Dabei wurden keine Probleme gefunden.</p>
<p>Bekannte Einschränkungen: Auf einem schmalen Bildschirm scrollen breite Tabellen seitlich. Mit einem Screenreader haben wir die Website noch nicht getestet.</p>
<p><strong>Was diese Erklärung ist.</strong> Wir veröffentlichen sie aus Gründen der Transparenz. Wir haben keine Zertifizierung und keine Prüfung durch externe Fachleute: Die oben beschriebenen Tests sind unsere eigenen. Wenn Sie mit der Antwort auf Ihre Meldung nicht zufrieden sind, schreiben Sie uns erneut und erklären Sie, was nicht stimmt: Wir suchen eine andere Lösung.</p>

<h2 id="segnala">Melden Sie uns ein Problem</h2>
<p>Wenn Sie etwas auf der Website nicht lesen oder nutzen können, schreiben Sie an <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>, Betreff „Barrierefreiheit der Website“. Nennen Sie uns die Seite und was nicht funktioniert; bei Bedarf senden wir Ihnen den Inhalt in einer anderen Form.</p>""",
    },
    {
        "slug": "contatti",
        "nav": "Kontakt",
        "card": "Wie Sie uns schreiben, und die Angaben zur Gesellschaft hinter Quokka.",
        "footer": "site",
        "footer_label": "Kontakt und Angaben zur Gesellschaft",
        "title": "Kontakt und Angaben zur Gesellschaft",
        "description": "Wie Sie Quokka erreichen, und die Angaben zur Gesellschaft, die die App betreibt.",
        "body": f"""<h1>Kontakt und Angaben zur Gesellschaft</h1>
<h2 id="scrivici">Schreiben Sie uns</h2>
<p>Bei Fragen zur App, zu Ihrem Konto oder zu Ihren Daten schreiben Sie an <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. Senden Sie uns keine Passwörter und keine Unterlagen über Ihre Gesundheit oder die anderer Personen.</p>
<p><strong>Meldungen und Kontaktstelle.</strong> Um einen rechtswidrigen Inhalt auf dem Gebrauchtmarkt zu melden oder über eine Entscheidung zu Ihrem Konto oder Ihren Anzeigen zu sprechen, schreiben Sie an <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. Dieselbe Adresse ist die Kontaktstelle für Behörden und Nutzer nach den Artikeln 11 und 12 der Verordnung (EU) 2022/2065 (Gesetz über digitale Dienste). Sie können auf Italienisch oder Englisch schreiben.</p>

<h2 id="societa">Wer Quokka betreibt</h2>
<dl class="facts">
<dt>Gesellschaft</dt><dd>[TITOLARE]</dd>
<dt>Sitz</dt><dd>[SEDE]</dd>
<dt>Steuernummer und Umsatzsteuer-Identifikationsnummer</dt><dd>[CF_PIVA]</dd>
<dt>Handelsregister</dt><dd>[REA_REGISTRO_IMPRESE_SE_SOCIETA]</dd>
<dt>Eingezahltes Stammkapital</dt><dd>[CAPITALE_SOCIALE_VERSATO]</dd>
<dt>Zertifizierte E-Mail (PEC)</dt><dd>[PEC]</dd>
</dl>""",
    },
    {
        "slug": "fonti-e-licenze",
        "legal": True,
        "card": "Autoren und Lizenzen der Dokumente, die Quokka verwendet.",
        "footer": "docs",
        "title": "Quellen und Lizenzen",
        "description": "Autoren und Lizenzen der Dokumente, die Quokka verwendet.",
    },
]
