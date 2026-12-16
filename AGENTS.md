# QUOKKA agent instructions

Read docs/governance/DEVELOPMENT_PROTOCOL.md before any development. The protocol is a draft until joint activation; during bootstrap obtain explicit human coordination before writes. After activation: no issue, no valid exclusive claim, no write. Identify the responsible human, agent alias and unique session. Respect the existing security rules in CLAUDE.md and docs/security/.

## Vercel
For mobile-only changes use Flutter validation and Android/iOS build workflows. Do not manually trigger Vercel previews, redeploys or deploy hooks. For admin/backend/shared configuration changes preserve the existing preview and collaudo process. Do not modify production without explicit authorization.
