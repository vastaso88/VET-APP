# Preview Vercel

- Per modifiche limitate a `apps/mobile_app/`, usa la validazione Flutter e i flussi di build Android e iOS. Non avviare preview Vercel manuali, redeploy o deploy hook per questi push.
- Se il push tocca anche il pannello admin, il backend o la configurazione condivisa, lascia che Vercel valuti la preview. Mantieni il flusso di collaudo esistente.
