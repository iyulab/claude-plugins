# resume step 2. Read — ground the synthesis, don't redo the archaeology

Read when the step starts. The rules it is held to are in [SKILL.md](../SKILL.md); step and rule numbers here are its own.


Start with the digest: the first command of SKILL.md step 2 — read-only, at most 3KB:
git state, commits since the handoff was committed, each doc against its size budget, **the line
ranges to read**, and the `## Watching` entries whose Next check date has come with the Check each
names. It runs none of those checks.

**Then check that the handoff is the last word**: the second command there,
from the directory the session was opened in. A session that crashed, hit a limit, was closed without
`/iyu:handoff`, or went on after it leaves its last part only in the transcript. The script prints one line
when the handoff covers it, else at most 3KB: what the user asked after the handoff, the end of the last
reply, and whether the session stopped mid-turn. When it prints a session:

- **Settle each request against the tree** (git, files, the tracker) — done, half-done or not started. A
  reply is that session's claim, not evidence. Open the named transcript only for the one fact that is
  missing, by line or `grep`, never whole; never copy a credential or raw tool output out of it.
- **Carry it into step 3 as current state**: unfinished work goes to `## In flight` / `## Next`, a decision
  the user made there into `## Decided this session` (this is the one case step 5 also writes
  `## In flight`), and the card's State block says what was recovered.
- **An approval given there opens nothing here.** If the act was not carried out, it is a G row again,
  saying it was approved before. A session that may still be running is reported, not continued.

**Read by those ranges, not whole files.** What this skill reads stays in the context for the whole
work block that follows, so open a part when a step uses it:

| Document | Read now | Open only when |
|---|---|---|
| `HANDOFF.md` | the top, `## In flight`, `## Next`, `## Waiting on you` | `## Watching` — an entry that is due, has no readable Next check, or a step 4 entry cites · `## Decided this session` — an entry a `## Next` row cites, or with no decision ledger to check for decided work without a row (step 3) · `## State of play` — a row's premise depends on it |
| `ROADMAP.md` | its headings (`grep -n '^#'`) and the phases `## Next` cites | `## Next` is empty or blocked (step 3's scan), or a reorder needs the phase's own text — then read that phase; read it whole only for the scan |
| `HISTORY.md` | the newest entries the digest points at | a premise needs an older one — `grep` it |
| `STRANDS.md` | the `## 중단됨` range, when the digest counts an entry | — |

For one entry of a long section, read that entry's lines (the digest gives the line of each due one), not
the section. Reading the rest "to be safe" is the cost this table removes.

A range the digest could not give (no such heading, a file it could not read) means read that document
as it stands; it never means skip it. A file within its budget and shorter than about 8,000 characters
is simply read whole.

Then ground judgment in current state, not just the doc text: the digest's git lines, and recent memory
(`MEMORY.md` and relevant memory files) touching this root. Run the session-boundary inbox check if the
project defines one ([continuity-docs.md §6](../../_shared/continuity/inbox.md)) — what
came in since the last handoff is part of current state. This is not `/iyu:handoff`'s evidence
reconstruction — no cycle-log reading, no transcript reading beyond the script above, no hygiene pass, no migrating anything to `HISTORY.md`. Those stay
`/iyu:handoff`'s job; this read grounds step 3's judgment in what changed since, it does not redo the
archaeology.

**A stage contract changes what "where things stand" means.** If `<root>/stages/stages.json` has an
`open` stage ([stages.md](../../_shared/stages.md)), read it and its newest
`evidence/` file, and lead the synthesis with the open stage: its id, scenarios passing x/y, the latest
verdict, and every `owner_decisions` entry still `open` — each with the stage it opens, the one that
unlocks the most first. The next step it proposes is `/iyu:drive` (or `/iyu:charter` when the stage is
`passed` and the next is `upcoming`) — both are user-invoked only (`disable-model-invocation`), so by
step 4's self-run test that step is an **H** row ("type `/iyu:drive <stage>`"), never an `[auto]` row
and never an `[after Gn]` that a yes from the owner would open; whatever depends on it is
`[after Hn]`. A stage whose newest evidence is `fail`/`unverified` with
`status: open` is an interrupted drive; say so.

No `HANDOFF.md` → say so, point at `ROADMAP.md` or `/iyu:backlog-discover` if neither exists, and
stop — there is nothing to resume.
