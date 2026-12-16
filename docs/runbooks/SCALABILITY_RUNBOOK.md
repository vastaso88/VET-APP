# Early Warning e notifiche amministrative

Il backend valuta metriche aggregate, salva soglie e notifiche su Supabase e usa l'invio SMTP già configurato. La sezione **Notifiche** del portale mostra gli eventi, lo stato di consegna, le soglie e le letture del singolo amministratore.

## Attivazione

1. Applicare la migrazione `20261214120000_admin_notifications.sql` e la migrazione successiva `20261215131303_admin_notification_recipients.sql` nell'ambiente di collaudo con lo schema QUOKKA già installato. Distribuire insieme il backend e il portale.
2. Impostare `ADMIN_EARLY_WARNING_ENABLED=true` sul backend raggiunto dallo scheduler esistente. Il workflow orario di GitHub invoca già `/admin/scheduler/tick` e la valutazione parte quando l'ingestione ha esaurito i job. Le esecuzioni pianificate dipendono dal branch predefinito e dagli eventuali ritardi del runner. L'endpoint `POST /admin/notifications/tick` accetta lo stesso token dello scheduler per una verifica di collaudo.
3. Per abilitare solo le notifiche amministrative, configurare SMTP e impostare `ADMIN_NOTIFICATION_EMAIL_ENABLED=true` e `EMAIL_SENDING_ENABLED=false`. Dal portale, salvare **Destinatari email**. Rispettare `EMAIL_ALLOWED_RECIPIENTS` dove presente. Prima del primo salvataggio si usano `ADMIN_NOTIFICATION_EMAILS`, oppure gli amministratori configurati se la variabile è vuota. Usare **TEST NOTIFICATION SERVICE** per inviare una prova alla lista salvata e verificare sia lo storico sia le caselle.
4. Per database e storage configurare i riferimenti locali in byte solo dopo aver verificato piano e capacità. Usare `ADMIN_NOTIFICATION_DB_BUDGET_BYTES` e `ADMIN_NOTIFICATION_STORAGE_BUDGET_BYTES`. Per la spesa Vercel, quando esistono già accesso in lettura alla fatturazione e un riferimento operativo, configurare `ADMIN_NOTIFICATION_VERCEL_TOKEN`, `ADMIN_NOTIFICATION_VERCEL_TEAM_ID` e `ADMIN_NOTIFICATION_VERCEL_BUDGET_USD` sul backend. Tenere il token tra i segreti.

L'intervallo normale è orario anche per l'IA. Il controllo è campionato e un picco rapido può superare il tetto tra due controlli. La funzione SQL impedisce due valutazioni pianificate nella stessa ora UTC. La consegna rivendica ciascun evento prima di contattare SMTP. In caso di timeout o interruzione, controllare la casella e lo stato **Esito incerto**. I tentativi incerti non si ripetono automaticamente. Gli eventi e l'audit sono conservati rispettivamente per 180 giorni e 24 mesi.

## Interpretare gli avvisi

| Evento | Dove verificare e cosa fare |
|---|---|
| Registrazioni e trial | Confrontare Overview e Subscriptions con Supabase Auth. Gli accessi a 30 giorni sono calcolati dall'ultimo sign-in e sono un indicatore approssimativo dell'attività, specialmente per sessioni persistenti. |
| Tetto giornaliero QUOKKA | Aprire Consumi IA e verificare il ledger e `LLM_DAILY_BUDGET_EUR`. L'avviso al 100% indica il raggiungimento del tetto interno. La proiezione usa il ritmo medio dal reset UTC. |
| Riferimento mensile QUOKKA | Confrontare il ledger con la [console Anthropic](https://platform.claude.com/cost). `LLM_MONTHLY_CREDITS_USD` è il denominatore interno della stima. Saldo, ricarica automatica e limiti di spesa vanno verificati in console. |
| Rate limit, crediti e chiamate fallite | Controllare i limiti e l'andamento nella console Anthropic. I 429 e gli errori riconosciuti di credito sono campionati sull'ultima ora; i fallimenti complessivi sul giorno UTC. Verificare che gli errori diminuiscano dopo l'intervento. Per aumenti dei limiti e tempi di applicazione usare i canali del provider. |
| Supabase | Controllare [dimensione database](https://supabase.com/docs/guides/platform/database-size), [oggetti Storage](https://supabase.com/docs/guides/platform/manage-your-usage/storage-size) e connessioni. La dimensione Postgres è distinta dallo spazio disco. Le connessioni sono i backend client Postgres rispetto a `max_connections`. CPU, memoria, egress, latenza e MAU fatturabile restano da consultare nelle dashboard. |
| Vercel | Verificare Usage e [Observability](https://vercel.com/docs/observability) per invocazioni, traffico, errori, timeout e latenza. La regola opzionale usa gli [addebiti FOCUS](https://vercel.com/docs/rest-api/billing/list-focus-billing-charges) fatturabili degli ultimi 30 giorni per il team. I dati sono giornalieri e il riferimento in USD è locale. |
| UNAVAILABLE | Verificare riferimento configurato, credenziali server, raggiungibilità della fonte e data dell'ultimo controllo. Una misura mancante o troppo vecchia non equivale a zero e non chiude l'incidente. |

Usare lo storico per confermare il rientro. Le regole applicano isteresi del 5%, promemoria configurabili e priorità crescente. Gli eventi INFO, incluso il rientro, rimangono nel portale. Le impostazioni di provider, i prezzi e le quote si gestiscono separatamente.
