# QUOKKA agent instructions

Read docs/governance/DEVELOPMENT_PROTOCOL.md before any development. The protocol is a draft until joint activation; during bootstrap obtain explicit human coordination before writes. After activation: no issue, no valid exclusive claim, no write. Identify the responsible human, agent alias and unique session. Respect the existing security rules in CLAUDE.md and docs/security/.

# Preview Vercel

- Per modifiche limitate a `apps/mobile_app/`, usa la validazione Flutter e i flussi di build Android e iOS. Non avviare preview Vercel manuali, redeploy o deploy hook per questi push.
- Se il push tocca anche il pannello admin, il backend o la configurazione condivisa, lascia che Vercel valuti la preview. Mantieni il flusso di collaudo esistente.
