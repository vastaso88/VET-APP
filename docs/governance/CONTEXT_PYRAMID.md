# QUOKKA — Development context pyramid

## Purpose

This applies to coding agents and humans working in the repository. It does not change the production AI chat, its retrieval system, or user data.

| Layer | Content | Loaded when |
| --- | --- | --- |
| L0 — project | `AGENTS.md`, `CLAUDE.md`, `docs/governance/DEVELOPMENT_PROTOCOL.md` | Always, in full |
| L1 — area | `apps/AGENTS.md`, `packages/AGENTS.md`, `supabase/AGENTS.md`, `tests/AGENTS.md`, `scripts/AGENTS.md`, `docs/AGENTS.md` | Target is within the area |
| L2 — module | More specific nested `AGENTS.md`, e.g. `apps/mobile_app/AGENTS.md`, `packages/infrastructure/llm/AGENTS.md` | Target is within the module |
| L3 — task | Issue, acceptance criteria, current code/tests and relevant referenced documentation | On demand, by the agent |

The result is a progressive-disclosure system: broad mandatory constraints first, then increasingly specific instructions. The resolver does not crawl siblings or arbitrary Markdown, index a corpus, use an LLM, or contact the network. L3 is selected by the agent rather than injected indiscriminately.

## Quickstart

From the repository root, with the project's Python:

```sh
python scripts/dev/context_engine.py apps/mobile_app/lib/features
python scripts/dev/context_engine.py packages/infrastructure/llm apps/api/routes --manifest
python scripts/dev/context_engine.py supabase/migrations --max-chars 30000
```

Pass a file or directory relative to the repository root; `.` selects global context. Existing directories select their own context. For a planned new file use its path (the resolver walks its parent directories); for a new directory use its intended containing scope. Multiple targets produce one deterministic, deduplicated output: global policies first, remaining ancestors sorted by depth then path.

The default mode prints Markdown suitable for an agent to read. `--manifest` instead prints the paths, sizes and total rendered context size, without printing file contents. `--max-chars` is an optional strict budget on that rendered Markdown, not a token count or a cost estimate. If the bundle exceeds it, the tool fails without a partial bundle. Narrow the task or raise the budget; never drop required policies. No estimate of savings is asserted until measured with a specific model/session.

Hidden paths, traversal, absolute paths and symlinks are refused. Only the mandatory files and applicable `AGENTS.md` files are read. Alternative `AGENTS.override.md` files on an applicable path are rejected: consolidate their instructions into the scoped file instead of bypassing parent constraints.

## Agent workflow

1. Read the task/issue, coordination state and mandatory L0 policies; check authorization before edits.
2. Identify every target path, then resolve the applicable context. If your agent natively loads the same file, do not add another copy to its prompt; use the manifest to identify missing context.
3. Read the actual code and tests, then follow only the relevant references for L3. Historical docs never override current approved decisions. More-specific instructions may refine, but not weaken, mandatory policies.
4. Before touching additional resources, follow the coordination protocol and re-resolve for the expanded set.
5. Record validation and handover on the issue/PR. The resolver does not authorize edits, assign resources, change locks, or deploy.

Codex can discover nested `AGENTS.md` natively. Claude and Gemini use their existing root entrypoint files; those explicitly direct agents to the same hierarchy. Exact automatic loading differs by tool, so use the resolver instead of relying on tool-specific recursive behavior. Other agents can use the same commands.

## Maintaining the pyramid

- Keep root requirements stable; place a scoped file at an architectural boundary only when local rules are materially different. Every smaller directory inherits its parent until a distinct scope needs instructions.
- Each scoped file should contain concise boundaries, validation expectations and links to canonical references; avoid copying policy paragraphs, roadmaps or implementation details.
- Keep the existing Next.js-generated instructions in `apps/website/AGENTS.md`.
- Never put real user data, credentials, private session memory, internal security findings or sensitive plans in this public repository. Current task data belongs in the appropriate authorized issue/PR or private channel.
- When reorganizing a module, move its scoped instructions with it and rerun context tests and the manifest. Review context changes like code changes.
- Run the resolver tests with `python -m unittest discover -s tests/unit -p test_context_engine.py` (or the project's pytest).
