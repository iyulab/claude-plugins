# resume step 3. Synthesize and present In flight + Next

Read when the step starts. The rules it is held to are in [SKILL.md](../SKILL.md); step and rule numbers here are its own.


Don't just replay `## In flight` / `## Next` as written — apply judgment to what step 2 surfaced:

- **Flag staleness.** If `## In flight` describes something half-done but the tree is clean, or the
  last commit contradicts what `## Next` assumes, say so before presenting either — a stale doc handed
  over silently defeats the point of resuming from it.
- **Surface a recent interruption.** If `STRANDS.md`'s `## 중단됨` has an entry interrupted within
  roughly the last session (freshest `마지막` entry relative to `HANDOFF.md`'s own last-updated
  date), treat it as an objection: judge whether to resume `{strand}` now or keep the current order,
  and carry that call into step 4 as a decision ("`{strand}` 재개를 X 앞에 둠 — 이유 …, to correct:
  …"), never as a question back to the owner. This is not new discovery
  (rule 9): the strand is already-known, already-scoped work being reordered, not scoped from
  scratch. An entry that has stayed interrupted far longer than one session is not this skill's
  concern — that is `/iyu:backlog-discover`'s `dormant-strand-review`, which judges reignite,
  shrink-and-resume, or retire with evidence rather than a scheduling nudge.
- **Reorder** when the recorded priority no longer fits current state (a dependency landed, a blocker
  resolved, an external deadline shifted) — show the new order next to the recorded one, with the
  reason (step 4 decides it).
- **Derive prerequisites** the plan is missing — a step it silently assumes is already done, a
  dependency it doesn't name. Add these as visible insertions, not silent edits.
- **Find decided work with no row.** Read the project's decision ledger (or `## Decided this session`)
  against `## Next` and `ROADMAP.md`: a decision whose carry-out is not done and has no row is work the
  lists failed to show ([continuity-docs.md §4](../../_shared/continuity/next-scope.md)).
  Add it as a visible insertion with the decision's id, classified like any other row.
- **Object** to anything in `## Next` that no longer looks reasonable given current state — say why,
  and what you'd do instead.

This is judgment over what the continuity docs and current state already contain — not discovery of new work.
Discovering work nobody has scoped yet stays `/iyu:backlog-discover`'s job (rule 9); if that's what's
actually needed, recommend it, don't attempt it here.

**Split each list into 코드 작업 / 비코드 작업.** Code work is anything that changes what ships
(source, tests, config, build). Non-code work is everything else the continuity docs track — docs, an
issue draft, a roadmap edit, a release or external-communication step. The presentation split is what
carries the real payload to step 4 — that's where it's read to spot owner-gated acts, which live in
the non-code bucket — so a bucket with nothing in it just reads "None" rather than being dropped.

**`## Next` empty, or every item in it blocked → scan `ROADMAP.md` first** (a project with a
`Backlog source:` line and no roadmap file: that source,
[continuity-docs.md §2](../../_shared/continuity/documents.md)). Each startable phase
there (classified per [continuity-docs.md §4](../../_shared/continuity/next-scope.md) —
order is not a gate; a direction-only phase is startable as decomposition) is a staleness flag on
`## Next` and goes to step 4 as a reorder or prerequisite insertion.

**No startable phase in `ROADMAP.md` either → say so, put the goal-gap review
([continuity-docs.md §4](../../_shared/continuity/next-scope.md)) first in `## Next`, and
put `/iyu:backlog-discover` right after it as an `[auto]` row for the wider lanes.** Same closing
move `run-cycle`'s End-of-Run Report makes when a run ends on `FRONTIER-EXHAUSTED:` with budget left:
an empty backlog isn't this skill's gap to fill — step 3's synthesis reorders and extends what's
already scoped, it does not discover unscoped work from nothing (rule 9). resume writes the row and
does not run it (rule 7); once work is started, Claude invokes that skill itself (it is
model-invocable). Only say this when no startable work is left;
an empty `## Waiting on you` with items still in `## Next` is step 4's good outcome, not this one.
