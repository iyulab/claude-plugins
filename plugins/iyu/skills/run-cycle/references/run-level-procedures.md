# Run-level procedures — the goal-gap review, the value ladder, the end-of-run report, and the commit

**Contents** — Goal-gap review · Surplus-Cycle Value Ladder · End-of-Run Report · Commit · Release Readiness · Release review (only with a release grant) · Handoff

**`SKILL.md` owns the per-cycle loop; this file owns what happens once per *run*.** The split is
deliberate: auto-compaction re-attaches only the first 5,000 tokens of a skill, so the procedures a
run needs once — at its end — are the ones that can safely live a file away, while the loop a cycle
needs every time stays inline. Read this file when STEP 5 comes up dry, when a run reaches its end
(any termination path), or
when a compacted context has lost the detail behind `SKILL.md`'s pointers.

Everything here is normative. `SKILL.md` keeps the one-line obligations and links here for the
procedure.

---

## Goal-gap review — before the frontier is called exhausted

STEP 5 derives the next scope from what the cycle just built, so on its own it finds only the
neighbours of recent work. A product runs out of neighbours long before it does what it is for, and
a run that stops there leaves the owner to notice the gap and feed it back by hand. So before a run
writes `FRONTIER-EXHAUSTED:` with budget left, one cycle looks from the other end: from the stated
goal back to the product as it runs.

**When.** STEP 5 finds no carry-forward, no discovery, no autonomous-eligible emergent candidate and
no startable backlog phase or standing-track item, and this run has not yet done the review. Write
`FRONTIER-OPEN: goal-gap review [autonomous]`; the review is the next cycle's scope. Once per run —
a later dry STEP 5 goes to the ladder below.

**Read the goal in the project's own words.** The stage contract when there is one
([stages.md](../../_shared/stages.md): the goal, the ladder's sketches, claims below `works`,
`parking.md`); otherwise the scope or constitution document, the README, the roadmap's stated
direction, and any mock or landing page. Do not restate the goal from memory of the code.

**Then look at the product, not at its description.** Start it and walk its main flows on the real
surface as a first-time user would (STEP 3's "drive the real thing"); where a design document
describes structure, read it against the code.

**List the gaps, each with what was observed** (the command, the screen, the file) — a gap nobody
observed is not listed (rule 7.5):

- a promise the goal or the mock makes that the running product does not keep;
- a flow a user cannot finish, or can finish only with knowledge the product never gives them;
- a user-facing surface below its design target or calibration samples;
- structure the next stage or phase needs and the current design cannot carry — a refactor worth
  doing before that work, not after it;
- a standing track below its gate with nothing startable listed
  ([continuity-docs.md §4](../../_shared/continuity/next-scope.md)).

**Route each gap through the STEP 5 derivation gate, unchanged:**

- a defect → fixed in this cycle (STEP 4);
- inside the declared role and established patterns, and reversible → written into `ROADMAP.md` as
  a phase or a standing-track item and recorded in the Decisions Ledger (L1, `provisional`, to
  correct: remove the phase). It is then eligible as the next cycle's scope like any other phase;
- a new direction, dependency, paradigm or surface, or a trade-off only the owner can weigh →
  Pending Human Decisions, briefed in the End-of-Run Report. With an open stage, a gap that belongs
  to a later stage goes to `parking.md` instead, and an open stage whose failing scenarios are
  unblocked is itself the finding: say so and recommend `/iyu:drive` rather than building its
  scenarios here.

The review cycle ends on `FRONTIER-OPEN:` when it adopted at least one gap. When it adopted none, and
whenever a later cycle of the run comes up dry, the `FRONTIER-EXHAUSTED:` line carries
`goal-gap: cycle <NN> — <what was compared and what it found>` between the reason and `ladder:`. The
Stop hook reads that literal: a claim without it is sent back to do the review.

Phases adopted this way entered the backlog without the owner. The End-of-Run Report lists each one
under self-made decisions with its to-correct line — that list is where the owner sees them.

## Surplus-Cycle Value Ladder

When primary roadmap work finishes and cycles remain, a passionate maintainer does not down tools — they harden, document, and accelerate. Most agentic loops terminate the moment the task compiles; this skill instead treats the **remaining cycle budget as an investment fund for the full software lifecycle**.

This is the project-specific judgment a generic harness cannot supply, and it is our distinctive contribution — so it stays inside the thin-layer boundary — it spends the budget it was given and adds no machinery of its own: surplus cycles never exceed the requested budget `N`, never preempt defect resolution, and follow the same STEP 1→4 discipline (including "structural changes are ledgered, never silent").

**Climb in order. Within each track, act only where the project shows a concrete gap (a signal) — do not invent work.**

| Track | Rungs (in order) | Signal that justifies a rung |
|-------|------------------|------------------------------|
| **① Main loop** *(always first)* | plan → execute → verify → cleanup | Open roadmap items or standing-track items, inherited Carry-Forward, **an autonomous-eligible Emergent Next Capability (STEP 5), or a gap the goal-gap review adopted** remain |
| **② 내공 / Durable value** | research/learning capture → structural refactoring → documentation & asset-ization | Undocumented surface, drifted docs, repeated patterns begging extraction, lessons worth recording |
| **③ 방어선 / Stability** | test/coverage & monitoring gaps → security & compliance → error-handling & resilience | Untested critical path, missing input validation, unhandled failure mode, no observability hook |
| **④ 가속기 / Efficiency** | CI/DevOps/platform → DX improvements | Manual repetitive steps, slow/flaky pipeline, awkward local setup |

**Execution guard — size decides staging, reversibility decides autonomy:**
- **Reversible → do it.** Additive work (doc-sync, filling a test gap, adding validation, a small CI fix) fits in this cycle; a larger reversible change — a structural refactor, a restructure within the project's committed stack and patterns — gets its own cycle, or a `ROADMAP.md` phase when it spans several. Run it through STEP 2→4, log it as a `[ladder:②/③/④]` cycle, and record the choice in the Decisions Ledger (L1, `provisional`). Being large is not a reason to hand it back.
- **A new direction or an L2 act → Pending Human Decisions**, do not perform: a dependency, infrastructure, or security architecture the project has not committed to (the STEP 5 derivation gate's discussion class), a change to a contract published at 1.0+, or anything that must leave the repo. What makes these the human's is that they commit the project or cannot be undone — never their size ([decision-lenses.md](../../_shared/decision-lenses.md#reversibility-belongs-to-the-act-not-the-edit)).
- **Regression back-flow** — if any surplus track surfaces a defect or regression, drop the surplus work and return to the main loop (track ①, STEP 2). Defects always outrank surplus value; resume climbing only once the regression is resolved.
- Track ② rung "documentation" is the floor: even when nothing else applies, a stale-doc sweep (README, `docs/`, CLAUDE.md, CHANGELOG, examples) plus the continuity-doc lean check (Continuity-Doc Hygiene) is always in-scope surplus work.

**Terminate early only when** the ladder surfaces no *unblocked* signal the remaining budget can act on, on top of the conditions in **rule 9(d)** — which is the normative home for the termination test; do not restate it here. Log which rungs were climbed, which were scheduled, and which went to Pending Human Decisions.

## End-of-Run Report

At run end — on **every** termination path (budget reached, HARD STOP, or early exhaustion) — synthesize one **report to the human** before the final commit. This is the "delegate reports back to their manager" moment: what got done, what was decided autonomously and can still be corrected, and what was escalated because it was not the delegate's to decide. Write it to `<root>/cycle-logs/RUN-SUMMARY-{YYYY-MM-DD}.md` (a run-level artifact, distinct from per-cycle logs — beside them so the Stop hook finds it in the directory it already resolved) **and** surface the same three parts in the final chat response. It is unconditional — a run has no mode in which the report is skipped. `{YYYY-MM-DD}` is the day the run **ends** — the day the report is written. A run that crosses midnight is dated by its last day, not its first; the hook does not judge the report by its filename date but by whether its content covers this run's cycles, so an earlier-dated file is never a reason to rename or duplicate it.

Each run block opens with one header line the Stop hook keys on — the hook has no session context (invariant: anything it needs is written into a header, as the cycle logs do with `Budget:`/`Start:`):

```
Run: cycles {Start}–{last completed} · ended {YYYY-MM-DD}
```

Three parts follow — draw them straight from the ledgers the cycles already maintained; this is a report, not a re-derivation:

1. **Progress / achievements** — what shipped this run, with STEP 3 evidence (test counts, build/lint result). Assertions are not evidence (rule 7.5).
2. **Deferred decisions (L2 — escalated, awaiting you)** — the Pending Human Decisions plus the full Blocked-on-Human ledger. Present them per **[decision-briefing.md](../../_shared/decision-briefing.md)**: a *resource-blocked* entry keeps the short blocked · what-was-tried · what-would-unblock form (§1), while a *decision-class* entry is **briefed** (§2) — the decision in one line, ≥2 observed options (one usually "defer"), the cross-lens read of how the leading ones differ, and a named recommendation with **what it locks in**. These are the decisions the run did not *act* on because the act was irreversible or yours alone; handing them over as bare questions puts the analysis back on the person furthest from the work. State the recommendation as the run's provisional decision, not as a question (§3: the owner is asked for resources and criteria, never for a pick) — what waits on you is the act, or, for an irreducible lens conflict, the **criterion** to decide it by (§1's criterion request). This is a *report-time* synthesis of ledgers that already exist — the per-cycle `BLOCKED-ITEM:` entry format is unchanged (§3), since those entries govern termination and must stay cheap to write. Nothing to defer is a valid and good outcome: write "None" rather than promoting an L1 decision to fill the section.
3. **Self-made decisions (L1 — done, reversible, confirm or correct)** — the Decisions Ledger: each `provisional` decision with its trade-off and a one-line **"to correct: <the reverse action>"**, and, listed apart, every phase the goal-gap review added to `ROADMAP.md`. The human confirms (→ `confirmed`) or reverts (→ `reverted`, picked up by next run's STEP 0). Presenting these — not hiding them — is what makes proceed-first-correct-later safe.

One closing line, **only when the run ended on `FRONTIER-EXHAUSTED:` with budget still unspent**: the run stopped because the backlog is dry, not because the budget ran out, and its goal-gap review found nothing more inside the declared role — name `/iyu:backlog-discover` as the next step for the outward-looking lanes (trends, alternatives, research, positioning), and the handoff writes it as an `[auto]` row. The run does not invoke it — the two skills stay independent (`run-cycle` consumes `ROADMAP.md`, `backlog-discover` feeds it, between runs) — but Claude may invoke it right after the run ends when the session continues; the owner no longer has to type it.

**The final chat response ends with the close-out block** (Q · G · H · D) —
[decision-briefing.md §4](../../_shared/decision-briefing.md#4-the-close-out-block--how-a-work-block-ends): part 2's
criterion requests are its Q rows, its gated acts G, its resource steps the agent cannot run H; part 3's
provisional decisions are its D rows. The `RUN-SUMMARY` file keeps the three parts as above; the block is
how they reach the owner in chat.

If a `RUN-SUMMARY-{date}.md` already exists (a resumed or same-day run), append a new run block rather than overwriting. `TREND.md`-style indexing is out of scope — one file per day is enough.

## Commit

Before the single end-of-run commit, run a **lightweight release-readiness check**. It *verifies and packages* — it never performs a release.

**Checklist** (items the project lacks are N/A — skip them, do not invent them):

1. **Version consistency** — if any version-bearing file changed this run, confirm all agree (e.g. `plugin.json`, README badges, package manifest, intended tag — a Claude Code plugin's version belongs in `plugin.json` alone, never also on its marketplace entry). A mismatch is a defect: fix it before committing.
2. **Changelog** — if the project keeps a CHANGELOG / release notes, confirm this run's changes are recorded. A missing entry is additive/low-risk: add it now.
3. **Docs** — confirm the doc-sync floor (ladder ②) ran and reported consistent, and that continuity docs are lean (no completed items left in `ROADMAP.md`/`HANDOFF.md`; completed work indexed in `HISTORY.md`); do not re-run the sweep here.
4. **Evidence** — package the actual STEP 3 verification output (test counts, build result, lint status). Assertions are not evidence (rule 7.5); if you cannot show the output, it is not verified. Cycles verify the range their change reached, so also name what no full-suite run has covered since the last one — the release's full run (`/iyu:ship`) picks it up there; do not run it here.

Record the outcome as a `## Release Readiness` block in the final cycle log:

```markdown
## Release Readiness
- Version: {all version files agree at X.Y.Z, or "n/a"}
- Changelog: {entry present for this run, or "n/a"}
- Docs: {doc-sync verified consistent; continuity docs lean}
- Evidence: {e.g. `npm test` 142 passed; build ok; lint clean}
- Tag/publish: {no grant — deferred to human/CI | grant — decided at the release review below}
```

Then:

- Generate the **End-of-Run Report** (above) first — it is the run's report-to-human and must exist before the code is committed
- **Commit boundary — default once per run, split only when the single diff stops being reviewable.** One commit after all cycles complete (or on HARD STOP / early termination) is the default, and it is the right default: the governing policy is anti-fragmentation (bundle into logical units; do not let commit count balloon). But a long run collapses many verified states into one unreviewable diff with **no rollback boundary between cycles** — a regression introduced in cycle K and caught in K+3 has no commit edge to revert to. So when the run is long enough that a reader could not review the diff in one pass, split on **verified-cycle boundaries** (each cycle's passing STEP 3 is already a clean point), grouping inseparable cycles together. Never split below a verified cycle, and never commit an unverified state
- Commit with `git` directly, following the project's message convention. If the session has a
  commit skill available (`/commit` ships in some plugin sets, not in Claude Code itself), use it
  instead of hand-rolling the message
- **The commit is not a release.** Without a release grant in the invocation, no tagging,
  publishing, or pushing: taking the work out is a separate, human-initiated decision (`/iyu:ship`,
  or the project's own path) because pushing spends CI budget and publishing cannot be undone. If the
  run left the project at a point worth releasing, say so in the End-of-Run Report and stop there.
  With a grant, the release review below decides — beyond §5's two mid-run exceptions, nothing else
  in the run does
- **NEVER bump MAJOR version**

## Release review (only with a release grant)

A grant recorded in the first cycle log's Re-plan is permission, read here once
([release-cadence.md §5](../../_shared/release-cadence.md)) — **for the acts it names**. A grant that
names only the push: push the verified commits, release nothing, and record `Release review: pushed
— grant covers push only`; steps 2–4 then run only to place the held gate for the handoff. After the commit, before the handoff:

1. **Gather what the run left undelivered** — the commits since the last release, and any release
   the run already made under a §5 exception (those are delivered; they are not a reason to release
   again).
2. **Find the gate.** The gate is the one the first cycle log's Re-plan fixed at run start — the
   marker the run inherited, or the cut it made for the surfaces it was about to change (§2, «cut
   before the work»). Judge against that batch, widened by anything added during the run. No gate
   fixed at run start → cut one now for the handoff and hold: a gate cut over the run's own finished
   work is closed by construction.
3. **Decide, per package.** All must hold: the tree is at a verified, committed state (an
   in-progress scope is not); the batch is closed; a receiver is named (§2 question 2); the
   project's cadence allows it (§3 — for a minimum interval, the date of that package's last regular
   release from its tags or changelog). All hold → release once, by the project's own release path
   or `/iyu:ship`'s stages, under the grant; the grant replaces `ship`'s Step 0 question, not its CI
   watch. Any fails → do not release. A blocked consumer or a defect in the released version
   releases past the batch and the interval; name which.
4. **Record.** Append one line to this run's block in `RUN-SUMMARY-{date}.md`: `Release review:
   released {what → where} — receiver {who}` or `Release review: held — {gate {batch} open | no
   receiver | interval: last {date}}`. A held release goes to `/iyu:handoff` as the release marker
   in `## Next` plus a one-line owner-gated act — §5(4); write both there, not here.

The End-of-Run Report, written before this review, lists in its progress part each mid-run release
with the exception it used; the review's line completes the count. More than one release in a run is
worth a reader's second look.

## Handoff

After the commit (and the release review, when there is one), invoke **`/iyu:handoff`** with the `Skill` tool — on every termination path, the
same as the report and the commit. The run's cycles kept the continuity docs current one cycle at a
time; the handoff turns the run's end state into the `HANDOFF.md` a fresh context resumes from: the
report's deferred (L2) decisions become flagged "Waiting on you" entries, its self-made (L1)
decisions become "Decided this session" entries, release items are placed, and the doc edits are
committed. It is the last thing the run does — the owner can clear the context and continue with
`/iyu:resume`.

Do not restate the handoff's procedure here or carry out a partial version of it: the skill is the
single definition, and invoking it is what keeps a run's close identical to any other session's.

