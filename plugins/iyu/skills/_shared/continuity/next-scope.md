<!-- Section 4 of the shared continuity contract. Index of all sections: ../continuity-docs.md -->

## 4. Deriving next scope

Both `run-cycle`'s STEP 5 and `handoff` answer "what comes next?". The sources, in priority order:

1. **Carry-forward defects** — anything actionable left unresolved.
2. **Mid-session discoveries** — a problem too large to have been handled where it surfaced.
3. **Emergent scope** — what the work just done *naturally implies next*, derived across three
   lenses: **user** (what would they now expect or hit?), **developer/maintainer** (what did it
   leave brittle, duplicated, or untested?), **operator** (what does running this now require?).
4. **The phase backlog** — the next-most-valuable unblocked phase or standing-track item.
5. **The goal gap** — when the four above are empty: what the project says it is for, set against
   the product as it runs (below).

**Order is not a gate.** `ROADMAP.md` order says which startable phase goes first; it never makes a
later phase wait. Each remaining phase is exactly one of: **done** · **blocked**, naming what it
waits on (a person, an external party, or an unfinished phase it builds on) · **a design question**
for a human, its level and the question stated · **startable**. «Later in the order» or «the owner
set the order» is none of the first three. A phase stated only as a direction is startable — its
first task is decomposing it — not empty.

**A declined line.** A project may decide a line is not for it. It records that in `ROADMAP.md` as
one line that opens with `✗` and states both the clause of its own documents that rules the line out
(its declared non-goals or scope — the ground) and the condition under which it would be reopened:
`✗ <line> — declined (ground: <document and clause> · reopen when: <condition>)`, written in the
project's language. Such a line counts as **done** for every reader (the audit, `resume`, a later
run); it stays listed so the decision and its way back are visible, and it is startable again when
its reopening condition holds. The ground is what makes it a decision and not a parking: effort, a
low expected return, few people who would use it, and its place in the order are not grounds — the
same reasons that never made a phase blocked. A `✗` line without a cited clause or without a
reopening condition is an ordinary remaining line. Why: [design-rationale.md](../../run-cycle/references/design-rationale.md#why-order-is-not-a-gate).

So `## Next` is not a prefix of `ROADMAP.md`: when the front phases are blocked, keep descending the
order and add startable phases until they fill one session or run, and keep the blocked ones listed
above them as waiting. The order is kept; only independent work stops waiting behind a blocked item.

**Decided work belongs in the lists.** A decision the project has recorded as decided — in its
decision ledger when its instructions define one, otherwise in `HANDOFF.md` `## Decided this session`
— carries work out: the thing the decision says to build, change or announce. That work lives in
`HANDOFF.md` `## Next` or `ROADMAP.md` like any other, with the decision's id on its row, and it is
put there when the decision is recorded: the ledger says *what was decided*, the lists say *what is
left to do*. A decided carry-out that is not done and has no row in either list is invisible to every
count of those lists, including the exhaustion table — so a reader that finds one adds the row and
classifies it like any other (done · blocked · a design question · startable) instead of reading the
lists as complete. The ledger is read for this, not mirrored into the lists: a decision that needs no
further work (a rule adopted, an option rejected) has no row.

**Standing tracks.** Some work is not a phase that finishes but a level to reach and hold — parity
with a named alternative on a benchmark, coverage of a lifecycle, the quality of a public site.
`ROADMAP.md` carries it as a *standing track*: its **gate** (the measurable level that counts as
reached), its **current level** with the evidence, and its **next startable items**. A track below
its gate is a remaining phase like any other — and when its startable list is empty, the next step
is to refill the list from the distance between level and gate; an empty list is not "done". A
track at its gate is quiet until the reopen condition it states (a regression, a new release of the
alternative). Tracks carry order only, never dates or cycle numbers.

**The goal gap.** Sources 1–3 look outward from the work just done, and source 4 only at what
someone already wrote down. None of them asks whether the product yet does what it is for. When all
four are empty, that question is the next scope: read the goal in the project's own words — the
stage contract ([stages.md](../stages.md)) when there is one, otherwise the scope document, README and
roadmap direction — walk the running product as a first-time user, and treat each observed
shortfall as a candidate under the classification below. `run-cycle` does this as a cycle of its own,
once per run ([run-level-procedures.md](../../run-cycle/references/run-level-procedures.md)); `handoff`
does not perform it — with nothing else left it names the review as the next session's scope.

`STRANDS.md`'s `## 중단됨` section is one more, narrower source: a strand interrupted recently enough
to still be worth a quick "resume this now?" check belongs here, surfaced the same way as any other
known-but-reordered work — it is not new discovery. A strand that has stayed interrupted for a long
time (multiple `backlog-discover` cadences) is no longer this section's concern; it is
`backlog-discover`'s `dormant-strand-review` (see that skill's SKILL.md), which closes with a
reignite/shrink/retire verdict rather than a scheduling nudge.

Classify every emergent candidate before proposing it:

- **Autonomous-eligible** — its absence reads as incompleteness or a defect; it stays within the
  project's declared role and established patterns; it carries no trade-off only the owner can weigh
  (a reversible trade-off is decided and recorded, not escalated).
- **Discussion / proposal-only** — it opens a new product direction, a new dependency or paradigm,
  or a trade-off only a human should weigh. Propose with rationale; never self-decide.

"Nothing left" is a legitimate outcome, but only after the goal gap was looked at, and it must be a
**stated judgment** across all three lenses, never an empty section.
