# QUOKKA agent instructions

Read docs/governance/DEVELOPMENT_PROTOCOL.md before any development. The protocol is a draft until joint activation; during bootstrap obtain explicit human coordination before writes. After activation: no issue, no valid exclusive claim, no write. Identify the responsible human, agent alias and unique session. Respect the existing security rules in CLAUDE.md and docs/security/.

# Preview Vercel

- Per modifiche limitate a `apps/mobile_app/`, usa la validazione Flutter e i flussi di build Android e iOS. Non avviare preview Vercel manuali, redeploy o deploy hook per questi push.
- Se il push tocca anche il pannello admin, il backend o la configurazione condivisa, lascia che Vercel valuti la preview. Mantieni il flusso di collaudo esistente.

# Development context pyramid

- Before editing, identify all target paths and read their applicable `AGENTS.md` files from the repository root downwards. More specific instructions refine the parent scope; they cannot relax security, coordination, compliance or release constraints.
- Always read the complete root `CLAUDE.md` and `docs/governance/DEVELOPMENT_PROTOCOL.md`. These are mandatory for every agent, regardless of tool or task. Do not copy their rules into scoped files.
- Resolve a task's context with `python scripts/dev/context_engine.py <target> [<target> ...]` from the repository root. Add `--manifest` to see the selected files and sizes. Re-resolve when the scope changes; this is not a substitute for obtaining authorization to expand a claim.
- Follow relevant pointers in scoped files only as needed; inspect actual code, tests and current issue before changing anything. Treat historical documentation as evidence, not current requirements. Never load a sibling directory's instructions indiscriminately.
- Context files contain public-safe, durable instructions only. Keep current task state in its issue/PR or an authorized private channel, not in agent files. Never store credentials, user data or chat history here.
- See `docs/governance/CONTEXT_PYRAMID.md` for the hierarchy, maintenance rules and resolver usage.
