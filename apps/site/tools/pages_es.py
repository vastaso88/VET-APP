# ruff: noqa: E501
"""Spanish page definitions for the Quokka site. See build.py, pages_it.py and pages_en.py
(same rules: REVIEWED after the reviewers' approval, LEGAL_RELEASED after Normativa's).

Informal «tú», as in the app; the emergency notice is the app's `emergencyNoticeShort`.
"""

LANG = "es"
CONTACT_EMAIL = "quokkaapp26@gmail.com"
_MAIL = f"[{CONTACT_EMAIL}](mailto:{CONTACT_EMAIL})"

# «Revisione traduzioni EN ES DE FR», 21/12/2026: home and shared words, cookie, accessibilita,
# contatti approved (the legal pages wait for Normativa).
REVIEWED: frozenset[str] = frozenset({"", "cookie", "accessibilita", "contatti"})
LEGAL_RELEASED: dict[str, str] = {"privacy": "25736b3ba3d7"}

UI = {
    "skip": "Ir al contenido",
    "nav_label": "Páginas del sitio",
    "toc_label": "Índice de la página",
    "lang_label": "Idioma",
    "italian_text_link": "Leer el texto italiano",
    "draft_banner": (
        "<strong>BORRADOR.</strong> Este texto aún no es definitivo y no lo ha revisado un "
        "abogado. Los datos entre corchetes, resaltados, aún están por completar."
    ),
    "footer_owner": (
        "Quokka es un servicio de [TITOLARE], domicilio social [SEDE], código fiscal y número "
        "de IVA [CF_PIVA]. Registro mercantil: [REA_REGISTRO_IMPRESE_SE_SOCIETA]. "
        "Capital social desembolsado: [CAPITALE_SOCIALE_VERSATO]. "
        "[SOCIO_UNICO_O_VUOTO] [LIQUIDAZIONE_O_VUOTO]"
    ),
    "footer_note": "Este sitio no usa cookies ni herramientas de análisis.",
    "footer_draft": "Sitio en construcción.",
    "footer_docs": "Documentos",
    "footer_site": "El sitio",
    "footer_about": (
        "Una aplicación para entender a tu animal y cuidarlo cada día. "
        f'Escríbenos: <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.'
    ),
    "footer_fonts": (
        "Tipografías Figtree y Fraunces, con licencia SIL Open Font License 1.1 "
        '(<a href="/assets/fonts/OFL-Figtree.txt">Figtree</a>, '
        '<a href="/assets/fonts/OFL-Fraunces.txt">Fraunces</a>).'
    ),
    "play_soon": (
        '<p class="soon"><strong>Pronto en Google Play.</strong> Cuando esté disponible, '
        "aquí encontrarás el enlace para descargarla.</p>"
    ),
    "play_button": (
        '<p><a class="button" href="{url}" rel="noopener">Descarga Quokka en Google Play</a></p>'
    ),
    "in_italian": "(en italiano)",
    "pointer": (
        "<h1>{title}</h1>\n"
        '<p class="lead">Por ahora este texto solo está disponible en italiano.</p>\n'
        '<p><a href="{url}" hreflang="it">Leer el texto en italiano</a></p>'
    ),
}

PAGES = [
    {
        "slug": "",
        "nav": "Inicio",
        "wide": True,
        "title": "Quokka",
        "description": "Quokka te ayuda a entender a tu animal: por qué hace lo que hace, cómo manejarlo cada día, tus obligaciones y cuándo necesita al veterinario.",
        "body": """<section class="hero" aria-labelledby="titolo">
<div class="wrap-wide">
<div class="hero-text">
<h1 id="titolo">Entender a tu animal, cada día</h1>
<p class="lead">Quokka te ayuda a entender por qué hace lo que hace, cómo manejarlo cada día, cuáles son tus obligaciones y cuándo necesita al veterinario. En palabras sencillas, para la especie de tu animal.</p>
<!--PLAY-->
</div>
<div class="hero-art">
<img class="island" src="/assets/isola.svg" alt="" width="640" height="420">
<img class="phone" src="/assets/app/es/home.webp" alt="La página de inicio de Quokka: las tareas de hoy de tres animales, con la próxima destacada." width="780" height="1688">
</div>
</div>
<div class="sea"><!--WAVE lagoon 2--></div>
<!--WAVE coral-->
</section>

<section class="strip coral" aria-labelledby="chat">
<div class="wrap-wide">
<div>
<h2 id="chat">¿Tienes una duda? Pregunta</h2>
<p>Un chat para tus preguntas, con respuestas en palabras sencillas pensadas para la especie de tu animal.</p>
<p class="small">El chat usa una inteligencia artificial: no es veterinario y puede equivocarse.</p>
</div>
<ul class="bubbles" aria-label="Ejemplos de preguntas">
<li>¿Por qué mi gato araña el sofá?</li>
<li>¿Puede venir mi perro al restaurante?</li>
<li>¿Cuánto espacio necesita un hámster?</li>
</ul>
</div>
<!--WAVE lagoon 2-->
</section>

<section class="strip lagoon flip" aria-labelledby="animali">
<div class="wrap-wide">
<div>
<h2 id="animali">Todos tus animales, en un solo lugar</h2>
<p>Informes, vacunas, fotos y peso de cada uno, con la evolución del peso en el tiempo.</p>
</div>
<img class="phone" src="/assets/app/es/animali.webp" alt="La lista de los animales: Luna, una gata, Dante, un perro, y Kiwi, un loro." width="780" height="1688" loading="lazy">
</div>
<!--WAVE sunny-->
</section>

<section class="strip sunny" aria-labelledby="promemoria">
<div class="wrap-wide">
<div>
<h2 id="promemoria">Te recuerda lo que hay que hacer</h2>
<p>Medicamentos, vacunas, revisiones y cumpleaños: la aplicación te los recuerda con una notificación. El calendario los muestra todos juntos, animal por animal.</p>
</div>
<img class="phone" src="/assets/app/es/calendario.webp" alt="El calendario del mes, con las marcas de las tareas de cada animal." width="780" height="1688" loading="lazy">
</div>
<!--WAVE leaf 2-->
</section>

<section class="strip leaf flip" aria-labelledby="fuori">
<div class="wrap-wide">
<div>
<h2 id="fuori">También fuera de casa</h2>
<ul class="ticks">
<li><strong>Cerca de mí</strong>: los servicios para animales de tu zona en un mapa.</li>
<li><strong>Paseos</strong>: las salidas con el perro, con recorrido y duración.</li>
<li><strong>Noticias y eventos</strong> del mundo animal.</li>
<li><strong>¿Te vas de viaje?</strong> Una lista de cosas que comprobar antes del viaje.</li>
<li><strong>Mercadillo</strong>: objetos usados para animales, entre particulares. Nunca animales en venta.</li>
</ul>
</div>
<img class="phone" src="/assets/app/es/attivita.webp" alt="La página Actividades: Calendario, Cerca de mí, Eventos, Noticias, Galería, Mercadillo de segunda mano y ¿Te vas de viaje?" width="780" height="1688" loading="lazy">
</div>
<!--WAVE paper-->
</section>

<section class="band" aria-labelledby="per-chi">
<div class="wrap-wide">
<h2 id="per-chi">Para quién es</h2>
<p>Para quien vive con un perro, un gato, un conejo u otro pequeño mamífero, un ave, un reptil, un anfibio o peces. Quokka no es un curso y no expide certificados: te ayuda a conocer a tu animal y a cuidarlo, día a día.</p>
<p class="notice"><strong>Quokka no es veterinario</strong> y no sustituye a un educador ni a un especialista en comportamiento. Quokka no gestiona urgencias: ante una emergencia, acude de inmediato a un veterinario, a los servicios de emergencia o a una línea de ayuda de tu país. No esperes la respuesta de la aplicación.</p>
</div>
</section>
<!--PLANS-->
<section class="band" aria-labelledby="documenti">
<div class="wrap-wide">
<h2 id="documenti">Documentos e información</h2>
<!--CARDS-->
</div>
</section>

<section class="band" aria-labelledby="contatti">
<div class="wrap-wide">
<h2 id="contatti">Contacto</h2>
<p>Para cualquier pregunta escribe a <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>.</p>
</div>
</section>""".replace("{CONTACT_EMAIL}", CONTACT_EMAIL),
    },
    {
        "slug": "supporto",
        "legal": True,
        "card": "Cómo contactarnos y las preguntas frecuentes.",
        "nav": "Ayuda",
        "footer": "site",
        "footer_label": "Ayuda y preguntas frecuentes",
        "title": "Ayuda",
        "description": "Cómo contactar con la asistencia de Quokka y las preguntas frecuentes.",
    },
    {
        "slug": "privacy",
        "legal": True,
        "md": "docs/compliance/sito/es/02_informativa_es.md",
        "subs": {"[EMAIL_SICUREZZA]": _MAIL},
        "toc": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Traducción del texto italiano del [DATA]. En caso de diferencias, prevalece el texto italiano, salvo que la ley de tu país te dé una protección mayor. Si encuentras una diferencia, escríbenos.",
        "translation_link": True,
        "card": "Qué datos tratamos, por qué y cuáles son tus derechos.",
        "nav": "Privacidad",
        "footer": "docs",
        "title": "Política de privacidad",
        "description": "Qué datos personales trata Quokka, por qué, con quién los comparte y cuáles son tus derechos.",
    },
    {
        "slug": "termini",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Traducción del texto italiano del [DATA]. En caso de diferencias, prevalece el texto italiano, salvo que la ley de tu país te dé una protección mayor. Si encuentras una diferencia, escríbenos.",
        "translation_link": True,
        "card": "Las reglas para usar Quokka.",
        "footer": "docs",
        "title": "Condiciones de uso",
        "description": "Las reglas para usar Quokka.",
    },
    {
        "slug": "cancellazione-account",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Traducción del texto italiano del [DATA]. Si encuentras una diferencia, escríbenos.",
        "card": "Cómo eliminar la cuenta y tus datos, con o sin la aplicación.",
        "footer": "docs",
        "title": "Eliminación de la cuenta",
        "description": "Cómo eliminar tu cuenta de Quokka y tus datos, desde la aplicación o escribiéndonos.",
    },
    {
        "slug": "avviso-ia",
        "legal": True,
        # Normativa 21/12: shown at the top once the translation is released
        "translation_note": "Traducción del texto italiano del [DATA]. Si encuentras una diferencia, escríbenos.",
        "card": "El chat usa una inteligencia artificial: no es veterinario.",
        "footer": "docs",
        "footer_label": "Avisos: inteligencia artificial y veterinario",
        "title": "Aviso sobre la inteligencia artificial",
        "description": "El chat de Quokka usa una inteligencia artificial: no hace diagnósticos y no sustituye al veterinario.",
    },
    {
        "slug": "cookie",
        "card": "Este sitio no usa cookies ni herramientas de análisis.",
        "footer": "docs",
        "footer_label": "Cookies (ninguna)",
        "title": "Cookies y herramientas de seguimiento",
        "description": "El sitio de Quokka no usa cookies, herramientas de análisis ni publicidad.",
        "draft": True,
        "body": """<h1>Cookies y herramientas de seguimiento</h1>
<p class="lead">Este sitio no usa cookies, ni técnicas ni de perfilado, ni herramientas de análisis, publicidad o botones de redes sociales. Por eso no te pide ningún consentimiento.</p>
<ul>
<li>Las páginas, las tipografías y las imágenes llegan solo de este sitio: tu navegador no contacta con otros sitios mientras lo lees.</li>
<li>El sitio no usa programas (JavaScript) y no guarda nada en tu navegador.</li>
<li>Si sigues un enlace a otro sitio, se aplican las reglas de ese sitio.</li>
</ul>
<p>Esta página trata del sitio web. Cómo trata tus datos la aplicación se explica en la <a href="/es/privacy/">política de privacidad</a>.</p>
<p>Como cualquier sitio web, cuando lo visitas, el servidor que lo aloja (Firebase Hosting, de Google) recibe tu dirección IP y los datos técnicos de tu navegador y los guarda en sus registros técnicos, según las normas de Google. El detalle está en la <a href="/es/privacy/">política de privacidad</a>, secciones 4 y 11.</p>""",
    },
    {
        "slug": "accessibilita",
        "card": "Cómo hemos hecho accesible el sitio y cómo comunicarnos un problema.",
        "footer": "site",
        "title": "Declaración de accesibilidad",
        "description": "La accesibilidad del sitio de Quokka y cómo comunicarnos un problema.",
        "draft": True,
        "body": f"""<h1>Declaración de accesibilidad</h1>
<p class="lead">Queremos que todo el mundo pueda leer y usar este sitio, también con un lector de pantalla, solo con el teclado o con el texto ampliado.</p>

<h2 id="obiettivo">Nuestro objetivo</h2>
<p>Nuestro objetivo es cumplir las pautas WCAG 2.2, nivel AA. Esta declaración se refiere al sitio quokkapet.net; la aplicación Quokka tiene su propia verificación.</p>

<h2 id="cosa-abbiamo-fatto">Qué hemos hecho</h2>
<ul>
<li>El texto y el fondo tienen suficiente contraste, y el texto se puede ampliar hasta el doble sin perder contenido.</li>
<li>Todo se puede alcanzar con el teclado, el punto en el que te encuentras siempre es visible y en cada página el primer enlace lleva directamente al contenido.</li>
<li>Las páginas declaran su idioma, tienen los títulos en orden y las tablas tienen encabezados.</li>
<li>El sitio se puede leer también en una pantalla estrecha, sin desplazarse hacia los lados (salvo las tablas anchas, que se desplazan por sí solas).</li>
<li>El sitio no usa programas ni animaciones.</li>
</ul>

<h2 id="verifica">Cómo lo hemos verificado</h2>
<p>La última verificación es del 29 de diciembre de 2026, en todas las páginas, con una pantalla ancha y con la de un teléfono (hasta 320 píxeles de ancho): un control automático (contraste, idioma, títulos, textos alternativos, nombres de los enlaces, tamaño de los controles, adaptación a la pantalla, contorno del elemento activo, tablas) y una prueba solo con el teclado desde el principio hasta el final de la página más larga, la política de privacidad. No ha encontrado problemas.</p>
<p>Límites conocidos: en una pantalla estrecha, las tablas anchas se desplazan hacia los lados. Aún no hemos probado el sitio con un lector de pantalla.</p>
<p><strong>Qué es esta declaración.</strong> La publicamos por transparencia. No tenemos una certificación ni la verificación de un experto externo: las pruebas descritas arriba son nuestras. Si la respuesta a tu comunicación no te satisface, escríbenos de nuevo explicando qué no funciona: buscaremos otra solución.</p>

<h2 id="segnala">Comunícanos un problema</h2>
<p>Si hay algo del sitio que no puedes leer o usar, escríbenos a <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>, con el asunto «Accesibilidad del sitio». Dinos qué página y qué no funciona; si hace falta, te enviamos el contenido en otra forma.</p>""",
    },
    {
        "slug": "contatti",
        "nav": "Contacto",
        "card": "Cómo escribirnos y los datos de la sociedad que gestiona Quokka.",
        "footer": "site",
        "footer_label": "Contacto y datos de la sociedad",
        "title": "Contacto y datos de la sociedad",
        "description": "Cómo contactar con Quokka y los datos de la sociedad que la gestiona.",
        "body": f"""<h1>Contacto y datos de la sociedad</h1>
<h2 id="scrivici">Escríbenos</h2>
<p>Para preguntas sobre la aplicación, tu cuenta o tus datos escribe a <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. No nos envíes contraseñas ni documentos sobre tu salud o la de otras personas.</p>
<p><strong>Denuncias y punto de contacto.</strong> Para denunciar un contenido ilícito del mercadillo de segunda mano, o para hablar de una decisión sobre tu cuenta o tus anuncios, escribe a <a href="mailto:{CONTACT_EMAIL}">{CONTACT_EMAIL}</a>. La misma dirección es el punto de contacto para las autoridades y los usuarios en el sentido de los artículos 11 y 12 del Reglamento (UE) 2022/2065 (Reglamento de Servicios Digitales). Puedes escribir en italiano o en inglés.</p>

<h2 id="societa">Quién gestiona Quokka</h2>
<dl class="facts">
<dt>Sociedad</dt><dd>[TITOLARE]</dd>
<dt>Domicilio social</dt><dd>[SEDE]</dd>
<dt>Código fiscal y número de IVA</dt><dd>[CF_PIVA]</dd>
<dt>Registro mercantil</dt><dd>[REA_REGISTRO_IMPRESE_SE_SOCIETA]</dd>
<dt>Capital social desembolsado</dt><dd>[CAPITALE_SOCIALE_VERSATO]</dd>
<dt>Correo electrónico certificado (PEC)</dt><dd>[PEC]</dd>
</dl>""",
    },
    {
        "slug": "fonti-e-licenze",
        "legal": True,
        "card": "Autores y licencias de los documentos que usa Quokka.",
        "footer": "docs",
        "title": "Fuentes y licencias",
        "description": "Autores y licencias de los documentos que usa Quokka.",
    },
]
