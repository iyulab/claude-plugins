# resume step 5. Record immediately, then take feedback

Read when the step starts. The rules it is held to are in [SKILL.md](../SKILL.md); step and rule numbers here are its own.


**Record before presenting, and do not wait to record.** Every decision step 4 made goes into
`<root>/HANDOFF.md`'s `## Decided this session` (create the section if absent) in the shape
`/iyu:handoff` uses — decision · trade-off · **to correct: <the reverse action>** — marked
`provisional`, with the lenses that carried it. In the same edit, rewrite `## Waiting on you` to what
step 4 left there: a flag that got decided moves out (its gated act, if any, stays as a
resource-blocked entry pointing at the decision); criterion requests go in; a step the self-run test
found runnable moves to `## Next`. Do this now, not at the
next `/iyu:handoff` — a session that ends first must not lose it.

Every entry left standing keeps its **Registered** date and **Blocks** line from `/iyu:handoff`
(a new one gets today's date) and gains the two lines only this step can write:

- **Default** — what stands while the owner has not answered: the provisional decision the entry
  waits on, or, for a criterion request, the decision taken under the proposed criterion.
- **Meanwhile** — what work proceeds without it, and what does not. **Never the gated act itself**:
  silence does not run a push, a release, or an issue registration (rule 3), so "on no reply: publish"
  is not a Meanwhile line.

When the project keeps a decision ledger
([continuity-docs.md §2](../../_shared/continuity/documents.md)), each decision goes
into it as well, in the ledger's own form, and `## Decided this session` carries its ID and the
to-correct line rather than a second copy of the entry.

**A reorder is applied to `## Next` itself, in the same edit** — self-decided or owner-confirmed.
Rewrite that section into the decided order (keeping the 코드/비코드 split), and mark the
`## Decided this session` entry as applied.
[continuity-docs.md §2](../../_shared/continuity/documents.md) makes `## Next` the
authoritative statement of what comes next — what `/iyu:run-cycle` Preparation reads as its opening
scope — so a decision recorded only in prose is one a later session can start without ever seeing.

**`ROADMAP.md` is still not this skill's to write (rule 1).** `/iyu:handoff` reads
`## Decided this session` as an inherited fact and carries a reorder into `ROADMAP.md`; an entry
marked applied means applied *to `## Next`* only.
