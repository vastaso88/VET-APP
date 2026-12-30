# ruff: noqa: E501
"""The exit e-mails in English, Spanish, German and French (2 December 2026).

Translated from the Italian texts in `texts.py` (approved by the owner on 2 December 2026) with
the project's glossary and register (docs/i18n/GLOSSARIO_E_STILE.md): es «tú», de «Sie», fr
«vous»; the button named in the text is the app's own label in that language
(`accountRestoreCancel` in the ARB files: a test checks it). Same sentences, same order, same
{fields} as the Italian. Typography of each language: “…” in English, «…» in Spanish, „…“ in
German, « … » and a no-break space before : ; ? in French.

Every language also carries the words the layout needs (`LAYOUT`): the phrase in front of the
link that the button replaces, the words that replace it, the question that opens its own
paragraph, the name of the privacy notice that becomes the link, the button labels.
"""

from __future__ import annotations

NBSP = " "

# template id -> (subject, body), per language.
TEXTS: dict[str, dict[str, tuple[str, str]]] = {
    "en": {
        "D1": (
            "We have received your request: we are deleting your Quokka account",
            "{saluto} we have received your request: on {data} you asked us to delete your Quokka account and we deactivated it straight away. We will delete it permanently, together with your data, on {data_fine}. If a fault on our side delays the final notice, the permanent deletion may slip by a few days (at most 7) and we will write to you with the new date. Changed your mind? Until that day, just sign in with this e-mail address {link_recupera} (reset your password if needed) and tap “Cancel the deletion”: you will find your animals and your data again. After the deletion it can no longer be restored. If it was not you, sign in straight away and change your password, or write to us. {blocco_cosa_resta} This is a service message about your request. {titolare}, {contatto}.",
        ),
        "D2": (
            "In 7 days we will delete your Quokka account",
            "{saluto} 7 days to go: on {data_fine} we will delete your Quokka account and your data, as you asked us to. Changed your mind? Sign in with this e-mail address {link_recupera} and tap “Cancel the deletion”: you will find your animals and your data again. If you are happy with it, you do not need to do anything. {blocco_cosa_resta} Service message about your request. {titolare}, {contatto}.",
        ),
        "D3": (
            "Tomorrow we will delete your Quokka account",
            "{saluto} tomorrow, {data_fine}, we will delete your Quokka account and your data, as you asked us to. This is the last e-mail before the deletion. Changed your mind? Sign in today with this e-mail address {link_recupera} and tap “Cancel the deletion”: you will find your animals and your data again; if you are happy with it, you do not need to do anything. {blocco_cosa_resta} Service message about your request. {titolare}, {contatto}.",
        ),
        "D4": (
            "Your Quokka account has been deleted",
            "{saluto} we have deleted your Quokka account and the data it held. Thank you for the time you spent with us. {blocco_cosa_resta} We will not write to you again about this request. {titolare}, {contatto}.",
        ),
        "R1": (
            "You have restored your Quokka account",
            "{saluto} you have restored your Quokka account: the deletion you asked for is cancelled and your data are available again. Your choices on the optional consents start again from scratch: we will ask you again when they are needed. If it was not you, sign in straight away and change your password, or write to us. Service message about your request. {titolare}, {contatto}.",
        ),
        "D_LATE": (
            "We are deleting your Quokka account",
            "{saluto} on {data_fine} we will delete your Quokka account and your data, as you asked us to. Changed your mind? Sign in with this e-mail address {link_recupera} and tap “Cancel the deletion”: you will find your animals and your data again. If you are happy with it, you do not need to do anything. {blocco_cosa_resta} Service message about your request. {titolare}, {contatto}.",
        ),
    },
    "es": {
        "D1": (
            "Hemos recibido tu solicitud: eliminamos tu cuenta de Quokka",
            "{saluto} hemos recibido tu solicitud: el {data} nos pediste que elimináramos tu cuenta de Quokka y la desactivamos enseguida. La eliminaremos definitivamente, junto con tus datos, el {data_fine}. Si un fallo nuestro retrasa el aviso final, la eliminación definitiva puede retrasarse unos días (como máximo 7) y te escribiremos con la nueva fecha. ¿Has cambiado de idea? Hasta ese día, basta con iniciar sesión con este correo {link_recupera} (si hace falta, restablece la contraseña) y tocar «Cancelar la eliminación»: recuperas tus animales y tus datos. Después de la eliminación ya no se podrá restaurar. Si no has sido tú, inicia sesión enseguida y cambia la contraseña, o escríbenos. {blocco_cosa_resta} Este es un mensaje de servicio sobre tu solicitud. {titolare}, {contatto}.",
        ),
        "D2": (
            "Dentro de 7 días eliminaremos tu cuenta de Quokka",
            "{saluto} quedan 7 días: el {data_fine} eliminaremos tu cuenta de Quokka y tus datos, como nos pediste. ¿Has cambiado de idea? Inicia sesión con este correo {link_recupera} y toca «Cancelar la eliminación»: recuperas tus animales y tus datos. Si te parece bien así, no tienes que hacer nada. {blocco_cosa_resta} Mensaje de servicio sobre tu solicitud. {titolare}, {contatto}.",
        ),
        "D3": (
            "Mañana eliminaremos tu cuenta de Quokka",
            "{saluto} mañana, {data_fine}, eliminaremos tu cuenta de Quokka y tus datos, como nos pediste. Este es el último correo antes de la eliminación. ¿Has cambiado de idea? Inicia sesión hoy con este correo {link_recupera} y toca «Cancelar la eliminación»: recuperas tus animales y tus datos; si te parece bien así, no tienes que hacer nada. {blocco_cosa_resta} Mensaje de servicio sobre tu solicitud. {titolare}, {contatto}.",
        ),
        "D4": (
            "Tu cuenta de Quokka se ha eliminado",
            "{saluto} hemos eliminado tu cuenta de Quokka y los datos que contenía. Gracias por el tiempo que has pasado con nosotros. {blocco_cosa_resta} No volveremos a escribirte sobre esta solicitud. {titolare}, {contatto}.",
        ),
        "R1": (
            "Has restaurado tu cuenta de Quokka",
            "{saluto} has restaurado tu cuenta de Quokka: la eliminación que habías pedido se ha cancelado y tus datos vuelven a estar disponibles. Tus decisiones sobre los consentimientos opcionales empiezan de cero: te las volveremos a pedir cuando hagan falta. Si no has sido tú, inicia sesión enseguida y cambia la contraseña, o escríbenos. Mensaje de servicio sobre tu solicitud. {titolare}, {contatto}.",
        ),
        "D_LATE": (
            "Eliminamos tu cuenta de Quokka",
            "{saluto} el {data_fine} eliminaremos tu cuenta de Quokka y tus datos, como nos pediste. ¿Has cambiado de idea? Inicia sesión con este correo {link_recupera} y toca «Cancelar la eliminación»: recuperas tus animales y tus datos. Si te parece bien así, no tienes que hacer nada. {blocco_cosa_resta} Mensaje de servicio sobre tu solicitud. {titolare}, {contatto}.",
        ),
    },
    "de": {
        "D1": (
            "Wir haben Ihre Anfrage erhalten: Wir löschen Ihr Quokka-Konto",
            "{saluto} wir haben Ihre Anfrage erhalten: Am {data} haben Sie uns gebeten, Ihr Quokka-Konto zu löschen, und wir haben es sofort deaktiviert. Wir löschen es endgültig, zusammen mit Ihren Daten, am {data_fine}. Wenn eine Störung auf unserer Seite die letzte Benachrichtigung verzögert, kann sich die endgültige Löschung um einige Tage verschieben (höchstens 7), und wir schreiben Ihnen das neue Datum. Haben Sie es sich anders überlegt? Bis zu diesem Tag melden Sie sich einfach mit dieser E-Mail-Adresse {link_recupera} an (setzen Sie bei Bedarf das Passwort zurück) und tippen Sie auf „Löschung abbrechen“: Sie finden Ihre Tiere und Ihre Daten wieder. Nach der Löschung ist keine Wiederherstellung mehr möglich. Wenn Sie das nicht waren, melden Sie sich sofort an und ändern Sie Ihr Passwort, oder schreiben Sie uns. {blocco_cosa_resta} Dies ist eine Servicemitteilung zu Ihrer Anfrage. {titolare}, {contatto}.",
        ),
        "D2": (
            "In 7 Tagen löschen wir Ihr Quokka-Konto",
            "{saluto} es sind noch 7 Tage: Am {data_fine} löschen wir Ihr Quokka-Konto und Ihre Daten, wie Sie es gewünscht haben. Haben Sie es sich anders überlegt? Melden Sie sich mit dieser E-Mail-Adresse {link_recupera} an und tippen Sie auf „Löschung abbrechen“: Sie finden Ihre Tiere und Ihre Daten wieder. Wenn alles so bleiben soll, müssen Sie nichts tun. {blocco_cosa_resta} Servicemitteilung zu Ihrer Anfrage. {titolare}, {contatto}.",
        ),
        "D3": (
            "Morgen löschen wir Ihr Quokka-Konto",
            "{saluto} morgen, am {data_fine}, löschen wir Ihr Quokka-Konto und Ihre Daten, wie Sie es gewünscht haben. Dies ist die letzte E-Mail vor der Löschung. Haben Sie es sich anders überlegt? Melden Sie sich heute mit dieser E-Mail-Adresse {link_recupera} an und tippen Sie auf „Löschung abbrechen“: Sie finden Ihre Tiere und Ihre Daten wieder; wenn alles so bleiben soll, müssen Sie nichts tun. {blocco_cosa_resta} Servicemitteilung zu Ihrer Anfrage. {titolare}, {contatto}.",
        ),
        "D4": (
            "Ihr Quokka-Konto wurde gelöscht",
            "{saluto} wir haben Ihr Quokka-Konto und die darin enthaltenen Daten gelöscht. Danke für die Zeit, die Sie mit uns verbracht haben. {blocco_cosa_resta} Wir schreiben Ihnen zu dieser Anfrage nicht mehr. {titolare}, {contatto}.",
        ),
        "R1": (
            "Sie haben Ihr Quokka-Konto wiederhergestellt",
            "{saluto} Sie haben Ihr Quokka-Konto wiederhergestellt: Die gewünschte Löschung ist aufgehoben, und Ihre Daten sind wieder verfügbar. Ihre Entscheidungen zu den freiwilligen Einwilligungen beginnen von vorn: Wir fragen Sie erneut, wenn sie gebraucht werden. Wenn Sie das nicht waren, melden Sie sich sofort an und ändern Sie Ihr Passwort, oder schreiben Sie uns. Servicemitteilung zu Ihrer Anfrage. {titolare}, {contatto}.",
        ),
        "D_LATE": (
            "Wir löschen Ihr Quokka-Konto",
            "{saluto} am {data_fine} löschen wir Ihr Quokka-Konto und Ihre Daten, wie Sie es gewünscht haben. Haben Sie es sich anders überlegt? Melden Sie sich mit dieser E-Mail-Adresse {link_recupera} an und tippen Sie auf „Löschung abbrechen“: Sie finden Ihre Tiere und Ihre Daten wieder. Wenn alles so bleiben soll, müssen Sie nichts tun. {blocco_cosa_resta} Servicemitteilung zu Ihrer Anfrage. {titolare}, {contatto}.",
        ),
    },
    "fr": {
        "D1": (
            f"Nous avons reçu votre demande{NBSP}: nous supprimons votre compte Quokka",
            f"{{saluto}} nous avons reçu votre demande{NBSP}: le {{data}}, vous nous avez demandé de supprimer votre compte Quokka et nous l'avons désactivé immédiatement. Nous le supprimerons définitivement, avec vos données, le {{data_fine}}. Si une panne de notre côté retarde le dernier avis, la suppression définitive peut être repoussée de quelques jours (7 au maximum) et nous vous écrirons la nouvelle date. Vous avez changé d'avis{NBSP}? Jusqu'à ce jour, il suffit de vous connecter avec cette adresse e-mail {{link_recupera}} (si nécessaire, réinitialisez le mot de passe) et de toucher «{NBSP}Annuler la suppression{NBSP}»{NBSP}: vous retrouvez vos animaux et vos données. Après la suppression, aucune restauration ne sera plus possible. Si ce n'était pas vous, connectez-vous immédiatement et changez votre mot de passe, ou écrivez-nous. {{blocco_cosa_resta}} Ceci est un message de service concernant votre demande. {{titolare}}, {{contatto}}.",
        ),
        "D2": (
            "Dans 7 jours, nous supprimerons votre compte Quokka",
            f"{{saluto}} plus que 7 jours{NBSP}: le {{data_fine}}, nous supprimerons votre compte Quokka et vos données, comme vous nous l'avez demandé. Vous avez changé d'avis{NBSP}? Connectez-vous avec cette adresse e-mail {{link_recupera}} et touchez «{NBSP}Annuler la suppression{NBSP}»{NBSP}: vous retrouvez vos animaux et vos données. Si tout vous convient, vous n'avez rien à faire. {{blocco_cosa_resta}} Message de service concernant votre demande. {{titolare}}, {{contatto}}.",
        ),
        "D3": (
            "Demain, nous supprimerons votre compte Quokka",
            f"{{saluto}} demain, {{data_fine}}, nous supprimerons votre compte Quokka et vos données, comme vous nous l'avez demandé. C'est le dernier e-mail avant la suppression. Vous avez changé d'avis{NBSP}? Connectez-vous aujourd'hui avec cette adresse e-mail {{link_recupera}} et touchez «{NBSP}Annuler la suppression{NBSP}»{NBSP}: vous retrouvez vos animaux et vos données{NBSP}; si tout vous convient, vous n'avez rien à faire. {{blocco_cosa_resta}} Message de service concernant votre demande. {{titolare}}, {{contatto}}.",
        ),
        "D4": (
            "Votre compte Quokka a été supprimé",
            "{saluto} nous avons supprimé votre compte Quokka et les données qu'il contenait. Merci pour le temps passé avec nous. {blocco_cosa_resta} Nous ne vous écrirons plus au sujet de cette demande. {titolare}, {contatto}.",
        ),
        "R1": (
            "Vous avez restauré votre compte Quokka",
            f"{{saluto}} vous avez restauré votre compte Quokka{NBSP}: la suppression que vous aviez demandée est annulée et vos données sont de nouveau disponibles. Vos choix concernant les consentements facultatifs repartent de zéro{NBSP}: nous vous les redemanderons quand ils seront nécessaires. Si ce n'était pas vous, connectez-vous immédiatement et changez votre mot de passe, ou écrivez-nous. Message de service concernant votre demande. {{titolare}}, {{contatto}}.",
        ),
        "D_LATE": (
            "Nous supprimons votre compte Quokka",
            f"{{saluto}} le {{data_fine}}, nous supprimerons votre compte Quokka et vos données, comme vous nous l'avez demandé. Vous avez changé d'avis{NBSP}? Connectez-vous avec cette adresse e-mail {{link_recupera}} et touchez «{NBSP}Annuler la suppression{NBSP}»{NBSP}: vous retrouvez vos animaux et vos données. Si tout vous convient, vous n'avez rien à faire. {{blocco_cosa_resta}} Message de service concernant votre demande. {{titolare}}, {{contatto}}.",
        ),
    },
}

# The «what stays» block (doc 18 §4 and §6), per language.
BLOCKS: dict[str, str] = {
    "en": "After the deletion only a few data remain, listed in full in the privacy policy {link_informativa}. The main ones: (1) a code, without your name or your e-mail address, with the date and the reason for the deletion: it proves that we carried it out and lets us repeat it if we ever restored a backup, and we keep it for at most {anni_registro} years; (2) invoices, if you have any, which by law stay for 10 years in the accounting records of whoever issues them. Any backups are deleted within 30 days.",
    "es": "Tras la eliminación solo quedan algunos datos, enumerados por completo en la política de privacidad {link_informativa}. Los principales: (1) un código, sin tu nombre ni tu correo, con la fecha y el motivo de la eliminación: sirve para demostrar que la hicimos y para repetirla si algún día restauráramos una copia de seguridad, y lo conservamos como máximo {anni_registro} años; (2) las facturas, si las tienes, que por ley se conservan 10 años en los registros contables de quien las emite. Las posibles copias de seguridad se eliminan en un plazo de 30 días.",
    "de": "Nach der Löschung bleiben nur wenige Daten, die in der Datenschutzerklärung {link_informativa} vollständig aufgeführt sind. Die wichtigsten: (1) ein Code ohne Ihren Namen und ohne Ihre E-Mail-Adresse, mit dem Datum und dem Grund der Löschung: Er belegt, dass wir sie durchgeführt haben, und erlaubt, sie zu wiederholen, falls wir je eine Sicherungskopie wiederherstellen; wir bewahren ihn höchstens {anni_registro} Jahre auf; (2) Rechnungen, falls vorhanden, die gesetzlich 10 Jahre in den Buchhaltungsunterlagen des Ausstellers bleiben. Etwaige Sicherungskopien werden innerhalb von 30 Tagen gelöscht.",
    "fr": f"Après la suppression, seules quelques données restent, listées en détail dans la politique de confidentialité {{link_informativa}}. Les principales{NBSP}: (1) un code, sans votre nom ni votre adresse e-mail, avec la date et le motif de la suppression{NBSP}: il sert à prouver que nous l'avons effectuée et à la refaire si un jour nous restaurions une copie de sauvegarde, et nous le conservons au maximum {{anni_registro}} ans{NBSP}; (2) les factures, si vous en avez, qui restent par la loi 10 ans dans les registres comptables de leur émetteur. Les éventuelles copies de sauvegarde sont supprimées sous 30 jours.",
}

# What a greeting says before the name: «Hi Anna,» or «Hi,».
GREETINGS: dict[str, str] = {"en": "Hi", "es": "Hola", "de": "Hallo", "fr": "Bonjour"}

# The words the layout needs, per language (Italian in layout.py).
LAYOUT: dict[str, dict[str, str]] = {
    "en": {
        "link_phrase": "with this e-mail address",
        "link_words": "with the button below",
        "question": "Changed your mind?",
        "privacy_word": "privacy policy",
        "button_cancel": "Open Quokka and cancel the deletion",
        "button_open": "Open Quokka",
    },
    "es": {
        "link_phrase": "con este correo",
        "link_words": "con el botón de abajo",
        "question": "¿Has cambiado de idea?",
        "privacy_word": "política de privacidad",
        "button_cancel": "Abrir Quokka y cancelar la eliminación",
        "button_open": "Abrir Quokka",
    },
    "de": {
        "link_phrase": "mit dieser E-Mail-Adresse",
        "link_words": "über die Schaltfläche unten",
        "question": "Haben Sie es sich anders überlegt?",
        "privacy_word": "Datenschutzerklärung",
        "button_cancel": "Quokka öffnen und Löschung abbrechen",
        "button_open": "Quokka öffnen",
    },
    "fr": {
        "link_phrase": "avec cette adresse e-mail",
        "link_words": "avec le bouton ci-dessous",
        "question": f"Vous avez changé d'avis{NBSP}?",
        "privacy_word": "politique de confidentialité",
        "button_cancel": "Ouvrir Quokka et annuler la suppression",
        "button_open": "Ouvrir Quokka",
    },
}
