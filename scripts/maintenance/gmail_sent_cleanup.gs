/**
 * Quokka: le copie delle e-mail inviate dal server si cancellano dopo 30 giorni.
 *
 * Gira come Google Apps Script nell'account Google del progetto (la casella da cui il server e
 * Supabase Auth mandano le e-mail via SMTP). Ogni giorno guarda la cartella «Posta inviata» e
 * cancella SOLO le copie scritte in automatico, più vecchie di RETENTION_DAYS:
 *   - inviate da questo stesso indirizzo (etichetta SENT, mittente = l'account);
 *   - non una risposta scritta a mano (nessun In-Reply-To né References);
 *   - con l'intestazione «X-Quokka-Mailer: server» (tutte le e-mail del backend, smtp_email_sender.py)
 *     OPPURE con un oggetto identico a uno di quelli fissi delle e-mail automatiche (SUBJECTS:
 *     Supabase Auth, che non mette l'intestazione, e le e-mail del backend).
 * Una e-mail scritta a mano dal team (anche una risposta all'assistenza) non viene mai toccata.
 *
 * Una sola eccezione per la posta ricevuta: le richieste di cancellazione dell'account
 * (decisione del proprietario, 02/12/2026: si cancellano 30 giorni dopo la conferma).
 * Quando conferma la cancellazione, il team mette sulla conversazione l'etichetta
 * DELETION_LABEL («Quokka/Cancellazione»). Lo script cancella le conversazioni con quell'etichetta
 * il cui ULTIMO messaggio ha più di DELETION_RETENTION_DAYS giorni (se la persona riscrive, il conto
 * riparte). Nessun'altra posta ricevuta viene toccata: quella resta 12 mesi, pulizia a mano.
 * Il registro dice solo numeri, date e oggetti fissi: mai indirizzi, mai oggetti della posta ricevuta.
 *
 * Funzioni da usare (dal menu «Esegui» dell'editor):
 *   elencaSenzaCancellare()  controllo a secco: conta che cosa cancellerebbe, non cancella nulla
 *   installaAttivatore()     una volta: il lavoro giornaliero (circa alle 4 di notte)
 *   pulisciPostaInviata()    il lavoro stesso (lo lancia l'attivatore): copie automatiche e
 *                            richieste di cancellazione scadute
 *   rimuoviAttivatore()      per fermarlo
 *   provaFiltro()            prova delle regole con messaggi inventati, senza leggere la casella
 *
 * Servizio avanzato richiesto: «Gmail API» (v1), dichiarato in appsscript.json.
 */

/** Quanti giorni resta una copia. */
var RETENTION_DAYS = 30;

/**
 * true: cancellazione definitiva (API Gmail): la copia sparisce dopo 30 giorni.
 * false: nel cestino, che Gmail svuota da solo dopo altri 30 giorni (in tutto fino a 60).
 * Il testo della privacy deve dire la stessa cosa (vedi la guida).
 */
var PERMANENT = true;

/**
 * L'indirizzo da cui partono le e-mail automatiche (EMAIL_FROM e mittente SMTP di Supabase).
 * Vuoto = l'indirizzo di questo account Google. Da scrivere solo se il server usa un alias.
 */
var SENDER = '';

/** Al massimo quante copie per giro: un errore non può svuotare la casella in un colpo. */
var MAX_PER_RUN = 500;

/**
 * L'etichetta che il team mette sulla conversazione quando conferma una cancellazione su richiesta
 * (portale, «Cancellazione su richiesta»). Nome esatto: le sotto-etichette non contano.
 */
var DELETION_LABEL = 'Quokka/Cancellazione';

/** Quanti giorni dopo l'ultimo messaggio si cancella una conversazione con DELETION_LABEL. */
var DELETION_RETENTION_DAYS = 30;

/** Al massimo quante conversazioni con DELETION_LABEL per giro. */
var MAX_DELETION_THREADS_PER_RUN = 100;

var HEADER = 'X-Quokka-Mailer';
var HEADER_VALUE = 'server';

/**
 * Gli oggetti fissi delle e-mail automatiche (identici, maiuscole comprese).
 * Supabase Auth (supabase/email_templates/subjects.txt, varianti A e B) e backend
 * (packages/core/domain/exit_notices/texts.py, subscription/renewal_texts.py).
 */
var SUBJECTS = [
  // Supabase Auth: conferma dell'iscrizione
  'Conferma il tuo account Quokka', 'Confirm your Quokka account', 'Bestätigen Sie Ihr Quokka-Konto',
  'Confirmez votre compte Quokka', 'Confirma tu cuenta de Quokka',
  'Conferma il tuo account Quokka · Confirm your Quokka account',
  // Supabase Auth: recupero della password
  'Reimposta la tua password Quokka', 'Reset your Quokka password', 'Quokka-Passwort zurücksetzen',
  'Réinitialisez votre mot de passe Quokka', 'Restablece tu contraseña de Quokka',
  'Reimposta la tua password Quokka · Reset your Quokka password',
  // Supabase Auth: link di accesso
  'Il tuo link di accesso a Quokka', 'Your Quokka sign-in link', 'Ihr Quokka-Anmeldelink',
  'Votre lien de connexion Quokka', 'Tu enlace de acceso a Quokka',
  'Il tuo link di accesso a Quokka · Your Quokka sign-in link',
  // Supabase Auth: cambio dell'indirizzo
  'Conferma il nuovo indirizzo email di Quokka', 'Confirm your new Quokka email address',
  'Neue E-Mail-Adresse für Quokka bestätigen', 'Confirmez votre nouvelle adresse e-mail Quokka',
  'Confirma tu nuevo correo de Quokka',
  'Conferma il nuovo indirizzo email di Quokka · Confirm your new Quokka email address',
  // Supabase Auth: codice di conferma
  'Il tuo codice di conferma Quokka', 'Your Quokka confirmation code', 'Ihr Quokka-Bestätigungscode',
  'Votre code de confirmation Quokka', 'Tu código de confirmación de Quokka',
  'Il tuo codice di conferma Quokka · Your Quokka confirmation code',
  // Backend: eliminazione e ripristino dell'account
  'Abbiamo ricevuto la tua richiesta: eliminiamo il tuo account Quokka',
  'Tra 7 giorni cancelliamo il tuo account Quokka',
  'Domani cancelliamo il tuo account Quokka',
  'Il tuo account Quokka è stato eliminato',
  'Hai ripristinato il tuo account Quokka',
  'Cancelliamo il tuo account Quokka',
  // Backend: eliminazione e ripristino, nelle altre quattro lingue
  'We have received your request: we are deleting your Quokka account', 'In 7 days we will delete your Quokka account', 'Tomorrow we will delete your Quokka account', 'Your Quokka account has been deleted', 'You have restored your Quokka account', 'We are deleting your Quokka account',
  'Hemos recibido tu solicitud: eliminamos tu cuenta de Quokka', 'Dentro de 7 días eliminaremos tu cuenta de Quokka', 'Mañana eliminaremos tu cuenta de Quokka', 'Tu cuenta de Quokka se ha eliminado', 'Has restaurado tu cuenta de Quokka', 'Eliminamos tu cuenta de Quokka',
  'Wir haben Ihre Anfrage erhalten: Wir löschen Ihr Quokka-Konto', 'In 7 Tagen löschen wir Ihr Quokka-Konto', 'Morgen löschen wir Ihr Quokka-Konto', 'Ihr Quokka-Konto wurde gelöscht', 'Sie haben Ihr Quokka-Konto wiederhergestellt', 'Wir löschen Ihr Quokka-Konto',
  'Nous avons reçu votre demande : nous supprimons votre compte Quokka', 'Dans 7 jours, nous supprimerons votre compte Quokka', 'Demain, nous supprimerons votre compte Quokka', 'Votre compte Quokka a été supprimé', 'Vous avez restauré votre compte Quokka', 'Nous supprimons votre compte Quokka',
  // Backend: promemoria del rinnovo annuale
  'Il tuo piano annuale Quokka si rinnova tra 7 giorni', 'Your Quokka yearly plan renews in 7 days',
  'Tu plan anual de Quokka se renueva en 7 días', 'Ihr Quokka-Jahresabo verlängert sich in 7 Tagen',
  'Votre abonnement annuel Quokka se renouvelle dans 7 jours'
];

/** L'indirizzo dentro «Nome <indirizzo>», in minuscolo. */
function address_(value) {
  var text = String(value || '').trim();
  var match = text.match(/<([^>]+)>/);
  return (match ? match[1] : text).trim().toLowerCase();
}

/**
 * La regola, senza leggere nulla: true se [message] è una copia automatica da cancellare.
 * message = {labelIds, internalDate (ms), headers: {from, subject, inReplyTo, references, mailer}}
 */
function isServerCopy(message, ownAddress, nowMs) {
  if (!message || !message.headers) return false;
  var labels = message.labelIds || [];
  if (labels.indexOf('SENT') < 0) return false;
  var age = nowMs - Number(message.internalDate);
  if (!(age > RETENTION_DAYS * 24 * 60 * 60 * 1000)) return false;
  var h = message.headers;
  if (!ownAddress || address_(h.from) !== address_(ownAddress)) return false;
  if (String(h.inReplyTo || '').trim() || String(h.references || '').trim()) return false;
  var marked = String(h.mailer || '').trim().toLowerCase() === HEADER_VALUE;
  var fixedSubject = SUBJECTS.indexOf(String(h.subject || '').trim()) >= 0;
  return marked || fixedSubject;
}

/**
 * La regola, senza leggere nulla: true se la conversazione [thread] è una richiesta di cancellazione
 * scaduta: almeno un messaggio porta l'etichetta [labelId] e l'ultimo messaggio (di chiunque) ha
 * più di DELETION_RETENTION_DAYS giorni.
 * thread = {messages: [{labelIds, internalDate (ms)}]}
 */
function isExpiredDeletionThread(thread, labelId, nowMs) {
  if (!labelId || !thread || !thread.messages || !thread.messages.length) return false;
  var labelled = thread.messages.some(function (m) {
    return (m.labelIds || []).indexOf(labelId) >= 0;
  });
  if (!labelled) return false;
  var newest = Math.max.apply(null, thread.messages.map(function (m) { return Number(m.internalDate); }));
  if (!isFinite(newest)) return false;
  return nowMs - newest > DELETION_RETENTION_DAYS * 24 * 60 * 60 * 1000;
}

/** L'id dell'etichetta DELETION_LABEL, o null se non esiste ancora (allora non si cancella nulla). */
function deletionLabelId_() {
  var labels = (Gmail.Users.Labels.list('me').labels || []);
  for (var i = 0; i < labels.length; i++) {
    if (labels[i].name === DELETION_LABEL) return labels[i].id;
  }
  return null;
}

/** Le conversazioni con DELETION_LABEL scadute (al massimo [limit]), lette in sola lettura. */
function deletionCandidates_(limit) {
  var labelId = deletionLabelId_();
  if (!labelId) return {labelFound: false, threads: []};
  var now = Date.now();
  var found = [];
  var pageToken;
  // La ricerca per etichetta restringe; la regola isExpiredDeletionThread decide.
  do {
    var page = Gmail.Users.Threads.list('me', {labelIds: [labelId], maxResults: 100, pageToken: pageToken});
    (page.threads || []).forEach(function (item) {
      if (found.length >= limit) return;
      var thread = Gmail.Users.Threads.get('me', item.id, {format: 'minimal'});
      var shaped = {
        messages: (thread.messages || []).map(function (m) {
          return {labelIds: m.labelIds, internalDate: m.internalDate};
        })
      };
      if (isExpiredDeletionThread(shaped, labelId, now)) {
        var dates = shaped.messages.map(function (m) { return Number(m.internalDate); });
        found.push({id: thread.id, last: Math.max.apply(null, dates), count: dates.length});
      }
    });
    pageToken = page.nextPageToken;
  } while (pageToken && found.length < limit);
  return {labelFound: true, threads: found};
}

function headersOf_(payload) {
  var out = {};
  var names = {
    'from': 'from', 'subject': 'subject', 'in-reply-to': 'inReplyTo',
    'references': 'references'
  };
  names[HEADER.toLowerCase()] = 'mailer';
  ((payload && payload.headers) || []).forEach(function (header) {
    var key = names[String(header.name).toLowerCase()];
    if (key) out[key] = header.value;
  });
  return out;
}

/** Le copie da cancellare (al massimo [limit]), lette in sola lettura. */
function candidates_(limit) {
  var own = SENDER || Session.getEffectiveUser().getEmail();
  var now = Date.now();
  var found = [];
  var pageToken;
  // La ricerca restringe; la regola isServerCopy decide, messaggio per messaggio.
  var query = 'in:sent older_than:' + RETENTION_DAYS + 'd';
  do {
    var page = Gmail.Users.Messages.list('me', {q: query, maxResults: 100, pageToken: pageToken});
    (page.messages || []).forEach(function (item) {
      if (found.length >= limit) return;
      var message = Gmail.Users.Messages.get('me', item.id, {
        format: 'metadata',
        metadataHeaders: ['From', 'Subject', 'In-Reply-To', 'References', HEADER]
      });
      var shaped = {
        labelIds: message.labelIds,
        internalDate: message.internalDate,
        headers: headersOf_(message.payload)
      };
      if (isServerCopy(shaped, own, now)) {
        found.push({id: message.id, subject: shaped.headers.subject, date: Number(message.internalDate)});
      }
    });
    pageToken = page.nextPageToken;
  } while (pageToken && found.length < limit);
  return found;
}

/** Controllo a secco: non cancella nulla. Nel registro: totale, date e oggetti fissi con il conteggio. */
function elencaSenzaCancellare() {
  var found = candidates_(5000);
  var bySubject = {};
  found.forEach(function (item) { bySubject[item.subject] = (bySubject[item.subject] || 0) + 1; });
  Logger.log('Copie automatiche più vecchie di %s giorni: %s (nulla è stato cancellato).',
             RETENTION_DAYS, found.length);
  if (found.length) {
    var dates = found.map(function (item) { return item.date; });
    Logger.log('Dalla più vecchia alla più recente: %s → %s',
               new Date(Math.min.apply(null, dates)).toISOString().slice(0, 10),
               new Date(Math.max.apply(null, dates)).toISOString().slice(0, 10));
  }
  Object.keys(bySubject).sort().forEach(function (subject) {
    Logger.log('  %s × «%s»', bySubject[subject], subject);
  });
  Logger.log('Modo: %s. Al massimo %s per giro.', PERMANENT ? 'cancellazione definitiva' : 'cestino', MAX_PER_RUN);
  var deletion = deletionCandidates_(5000);
  logDeletionThreads_(deletion, 'da cancellare (nulla è stato cancellato)');
  return {copie: found.length, conversazioni: deletion.threads.length, etichetta: deletion.labelFound};
}

/** Solo numeri e date: della posta ricevuta non si scrive né l'oggetto né l'indirizzo. */
function logDeletionThreads_(deletion, what) {
  if (!deletion.labelFound) {
    Logger.log('Etichetta «%s» non trovata: nessuna richiesta di cancellazione toccata.', DELETION_LABEL);
    return;
  }
  Logger.log('Conversazioni «%s» con l\'ultimo messaggio più vecchio di %s giorni, %s: %s',
             DELETION_LABEL, DELETION_RETENTION_DAYS, what, deletion.threads.length);
  if (deletion.threads.length) {
    var lasts = deletion.threads.map(function (item) { return item.last; });
    var messages = deletion.threads.reduce(function (sum, item) { return sum + item.count; }, 0);
    Logger.log('Messaggi in tutto: %s. Ultimo messaggio dal %s al %s', messages,
               new Date(Math.min.apply(null, lasts)).toISOString().slice(0, 10),
               new Date(Math.max.apply(null, lasts)).toISOString().slice(0, 10));
  }
}

/** Il lavoro giornaliero: copie automatiche, poi richieste di cancellazione scadute. */
function pulisciPostaInviata() {
  var found = candidates_(MAX_PER_RUN);
  var ids = found.map(function (item) { return item.id; });
  if (PERMANENT) {
    for (var i = 0; i < ids.length; i += 100) {
      Gmail.Users.Messages.batchDelete({ids: ids.slice(i, i + 100)}, 'me');
    }
  } else {
    ids.forEach(function (id) { Gmail.Users.Messages.trash('me', id); });
  }
  Logger.log('Copie automatiche %s: %s', PERMANENT ? 'cancellate' : 'nel cestino', ids.length);
  var threads = pulisciRichiesteCancellazione_();
  return {copie: ids.length, conversazioni: threads};
}

/** Le conversazioni con DELETION_LABEL scadute: definitive (o nel cestino, come PERMANENT). */
function pulisciRichiesteCancellazione_() {
  var deletion = deletionCandidates_(MAX_DELETION_THREADS_PER_RUN);
  deletion.threads.forEach(function (item) {
    if (PERMANENT) Gmail.Users.Threads.remove('me', item.id);
    else Gmail.Users.Threads.trash('me', item.id);
  });
  logDeletionThreads_(deletion, PERMANENT ? 'cancellate' : 'nel cestino');
  return deletion.threads.length;
}

function installaAttivatore() {
  rimuoviAttivatore();
  ScriptApp.newTrigger('pulisciPostaInviata').timeBased().everyDays(1).atHour(4).create();
  Logger.log('Attivatore giornaliero installato (circa alle 4).');
}

function rimuoviAttivatore() {
  ScriptApp.getProjectTriggers().forEach(function (trigger) {
    if (trigger.getHandlerFunction() === 'pulisciPostaInviata') ScriptApp.deleteTrigger(trigger);
  });
}

/** Prova delle regole con messaggi inventati (nessuna lettura della casella). */
function provaFiltro() {
  var own = 'progetto@example.com';
  var now = Date.parse('2026-12-02T12:00:00Z');
  var old = now - 31 * 24 * 3600 * 1000;
  var young = now - 29 * 24 * 3600 * 1000;
  var base = {labelIds: ['SENT'], internalDate: old,
              headers: {from: 'Quokka <progetto@example.com>', subject: 'Domani cancelliamo il tuo account Quokka'}};
  function copy(changes) {
    var m = JSON.parse(JSON.stringify(base));
    Object.keys(changes).forEach(function (k) {
      if (k === 'headers') Object.keys(changes.headers).forEach(function (h) { m.headers[h] = changes.headers[h]; });
      else m[k] = changes[k];
    });
    return m;
  }
  var cases = [
    ['oggetto fisso, vecchia', base, true],
    ['intestazione del server', copy({headers: {subject: 'Oggetto nuovo', mailer: 'server'}}), true],
    ['troppo giovane', copy({internalDate: young}), false],
    ['ricevuta, non inviata', copy({labelIds: ['INBOX']}), false],
    ['scritta a mano', copy({headers: {subject: 'Ciao, ti rispondo'}}), false],
    ['risposta a mano con oggetto fisso', copy({headers: {inReplyTo: '<x@mail>'}}), false],
    ['altro mittente', copy({headers: {from: 'altro@example.com'}}), false],
    ['oggetto simile ma non uguale', copy({headers: {subject: 'Re: Domani cancelliamo il tuo account Quokka'}}), false]
  ];
  var label = 'Label_7';
  var threadCases = [
    ['etichetta, ultimo messaggio vecchio', {messages: [{labelIds: ['INBOX', label], internalDate: old - 9e8},
                                                       {labelIds: ['SENT', label], internalDate: old}]}, true],
    ['etichetta, la persona ha riscritto da poco', {messages: [{labelIds: [label], internalDate: old},
                                                              {labelIds: ['INBOX'], internalDate: young}]}, false],
    ['etichetta solo sul primo messaggio, tutto vecchio', {messages: [{labelIds: [label], internalDate: old - 9e8},
                                                                     {labelIds: ['INBOX'], internalDate: old}]}, true],
    ['senza etichetta, vecchia', {messages: [{labelIds: ['INBOX'], internalDate: old - 9e8}]}, false],
    ['altra etichetta, vecchia', {messages: [{labelIds: ['Label_8'], internalDate: old - 9e8}]}, false],
    ['etichetta, giovane', {messages: [{labelIds: [label], internalDate: young}]}, false],
    ['conversazione vuota', {messages: []}, false]
  ];
  var failed = 0;
  cases.forEach(function (c) {
    var got = isServerCopy(c[1], own, now);
    if (got !== c[2]) { failed++; Logger.log('SBAGLIATO: %s', c[0]); }
  });
  threadCases.forEach(function (c) {
    var got = isExpiredDeletionThread(c[1], label, now);
    if (got !== c[2]) { failed++; Logger.log('SBAGLIATO: %s', c[0]); }
  });
  if (isExpiredDeletionThread(threadCases[0][1], null, now)) { failed++; Logger.log('SBAGLIATO: etichetta assente'); }
  var total = cases.length + threadCases.length + 1;
  Logger.log(failed ? '%s prove sbagliate' : 'Tutte le %s prove giuste', failed || total);
  return failed;
}
