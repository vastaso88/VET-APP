# The new chat («Forte 120»)

Status: connected to the server, **off by default** (`NEW_CHAT_ENABLED=false`). The chat of today
answers everywhere until the switch is on. Owner's order of 29 December 2026: Quokka Francesco only;
never on `main` or for other testers without a new order.

## Pieces

| Piece | Where |
|---|---|
| The chat itself (instructions, covering of personal data, laws) | package `quokka_chat`, **not in this repository**: it carries the texts of the laws. `/quokka_chat/` is in `.gitignore` |
| Port and data | `packages/core/application/ports/new_chat_engine.py` |
| One turn: consent, allowances, spending, failures | `packages/core/application/services/new_chat_answerer.py` |
| Adapter to the package | `packages/infrastructure/llm/providers/quokka_chat_engine.py`, `quokka_chat_record.py` |
| Switch | `ApplicationContainer._build_chat_answerer` |

`SendChatMessageService` is the same for both chats: conversations, duplicates, weekly and monthly
limits, refunds and the app do not change.

## What the chat receives

- Always: name, species, breed, sex, neutering, birth, size, coat, body condition, activity, habitat
  and fish, the latest weighing; the last 12 messages of this conversation; the country of residence
  (or of the app's language).
- **Only with the record consent**, within its text (`consent_text.py`): the three most recent
  entries with the text of their files, up to five ongoing illnesses (name and start), the profile's
  notes, the active reminders, a year of weighings.
- Never: microchip, notes on an entry, therapy and notes of an illness, town and owner's name (these
  two go to the package only to be covered before the request leaves).

Everything is covered by the package before leaving; if something personal is still there, nothing
is sent and the person is asked to write it again. The model runs where `ANTHROPIC_INFERENCE_GEO`
says; a package that cannot choose the region is refused at start.

## Failures and money

- Every failure gets a kind sentence in the owner's language, the question is given back.
- One more try only when the provider said no within 8 seconds. A turn ends within about 40 seconds.
- Every call, also a failed one that was paid, is in the usage ledger and in the day's cap in euros
  (`LLM_DAILY_BUDGET_EUR`, model `claude-sonnet-5-6` in `pricing.py`).

## Switching it on

1. `python scripts/release/new_chat_server_bundle.py <folder with quokka_chat> <new folder>` makes the
   folder to upload: committed code plus the package beside `app.py` (never committed). It goes to a
   Vercel project of its own, only for Quokka Francesco, until the chat reaches the main server.
2. `NEW_CHAT_ENABLED=true`, `ANTHROPIC_API_KEY`, `ANTHROPIC_INFERENCE_GEO=us`.
3. Without the package the server refuses to start, on purpose: better than the old chat in silence.

Not carried over from the chat of today, on purpose or still to do: the note for owners aged 14 to
17, the consent asked inside the chat (it is given from the animal's profile), the other recent
chats of the same animal, «Non mi ha aiutato», the answer that appears while it is written.
