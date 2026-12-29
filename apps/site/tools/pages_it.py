# ruff: noqa: E501
"""Italian page definitions for the Quokka site. See build.py.

The legal texts (privacy, terms, support) are NOT written here: they are read from
docs/compliance/it/, which the legal workstream owns. This file only holds the pages
that are about the site itself (home, account deletion, AI notice) and the layout words.
"""

LANG = "it"

# Project contact address. Used only on the pages written here and on the support page;
# the privacy policy and the terms keep their own [EMAIL_*] placeholders until the owner decides.
CONTACT_EMAIL = "quokkaapp26@gmail.com"
_MAIL = f"[{CONTACT_EMAIL}](mailto:{CONTACT_EMAIL})"

UI = {
    "skip": "Vai al contenuto",
    "nav_label": "Pagine del sito",
    "lang_label": "Lingua",
    "toc_label": "Indice della pagina",
    "draft_banner": (
        "<strong>BOZZA.</strong> Questo testo non è ancora definitivo e non è stato rivisto da un "
        "legale. I dati tra parentesi quadre, evidenziati, sono ancora da compilare."
    ),
    # Company facts the law wants on the site of an S.r.l. (art. 2250 c.c.; VAT number on
    # the home page, art. 35 DPR 633/1972). Values come from QUOKKA_SITE_*, never from here.
    "footer_owner": (
        "Quokka è un servizio di [TITOLARE], sede legale [SEDE], codice fiscale e partita IVA "
        "[CF_PIVA]. Registro delle imprese: [REA_REGISTRO_IMPRESE_SE_SOCIETA]. "
        "Capitale sociale versato: [CAPITALE_SOCIALE_VERSATO]. "
        "[SOCIO_UNICO_O_VUOTO] [LIQUIDAZIONE_O_VUOTO]"
    ),
    "footer_note": "Questo sito non usa cookie né strumenti di analisi.",
    "footer_draft": "Sito in costruzione.",
    "footer_docs": "Documenti",
    "footer_site": "Il sito",
    "footer_about": (
        "Un'app per capire il tuo animale e prendertene cura ogni giorno. "
        f'Scrivici: <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.'
    ),
    # SIL Open Font License 1.1: the licence travels with the fonts (assets/fonts/OFL-*.txt)
    "footer_fonts": (
        "Caratteri Figtree e Fraunces, con licenza SIL Open Font License 1.1 "
        '(<a href="/assets/fonts/OFL-Figtree.txt">Figtree</a>, '
        '<a href="/assets/fonts/OFL-Fraunces.txt">Fraunces</a>).'
    ),
    # Home: shown while PLAY_STORE_URL is empty, then replaced by the button.
    "play_soon": (
        '<p class="soon"><strong>Presto su Google Play.</strong> Quando sarà disponibile, '
        "qui troverai il link per scaricarla.</p>"
    ),
    "play_button": (
        '<p><a class="button" href="{url}" rel="noopener">Scarica Quokka da Google Play</a></p>'
    ),
}

# The plans in short, from the Terms §4 (Normativa's text). Out of the home until the owner
# confirms the plans and Normativa closes §4 (prices, limits «in attesa del codice»): the home
# must stay free of open points, or nothing can be published. Set SHOW_PLANS = True then.
SHOW_PLANS = False
PLANS = """<section class="band" aria-labelledby="piani">
<div class="wrap-wide">
<h2 id="piani">Piani</h2>
<p>Dopo l'iscrizione hai 14 giorni di prova gratuita, senza carta di pagamento. Poi scegli uno dei tre piani, <strong>Plus</strong>, <strong>Pro</strong> e <strong>Ultra</strong>, che si distinguono per i limiti d'uso: per esempio quante domande puoi fare alla chat e quanti animali puoi seguire. Non c'è un piano gratuito. Prezzi e limiti li vedi nell'app prima di scegliere.</p>
</div>
</section>"""

# The app's page on Google Play. Empty until Google approves the listing; when it is set,
# the home shows the download button instead of the "coming soon" line.
PLAY_STORE_URL = ""

_URLS = {"[URL_INFORMATIVA]": "/it/privacy/", "[URL_TERMINI]": "/it/termini/"}

_SUPPORT_SUBS = {
    **_URLS,
    "**[EMAIL_ASSISTENZA]**": _MAIL,
    "[EMAIL_ASSISTENZA]": _MAIL,
    "[EMAIL_PRIVACY]": _MAIL,
    "[EMAIL_SEGNALAZIONI]": _MAIL,
    "[EMAIL_SICUREZZA]": _MAIL,
}

PAGES = [
    {
        "slug": "",
        "nav": "Home",  # the menu shows from two entries: Home counts, so a lone page gets none
        "wide": True,
        "title": "Quokka",
        "description": "Quokka ti aiuta a capire il tuo animale: perché fa quello che fa, come gestirlo ogni giorno, i tuoi doveri e quando serve il veterinario.",
        "body": """<section class="hero" aria-labelledby="titolo">
<div class="wrap-wide">
<div class="hero-text">
<h1 id="titolo">Capire il tuo animale, ogni giorno</h1>
<p class="lead">Quokka ti aiuta a capire perché fa quello che fa, come gestirlo ogni giorno, quali sono i tuoi doveri e quando serve il veterinario. In parole semplici, per la specie del tuo animale.</p>
<!--PLAY-->
</div>
<div class="hero-art">
<img class="island" src="/assets/isola.svg" alt="" width="640" height="420">
<img class="phone" src="/assets/app/it/home.webp" alt="La Home di Quokka: gli impegni di oggi di tre animali, con il prossimo in evidenza." width="780" height="1688">
</div>
</div>
<div class="sea"><!--WAVE lagoon 2--></div>
<!--WAVE coral-->
</section>

<section class="strip coral" aria-labelledby="chat">
<div class="wrap-wide">
<div>
<h2 id="chat">Hai un dubbio? Chiedi</h2>
<p>Una chat per le tue domande, con risposte in parole semplici pensate per la specie del tuo animale.</p>
<p class="small">La chat usa un'intelligenza artificiale: non è un veterinario e può sbagliare.</p>
</div>
<ul class="bubbles" aria-label="Esempi di domande">
<li>Perché il gatto graffia il divano?</li>
<li>Il mio cane può venire al ristorante?</li>
<li>Quanto spazio serve a un criceto?</li>
</ul>
</div>
<!--WAVE lagoon 2-->
</section>

<section class="strip lagoon flip" aria-labelledby="animali">
<div class="wrap-wide">
<div>
<h2 id="animali">Tutti i tuoi animali, in un posto solo</h2>
<p>Referti, vaccini, foto e peso di ognuno, con l'andamento del peso nel tempo.</p>
</div>
<img class="phone" src="/assets/app/it/animali.webp" alt="L'elenco degli animali: Luna, una gatta, Dante, un cane, e Kiwi, un pappagallo." width="780" height="1688" loading="lazy">
</div>
<!--WAVE sunny-->
</section>

<section class="strip sunny" aria-labelledby="promemoria">
<div class="wrap-wide">
<div>
<h2 id="promemoria">Ti ricorda le cose da fare</h2>
<p>Farmaci, vaccini, controlli e compleanni: l'app te li ricorda con una notifica. Il calendario li mostra tutti insieme, animale per animale.</p>
</div>
<img class="phone" src="/assets/app/it/calendario.webp" alt="Il calendario del mese, con i segni degli impegni di ogni animale." width="780" height="1688" loading="lazy">
</div>
<!--WAVE leaf 2-->
</section>

<section class="strip leaf flip" aria-labelledby="fuori">
<div class="wrap-wide">
<div>
<h2 id="fuori">Anche fuori casa</h2>
<ul class="ticks">
<li><strong>Vicino a me</strong>: i servizi per animali della tua zona su una mappa.</li>
<li><strong>Passeggiate</strong>: le uscite con il cane, con percorso e durata.</li>
<li><strong>Notizie ed eventi</strong> dal mondo degli animali.</li>
<li><strong>Stai partendo?</strong> Una lista di cose da controllare prima del viaggio.</li>
<li><strong>Mercatino</strong>: oggetti usati per animali, tra privati. Mai animali in vendita.</li>
</ul>
</div>
<img class="phone" src="/assets/app/it/attivita.webp" alt="La pagina Attività: Calendario, Vicino a me, Eventi, Notizie, Galleria, Mercatino dell'usato e Stai partendo?" width="780" height="1688" loading="lazy">
</div>
<!--WAVE paper-->
</section>

<section class="band" aria-labelledby="per-chi">
<div class="wrap-wide">
<h2 id="per-chi">Per chi è</h2>
<p>Per chi vive con un cane, un gatto, un coniglio o un altro piccolo mammifero, un uccello, un rettile, un anfibio o dei pesci. Quokka non è un corso e non rilascia attestati: ti aiuta a conoscere il tuo animale e a prendertene cura, un giorno alla volta.</p>
<p class="notice"><strong>Quokka non è un veterinario</strong> e non sostituisce un educatore o un comportamentalista. Quokka non gestisce le urgenze: in emergenza rivolgiti subito a un veterinario, ai servizi di emergenza o a un servizio di ascolto del tuo Paese. Non aspettare la risposta dell'app.</p>
</div>
</section>
<!--PLANS-->
<section class="band" aria-labelledby="documenti">
<div class="wrap-wide">
<h2 id="documenti">Documenti e informazioni</h2>
<!--CARDS-->
</div>
</section>

<section class="band" aria-labelledby="contatti">
<div class="wrap-wide">
<h2 id="contatti">Contatti</h2>
<p>Per qualsiasi domanda scrivi a <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.</p>
</div>
</section>""".replace("{CONTACT_EMAIL}", CONTACT_EMAIL),
    },
    {
        "slug": "supporto",
        "legal": True,  # other languages: only with Normativa's go (build.is_pointer)
        "card": "Come contattarci e le domande più frequenti.",
        "nav": "Assistenza",
        "footer": "site",
        "footer_label": "Assistenza e domande frequenti",
        "title": "Assistenza",
        "description": "Come contattare l'assistenza di Quokka e le domande più frequenti.",
        "md": "docs/compliance/it/04_pagina_assistenza_it.md",
        "subs": _SUPPORT_SUBS,
        "toc": False,
        "intro": (
            '<div class="callout"><h2>Tempi di risposta indicativi</h2>'
            "<p>Di solito rispondiamo entro 3–5 giorni lavorativi. È un'indicazione, non una "
            "promessa. Le richieste sui tuoi dati personali (copia, correzione, cancellazione) "
            "hanno comunque i tempi previsti dalla legge, di norma un mese al massimo.</p></div>"
        ),
    },
    {
        "slug": "privacy",
        "legal": True,  # other languages: only with Normativa's go (build.is_pointer)
        "card": "Quali dati trattiamo, perché e quali sono i tuoi diritti.",
        "nav": "Privacy",
        "footer": "docs",
        "title": "Informativa sulla privacy",
        "description": "Quali dati personali tratta Quokka, perché, con chi li condivide e quali sono i tuoi diritti.",
        "md": "docs/compliance/it/02_informativa_privacy_it.md",
        "subs": {**_URLS, "[EMAIL_SICUREZZA]": _MAIL},
        "toc": True,
    },
    {
        "slug": "termini",
        "legal": True,  # other languages: only with Normativa's go (build.is_pointer)
        "card": "Le regole per usare Quokka.",
        "footer": "docs",
        "title": "Termini di servizio",
        "description": "Le regole per usare Quokka.",
        "md": "docs/compliance/it/03_termini_di_servizio_it.md",
        "subs": _URLS,
        "toc": True,
    },
    {
        "slug": "cancellazione-account",
        "legal": True,  # other languages: only with Normativa's go (build.is_pointer)
        "card": "Come eliminare l'account e i tuoi dati, con o senza l'app.",
        "footer": "docs",
        "title": "Cancellazione dell'account",
        "description": "Come eliminare il tuo account Quokka e i tuoi dati, dall'app o scrivendoci.",
        "draft": True,
        "body": f"""<h1>Cancellazione dell'account</h1>
<p class="lead">Questa pagina spiega come eliminare l'account di <strong>Quokka</strong>, l'app di [TITOLARE], e i dati collegati, con o senza l'app. Se lo fai dall'app, per 30 giorni puoi cambiare idea; poi la cancellazione è definitiva.</p>

<h2 id="dall-app">Dall'app (il modo più rapido)</h2>
<ol>
<li>Apri Quokka e accedi.</li>
<li>Vai in <strong>Impostazioni</strong>, sezione <strong>Account</strong>.</li>
<li>Tocca <strong>Elimina account</strong>.</li>
<li>Leggi l'avviso, scrivi la tua password per conferma, spunta la casella «Ho capito…» e tocca <strong>Elimina definitivamente il mio account</strong>.</li>
</ol>
<p>L'account si disattiva subito. Se preferisci che la cancellazione sia immediata, nella stessa pagina, dopo aver scritto la password e spuntato la casella, tocca <strong>Elimina subito, senza possibilità di recupero</strong>.</p>
<p>Prima di eliminare puoi scaricare una copia dei tuoi dati da <strong>Impostazioni → Account → Scarica i miei dati</strong>.</p>

<h2 id="ripensamento">Se cambi idea</h2>
<p>Per 30 giorni dalla richiesta puoi annullare l'eliminazione: apri l'app e accedi con la stessa e-mail. Se non ricordi la password, tocca <strong>Recupera account</strong> nella prima schermata dell'app e reimpostala con il link che ti mandiamo per e-mail. Poi tocca <strong>Annulla l'eliminazione</strong>. Se invece vuoi chiudere subito, tocca <strong>Elimina subito</strong>. Se annulli l'eliminazione, i consensi facoltativi (come quello alle comunicazioni commerciali e quello alla lettura della cartella clinica da parte della chat) tornano a «non dato»: li ridai da Impostazioni, se vuoi.</p>

<h2 id="tempi">Quando cancelliamo i dati</h2>
<ul>
<li>Appena chiedi l'eliminazione dall'app l'account si disattiva: non è più visibile e non lo usiamo.</li>
<li>Dopo 30 giorni cancelliamo l'account e i dati.</li>
</ul>

<h2 id="senza-app">Se non hai più l'app</h2>
<p>Hai due strade.</p>
<ol>
<li><strong>Reinstalla l'app.</strong> Scarica di nuovo Quokka, accedi con la stessa e-mail (se non ricordi la password, reimpostala con il link che ti mandiamo per e-mail) e segui i passi qui sopra.</li>
<li><strong>Scrivici</strong> a <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>, se non riesci ad accedere.
<ul>
<li>Scrivi <strong>dall'indirizzo e-mail con cui ti sei registrato</strong>, con oggetto «Cancellazione account Quokka».</li>
<li>Dicci che vuoi eliminare l'account. Non serve altro.</li>
<li>Non mandarci la password né documenti sulla tua salute.</li>
<li>Per essere sicuri che la richiesta sia tua, potremmo chiederti una conferma rispondendo a quello stesso messaggio.</li>
</ul>
Cancelliamo l'account e ti confermiamo per e-mail, al massimo entro un mese. Per questa strada la cancellazione è subito definitiva: non c'è il periodo di 30 giorni per cambiare idea.</li>
</ol>

<h2 id="cosa-si-cancella">Cosa viene cancellato</h2>
<ul>
<li>I profili dei tuoi animali, le misurazioni, le foto e i video.</li>
<li>Le chat e i loro allegati.</li>
<li>I promemoria e le passeggiate, compresi i percorsi.</li>
<li>I referti e i documenti che hai caricato.</li>
<li>I tuoi consensi, la posizione salvata e l'elenco dei tuoi dispositivi.</li>
<li>Gli annunci che hai pubblicato nel Mercatino e i messaggi delle tue conversazioni (con l'eccezione indicata sotto).</li>
<li>Il profilo: nome, numero di telefono e foto profilo, se li avevi inseriti.</li>
<li>Le credenziali di accesso: e-mail e password.</li>
</ul>

<h2 id="cosa-puo-restare">Cosa può restare, e per quanto tempo</h2>
<ul>
<li><strong>Un registro della cancellazione</strong>: un'impronta non reversibile dell'identificativo dell'account, la data e il motivo, senza nome, e-mail né contenuti. Resta 5 anni, come prova di aver rispettato la tua richiesta.</li>
<li><strong>Una conversazione del Mercatino che è stata segnalata</strong>, se la segnalazione è aperta o è stata accolta: resta, senza i tuoi dati di account, fino a 6 mesi dopo la decisione, perché serve a difendere un diritto. Le conversazioni non segnalate, o la cui segnalazione è stata respinta, si cancellano subito.</li>
<li><strong>I registri delle decisioni del team</strong> sul Mercatino, senza testi e senza dati del tuo account: 24 mesi.</li>
<li><strong>Il registro delle consultazioni del team</strong>: chi del team ha consultato il tuo account, che cosa ha aperto e quando, con un'impronta non reversibile del tuo identificativo, senza e-mail né testi. Resta 24 mesi.</li>
<li>I messaggi che ci scrivi e le nostre risposte scritte a mano (assistenza, richieste sui tuoi dati): 12 mesi dopo l'ultimo messaggio; quelli che chiedono la cancellazione dell'account, 30 giorni dopo la conferma.</li>
<li>Le segnalazioni e i voti che hai dato sui luoghi della mappa si cancellano con l'account. Le correzioni che il team ha già fatto ai luoghi in base a essi possono restare, senza alcun riferimento a te.</li>
<li>I testi che la chat ha già inviato al fornitore di intelligenza artificiale per scriverti le risposte: di norma il fornitore li cancella entro 30 giorni dall'invio; più a lungo solo in casi eccezionali, descritti nell'informativa.</li>
<li>I file dei referti e delle chat di un animale che hai eliminato <strong>prima</strong> di eliminare l'account: una copia può restare nel nostro archivio. Scrivici e la cancelliamo.</li>
<li>Eventuali copie di sicurezza si cancellano entro 30 giorni dalla cancellazione definitiva.</li>
</ul>
<p>Il dettaglio è nell'<a href="/it/privacy/">informativa sulla privacy</a>, sezione «Per quanto tempo conserviamo i dati».</p>""",
    },
    {
        "slug": "avviso-ia",
        "legal": True,  # other languages: only with Normativa's go (build.is_pointer)
        "card": "La chat usa un'intelligenza artificiale: non è un veterinario.",
        "footer": "docs",
        "footer_label": "Avvertenze: intelligenza artificiale e veterinario",
        "title": "Avviso sull'intelligenza artificiale",
        "description": "La chat di Quokka usa un'intelligenza artificiale: non fa diagnosi e non sostituisce il veterinario.",
        "draft": True,
        "body": """<h1>Avviso sull'intelligenza artificiale</h1>
<p class="lead">La chat di Quokka usa un'intelligenza artificiale: non è una persona e non è un veterinario.</p>

<h2 id="cosa-fa">Cosa può fare</h2>
<p>La chat dà informazioni generali: ti aiuta a capire un termine o un esame, a organizzare i dubbi e a preparare le domande da fare al tuo veterinario.</p>

<h2 id="cosa-non-fa">Cosa non fa</h2>
<ul>
<li>Non fa diagnosi.</li>
<li>Non prescrive medicinali e non indica dosaggi di farmaci con obbligo di prescrizione.</li>
<li>Non sostituisce una visita veterinaria.</li>
</ul>

<h2 id="puo-sbagliare">Può sbagliare</h2>
<p>Le risposte possono essere incomplete o sbagliate. Usale come informazione generale e controlla ogni cosa importante con il tuo veterinario. Se una risposta su un tema di salute non ti convince, tocca «Non mi ha aiutato» e scrivi cosa non ti è stato utile: la risposta successiva viene preparata con più attenzione, entro i limiti del tuo piano. Per segnalarci un errore scrivici da Impostazioni → Assistenza → Contattaci.</p>

<h2 id="emergenze">Se il tuo animale sta male</h2>
<div class="callout">
<p><strong>Quokka non gestisce le urgenze: non aspettare la risposta dell'app.</strong> Chiama subito il tuo veterinario o la clinica veterinaria più vicina. Non rimandare una visita per qualcosa che ha detto l'app.</p>
</div>

<h2 id="dati">Che fine fanno le tue domande</h2>
<p>Per rispondere, la chat invia a un fornitore esterno di intelligenza artificiale il testo delle tue domande e alcuni dati del profilo dell'animale (per esempio specie, razza, età e peso). Prima, il sistema toglie in automatico alcuni dati riconoscibili, come e-mail, telefono, numero di microchip e, quando lo riconosce, il tuo nome. Non può riconoscerli tutti: evita di scrivere dati personali tuoi o di altri. Se alleghi un documento PDF a un messaggio, anche il suo testo, ripulito allo stesso modo, viene inviato al fornitore per essere letto; i PDF scansionati senza testo e le foto non vengono letti da nessun fornitore.</p>
<p>La chat legge la cartella clinica di un tuo animale, documenti compresi, solo se lo consenti, animale per animale: in quel caso anche quei dati, ripuliti allo stesso modo, vengono inviati al fornitore. Puoi revocare il consenso quando vuoi. Il dettaglio è nell'<a href="/it/privacy/">informativa sulla privacy</a>, nella sezione «Come usiamo l'intelligenza artificiale».</p>""",
    },
    {
        # The site's own behaviour, in facts. The form, and whether the hosting logs need a
        # word here or in the privacy notice, are Normativa's (open point below).
        "slug": "cookie",
        "card": "Questo sito non usa cookie né strumenti di analisi.",
        "footer": "docs",
        "footer_label": "Cookie (nessuno)",
        "title": "Cookie e strumenti di tracciamento",
        "description": "Il sito di Quokka non usa cookie, strumenti di analisi o pubblicità.",
        "draft": True,
        "body": """<h1>Cookie e strumenti di tracciamento</h1>
<p class="lead">Questo sito non usa cookie, né tecnici né di profilazione, e non usa strumenti di analisi, pubblicità o pulsanti dei social network. Per questo non ti chiede alcun consenso.</p>
<ul>
<li>Le pagine, i caratteri e le immagini arrivano solo da questo sito: il tuo browser non contatta altri siti mentre lo leggi.</li>
<li>Il sito non usa programmi (JavaScript) e non salva nulla nel tuo browser.</li>
<li>Se segui un collegamento verso un altro sito, valgono le regole di quel sito.</li>
</ul>
<p>Questa pagina riguarda il sito. Come l'app tratta i tuoi dati è spiegato nell'<a href="/it/privacy/">informativa sulla privacy</a>.</p>
<p>Come ogni sito, quando lo visiti il server che lo ospita (Firebase Hosting, di Google) riceve il tuo indirizzo IP e i dati tecnici del tuo browser e li registra nei suoi registri tecnici, secondo le regole di Google. Il dettaglio è nell'<a href="/it/privacy/">informativa sulla privacy</a>, sezioni 4 e 11.</p>""",
    },
    {
        "slug": "accessibilita",
        "card": "Come abbiamo reso il sito accessibile e come segnalarci un problema.",
        "footer": "site",
        "title": "Dichiarazione di accessibilità",
        "description": "L'accessibilità del sito di Quokka e come segnalarci un problema.",
        "draft": True,
        "body": f"""<h1>Dichiarazione di accessibilità</h1>
<p class="lead">Vogliamo che questo sito si possa leggere e usare da tutti, anche con un lettore di schermo, con la sola tastiera o con il testo ingrandito.</p>

<h2 id="obiettivo">Il nostro obiettivo</h2>
<p>Il nostro obiettivo è rispettare le linee guida WCAG 2.2, livello AA. Questa dichiarazione riguarda il sito quokkapet.net; l'app Quokka ha una sua verifica.</p>

<h2 id="cosa-abbiamo-fatto">Cosa abbiamo fatto</h2>
<ul>
<li>Testo e sfondo hanno un contrasto sufficiente, e il testo si può ingrandire fino al doppio senza perdere contenuti.</li>
<li>Tutto si raggiunge con la tastiera, con il punto in cui ti trovi sempre visibile, e in ogni pagina il primo collegamento porta direttamente al contenuto.</li>
<li>Le pagine dichiarano la lingua, hanno titoli in ordine e le tabelle hanno le intestazioni.</li>
<li>Il sito si legge anche su uno schermo stretto, senza scorrere di lato (tranne le tabelle larghe, che scorrono da sole).</li>
<li>Il sito non usa programmi né animazioni.</li>
</ul>

<h2 id="verifica">Come lo abbiamo verificato</h2>
<p>L'ultima verifica è del 29 dicembre 2026, su tutte le pagine, con lo schermo largo e con quello di un telefono (fino a 320 pixel di larghezza): un controllo automatico (contrasto, lingua, titoli, testi alternativi, nomi dei collegamenti, dimensione dei comandi, adattamento allo schermo, contorno del punto attivo, tabelle) e una prova con la sola tastiera dall'inizio alla fine della pagina più lunga, l'informativa sulla privacy. Non ha trovato problemi.</p>
<p>Limiti noti: le tabelle larghe, su uno schermo stretto, scorrono di lato. Non abbiamo ancora provato il sito con un lettore di schermo.</p>
<p><strong>Che cos'è questa dichiarazione.</strong> La pubblichiamo per trasparenza. Non abbiamo una certificazione né la verifica di un esperto esterno: le prove descritte sopra sono nostre. Se la risposta a una tua segnalazione non ti soddisfa, scrivici di nuovo spiegando che cosa non va: cerchiamo un'altra soluzione.</p>

<h2 id="segnala">Segnalaci un problema</h2>
<p>Se qualcosa del sito non riesci a leggere o a usare, scrivici a <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>, con oggetto «Accessibilità del sito». Dicci quale pagina e che cosa non funziona; se ci serve, ti mandiamo il contenuto in un'altra forma.</p>""",
    },
    {
        # The company facts the law wants on the site (art. 2250 c.c., art. 35 DPR 633/1972),
        # filled from QUOKKA_SITE_* at publication, never written here.
        "slug": "contatti",
        "nav": "Contatti",
        "card": "Come scriverci e i dati della società che gestisce Quokka.",
        "footer": "site",
        "footer_label": "Contatti e dati della società",
        "title": "Contatti e dati della società",
        "description": "Come contattare Quokka e i dati della società che la gestisce.",
        "body": f"""<h1>Contatti e dati della società</h1>
<h2 id="scrivici">Scrivici</h2>
<p>Per domande sull'app, sul tuo account o sui tuoi dati scrivi a <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. Non mandarci password né documenti sulla salute tua o di altre persone.</p>
<p><strong>Segnalazioni e punto di contatto.</strong> Per segnalare un contenuto illecito del Mercatino, o per parlare di una decisione sul tuo account o sui tuoi annunci, scrivi a <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. Lo stesso indirizzo è il punto di contatto per le autorità e per gli utenti ai sensi degli articoli 11 e 12 del regolamento (UE) 2022/2065 (Digital Services Act). Puoi scrivere in italiano o in inglese.</p>

<h2 id="societa">Chi gestisce Quokka</h2>
<dl class="facts">
<dt>Società</dt><dd>[TITOLARE]</dd>
<dt>Sede legale</dt><dd>[SEDE]</dd>
<dt>Codice fiscale e partita IVA</dt><dd>[CF_PIVA]</dd>
<dt>Registro delle imprese</dt><dd>[REA_REGISTRO_IMPRESE_SE_SOCIETA]</dd>
<dt>Capitale sociale versato</dt><dd>[CAPITALE_SOCIALE_VERSATO]</dd>
<dt>PEC</dt><dd>[PEC]</dd>
</dl>""",
    },
    {
        # Generated from the chat's notes (sources_page.py, docs/compliance/20 §4.5); the app's
        # Settings → Info → «Fonti e licenze» opens this address. No menu entry: a card on the
        # home, which disappears while the page is held back.
        "slug": "fonti-e-licenze",
        "legal": True,  # other languages: only with Normativa's go (build.is_pointer)
        "card": "Autori e licenze dei documenti usati da Quokka.",
        "footer": "docs",
        "title": "Fonti e licenze",
        "description": "Autori e licenze dei documenti usati da Quokka.",
        "draft": True,
        "generated": "sources",
    },
]

NOT_FOUND = {
    "title": "Pagina non trovata",
    "body": """<h1>Pagina non trovata</h1>
<p class="lead">La pagina che cerchi non esiste o è stata spostata.</p>
<p><a href="/it/">Torna alla home</a>.</p>""",
}
