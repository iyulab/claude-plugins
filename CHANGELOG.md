# Changelog — iyu plugin

All notable changes to the `iyu` plugin are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/); the plugin uses `0.x`-style
pre-1.0 semantics where MINOR adds features (backward-compatible) and PATCH fixes
bugs or docs. MAJOR is never bumped automatically.

> History is reconstructed from git from v1.11.0 onward. Earlier versions live in
> the git log only.

## [Unreleased]

## [1.62.1] — 2026-12-24

### Changed

- **`/iyu:resume` carries less text through a session.** Its `SKILL.md` was about 27,000 characters, and a loaded skill comes back whole after every compaction, long after the session has been opened. The body is now an entry of under 12,000 characters — the rules, one paragraph per step, how the owner's answers are handled, and the closing card — and the procedure of steps 2 to 5 sits in `references/step-2-read.md` to `step-5-record.md`, each read when its step starts. The procedure itself is unchanged, and step and rule numbers stay the same.

## [1.62.0] — 2026-12-22

### Added

- **Resume notices what the handoff missed.** `/iyu:resume` trusted `HANDOFF.md` and the commits after it, so a session that crashed, hit a limit, was closed without `/iyu:handoff`, or kept working after it left its last requests and decisions behind. A new read-only script, `resume/scripts/last-session.sh`, compares the time the handoff was written with Claude Code's own transcripts for the folder and prints, in at most 3KB, what the user asked afterwards, the end of the last reply and whether the session stopped mid-turn — or one line when the handoff covers it. Tool output is never shown. Resume settles each recovered request against the tree before recording it, and an approval given in the earlier session does not open a gated act in this one.

## [1.61.0] — 2026-12-11

### Changed

- **Claude can start `/iyu:backlog-discover` on its own.** The skill was user-invoked only, so a dry backlog ended every session and run on «type `/iyu:backlog-discover`», and nothing moved until the owner did. It is now model-invocable on a concrete signal — no startable work left after the goal-gap review, an `[auto]` row naming it, or a run that just ended on `FRONTIER-EXHAUSTED:` with budget left — and announces itself first. `resume` and `handoff` write it as an `[auto]` row instead of a pointer, and the run-cycle report names it as the next step. It still never starts while a stage is open or inside a `run-cycle` run, and adoption stays P9 (reversible, listed as D rows).

## [1.60.0] — 2026-12-10

### Changed

- **Typing `/iyu:drive` on a written, unsigned contract signs it.** Signing a charter took one owner turn ("signed") and starting the build another (`/iyu:drive`), and the second carried no information. `drive` now records its own invocation as the sign-off when the contract is written and every stage is still `upcoming`, opens the first stage and starts; charter's closing screen says so. Signing in words without starting still works, `drive` stays user-invoked only, and charter still never starts it — the owner's own command remains the gate. A repository with no contract still stops and points to `/iyu:charter`.

## [1.59.0] — 2026-12-10

### Changed

- **Every work block ends with the decision card's owner blocks.** `drive` (on pass and on escalation), `walk`, `backlog-discover` and `run-cycle`'s End-of-Run Report now close their chat report with Q (to confirm) · G (to approve, each row naming what a yes opens) · H (to provide) · D (decided, each with its to-correct line), plus one reply line — the same rows and reply grammar the `resume` card uses. Owners no longer have to ask for the decisions and approvals after each block, and a blanket "approve all" no longer has an unstated reach. The block is defined once, in `_shared/decision-briefing.md` §4; empty blocks read "None".

## [1.58.0] — 2026-12-04

### Changed

- **Resume reads the parts of the continuity docs it uses, not whole files.** The start digest now prints the line ranges of the handoff's sections, the newest `HISTORY.md` entries and the interrupted strands, and step 2 says which of them to read at once and which to open only when a step needs them (`## Watching` entries that are not due, past decisions, roadmap phases nobody cites). What a resumed session reads stays in its context for the whole work block. A range the digest cannot give still means reading that document as it stands.

## [1.57.0] — 2026-12-04

### Changed

- **`HANDOFF.md` has a smaller size budget, and the closing pass acts on it.** The `L01` document budget goes from 30,000 to 20,000 characters, since every session opens by reading the file whole. A handoff still over budget after migration now rolls its longest explanations into `plans/` (or their home document) instead of only listing the warning. The check stays warn-class. Handoffs between the two sizes will warn on their next close.

### Added

- **Resume starts from a short digest.** `resume/scripts/digest.sh <root>` prints, in at most 3KB, the git state, the commits since the handoff was committed, each continuity doc against its budget, a declared backlog source, the age of `## Waiting on you`, and the `## Watching` entries whose Next check date has come with the Check each names. A watching entry is a `###` heading, or a list item in a section that uses none; what it cannot read it says (`no readable Next check`, `no ### entry`) instead of counting zero. It only reads and runs none of those checks; queries specific to a project stay with its inbox check.
- **The stop hook now holds a declared backlog source to being read.** In a project with a `Backlog source:` line above the handoff's first section and no `ROADMAP.md`, an early `FRONTIER-EXHAUSTED:` must carry `| backlog-source: read — <what it returned>` on its token line. Without the note, or with `unread`, the hook sends the run back; a source that cannot be read ends the run on `HUMAN-NEEDED:` instead of passing as an empty backlog. The hook still cannot query the source itself — it checks that the run says it did.

## [1.56.0] — 2026-12-03

### Added

- **A project may keep no `ROADMAP.md`.** A `Backlog source:` line at the head of `HANDOFF.md` names where work comes from (a tracker, a queue, the owner). With it, no skill creates the file or reports it missing; they read the declared source, and an unreadable source is reported as unread rather than treated as an empty backlog. This is a rule the skills follow: the run-cycle stop hook's exhaustion audit still reads only `ROADMAP.md` and the handoff's `## Next`, so it does not yet check that a declared source was read.

### Changed

- **The shared continuity contract is read one section at a time.** `_shared/continuity-docs.md` was one 34KB file that every skill loaded to use a part of. It is now a short index over `_shared/continuity/` — one file per section — and each skill link that names a section points straight at that file. Section numbers are unchanged.
- **The rules of the four largest skills now survive context compaction.** After auto-compaction only the first 5,000 tokens of an invoked skill are re-attached, and `resume`, `handoff`, `run-cycle` and `backlog-discover` kept their rule sections — what must not happen without a human, when to stop — at the end of the file, past that line. Each rule section now sits ahead of the process it governs. No rule text changed.

## [1.55.1] — 2026-12-02

### Fixed

- **Resume's card no longer promises a stage drive that "start" cannot run.** With an `open` stage the next step is `/iyu:drive` (or `/iyu:charter`), both user-invoked only, yet the card listed it as an `[after Gn]` row and ended "…, start" as if that began the stage — so an owner's "adopt all, approve G*, start" opened nothing on the main thread and nothing said why. The step now goes through the self-run test as an `H` row ("type `/iyu:drive <stage>`"), dependants are `[after Hn]`, and the Reply line states that "start" runs the `[auto]` rows only. No new row marker: the existing H shape already carries "a command only a user may invoke".

## [1.55.0] — 2026-11-26

### Changed

- **Only steps the agent cannot run are left for the owner to provide.** The check before parking an entry asked whether the resource was still missing, not whether the agent could do the step itself, so the briefing's H block mixed runnable chores with the owner's. `/iyu:resume` and `/iyu:handoff` now split such an entry step by step, carried entries included, against the tools and access the session already has: a runnable step with no gate becomes a `## Next` row, a runnable but gated one a G, and H keeps only what the agent cannot run, with the reason. The definition is "The self-run test" in `_shared/decision-briefing.md` §1.

## [1.54.0] — 2026-11-20

### Changed

- **Run-cycle STEP 4 bounds structural improvements and guards test removal.** Improvements stay immediate and reversible, but are done only when the gain is measurable or the work at hand needs them, one structural change per commit, stopping when the measure stops improving; deleting, skipping or weakening a test goes in its own commit with the reason, never together with the change that made it fail.
- **`## Watching` holds an entry only while the move is still the other side's.** An entry written as "when the answer arrives" stayed in Watching after the answer had arrived (the tracker turn was already ours), so the next exhaustion count read "nothing startable" and the work started a cycle late. `handoff` now reads the tracker turn when it writes or carries an entry forward and moves an already-answered entry to `## Next`; `resume` does the same when it runs the due Checks and says the list was stale; `run-cycle` runs every Watching Check once before it declares the frontier exhausted and counts an answered entry as startable.

## [1.53.0] — 2026-11-19

### Added

- **Decided work belongs in the work lists.** The exhaustion table counts the rows of `HANDOFF.md` `## Next` and `ROADMAP.md`, so a decision that reached the decision ledger but never got a row there — "decided, nothing left to decide, nobody has started it" — was invisible to it: a project reported "no autonomous work left" for days while a confirmed first step sat in the ledger. `_shared/continuity-docs.md` §4 now says where such work lives (a row carrying the decision's id, put there when the decision is recorded) and that a reader who finds a carry-out with no row adds it and classifies it like any other row; `/iyu:resume` looks for it when it reads the lists, `/iyu:handoff` gives a still-open carry-out its `## Next` row in the same pass, and `run-cycle` rule 9(d) counts it among the rows judged before `FRONTIER-EXHAUSTED:`. The Stop hook's auditor still reads only the logs, `ROADMAP.md` and `## Next`; it cannot know where a project keeps its ledger, so the check is an instruction to the agent, not a gate.

- **`## Watching` — what waits on time or a third party no longer reaches the owner as an H.** `Waiting on you` held every blocked item in one shape, so an item the owner can do nothing about (a vendor ticket being processed, a registry catching up) was re-read as an H in every briefing. The test is who unblocks it: the owner's hand, decision or approval → Waiting on you (H / G / Q); time or a third party's processing, with a read-only command the agent can run and no owner act → a `Watching` entry (Check · Next check · Last seen · Raise when). `/iyu:resume` runs the due checks, keeps the entry if nothing changed and shows it as one count line (`Watching N — next check <date>`), raises it when its condition fires, and promotes it to Waiting on you if its check can no longer be run — the list cannot go stale in silence. `/iyu:handoff` writes the section; the shape and the test live in `_shared/decision-briefing.md` §1. The structural checks (`docs-lint.sh`) do not read the section yet.

## [1.52.0] — 2026-11-13

### Changed

- **`/iyu:resume` ends on one coded briefing card.** Step 6 listed what to present but not how, and
  sessions produced dozens of different layouts; owners spent their first reply asking for the part they
  act on (the decisions and approvals, each with a recommendation) and answered with a bare "approve all"
  whose reach was ambiguous. The card has a fixed order — State, **Q** to confirm, **G** to approve, **H** to
  provide, **D** decided by me, **C** code / **N** non-code work (each row `[auto]` or `[after Gn]`) — numbered
  per briefing with the durable id beside it. Every `G` row states what a yes opens, and the reply grammar
  keeps "adopt all" from opening any gated act. Layout, row shapes, guards and an example:
  `resume/references/briefing-format.md`.

## [1.51.0] — 2026-11-12

### Added

- **`/iyu:walk` — measure a product from its users' purposes, not its feature list.** Stage
  scenarios, the evaluator, the goal-gap review and dogfooding all drive the real product, but in
  each the session that picks what to try already knows the build, so the list drifts toward what
  the build does, and nothing re-walkable is kept. `walk` sets **missions** (a situation, a trigger,
  an observable goal, expectations, variations — no screens or commands) for 3–5 personas through a
  **blind setter**: `walk/scripts/set-missions.sh` runs a separate model call in an empty temporary
  directory with no tools, no settings sources, no MCP servers and the setter brief as its whole
  system prompt, fed only the project's quoted statement of purpose. A **walker** subagent then tries
  each mission and variation on the running product as that person would (source only after a
  verdict, to name a cause) and is the only writer of verdicts — `achieved`, `friction`, `blocked`,
  `absent`, `unverified`. The skill routes every finding: defects to issue drafts, gaps to the open
  stage, `parking.md` or the roadmap, contract concerns to the owner. Missions live in
  `<root>/missions/`, a contract artifact like `<root>/stages/`, defined once in
  `_shared/missions.md`; they are deliberately **not** a stage pass condition. Pinned by the
  `walk-requires-purpose` eval and `scripts/walk-setter-dryrun/`.

### Fixed

- **The Stop hook counts a run across every `cycle-logs/` directory it wrote to.** In an umbrella
  whose submodules number their cycles independently, one run leaves logs in several directories;
  the hook read the directory holding the newest log only, so a run that had spent its budget was
  told "0 of N complete" (or N-minus-some) and sent back to work. A log now belongs to the run when
  it sits in the newest directory at or above `Start:`, or when its own header carries the run's
  `Start:` and `Budget:`; completed logs are summed over all directories, and a `RUN-SUMMARY-*.md`
  beside any of them satisfies the report check. When the run's completed cycles sit only in other
  directories, the latest of them is the most recently modified one (and there is no "previous" log
  for the audit). Two fixtures pin this (`v-` budget reached, `w-` mid-run count). A single-directory
  repository behaves as before.
- **A project can decline a roadmap line, and the audit reads it as decided.** A project whose own
  documents say it builds only what someone receives has roadmap lines it has judged not worth doing;
  the exhaustion audit counted them as unstarted phases, so a run could not stop and filled its
  budget with work the project had ruled out. A line that opens with `✗` and states both the clause
  of the project's own documents that rules it out (the ground) and a reopening condition now counts
  as done for the audit and for `resume` (`continuity-docs.md` §4). The ground is what keeps it a
  decision: effort, low expected return, few users and place in the order are not grounds, and an
  audit prompt says so. Two fixtures pin it, checked against the real auditor model too.

- **The hygiene pass checks the links of the files it moves content into.** Moving a section out
  of `ROADMAP.md` into another directory (`plans/`, an archive) leaves its relative links written
  for the old location, and `L07` only read the four continuity docs, so dozens of broken links
  survived until a later cycle found them by hand. `docs-lint.sh <root> [file...]` now link-checks
  every `[file]` the pass names (resolved from the file's own directory, link check only — no
  budgets) and the `HISTORY-ARCHIVE-*.md` / `STRANDS-ARCHIVE-*.md` archives automatically;
  `continuity-docs.md` §3 step 7 says to name the files the pass wrote. Three fixtures pin it.

## [1.50.1] — 2026-11-12

### Fixed

- **A release grant covers the acts it names.** 1.50.0 let a run read a standing declaration in the
  project's instructions as a release grant, and a grant opened the run-end release review, which
  can publish. A project that declares only a standing *push* would have had that read as
  permission to release. `release-cadence.md` §5 now separates the two: a push-only grant — typed or
  standing — pushes the run's verified commits and holds every package; only a grant that names the
  release opens "release once", and a declaration that does not say which is push-only.

## [1.50.0] — 2026-11-12

### Added

- **Goal-gap review: a run looks from the goal back to the product before it calls the frontier
  exhausted.** STEP 5 derives the next scope from what the cycle just built, so it only ever finds
  the neighbours of recent work; runs ended on `FRONTIER-EXHAUSTED:` with budget left while the
  product still fell short of what it is for, and the gap came back by hand as a new prompt. Now the
  first dry STEP 5 of a run writes `FRONTIER-OPEN: goal-gap review [autonomous]`, and the next cycle
  reads the goal in the project's own words (the stage contract when there is one, else scope
  document, README, roadmap direction, mock), walks the running product as a first-time user, and
  lists the observed gaps. Gaps inside the declared role become `ROADMAP.md` phases (L1,
  provisional, listed in the End-of-Run Report with how to reverse); new directions stay proposals.
  The exhaustion token gains a `goal-gap: cycle <NN> — …` note and the Stop hook sends back a claim
  without it. New dry-run fixture `u-exhausted-no-goal-gap-block`.
- **Standing tracks in `ROADMAP.md`** (`continuity-docs.md` §4): work measured against a gate rather
  than finished — a benchmark level, lifecycle coverage, site quality. A track below its gate is a
  remaining phase, and an empty startable list means "refill it", not "done".

### Changed

- **`backlog-discover` adopts what is grounded and in role, and proposes the rest.** It used to
  write every finding to a proposal and never touch `ROADMAP.md`, on the grounds that discovery is
  external and speculative. Part of what it finds is neither: a promise the product does not keep, a
  dependency past end of life, a quickstart that fails on a clean clone. P9 now adopts an item when
  its evidence is an observation of this project (증거 강도 ≥ 3), the derivation gate classes it
  autonomous-eligible, and P6 placed it in 지금 — the bar `run-cycle` already applies to work it
  derives itself. Adoptions are provisional and reported with how to undo them; outward-looking and
  speculative findings still wait for a human. `--propose-only` restores review-everything. This
  replaces the former rule 1 ("No auto-merge, ever").
- **`charter` drafts the whole contract before it asks, and gives a UI stage a design target.**
  Asked topic by topic with a recommendation attached, an owner takes the recommendation nearly
  every time, so the interview was confirming more than eliciting. `charter` now writes the draft
  `stages.json` first and asks only what the owner alone has: the draft's guesses, the calibration
  scores (offered on the plain scale, no option marked recommended), irreversible or externally
  owned decisions, and what they want changed. A stage with a user-facing surface and no mock gets
  its target screens made first — as the finished product should look, not as the build can manage
  today — and they serve as the calibration samples. The owner still signs.
- **`run-cycle` opens the session itself when no `resume` ran.** A run started cold applies
  `resume`'s steps 2–5 in Preparation — grounding the handoff, reordering, settling flagged decisions
  as provisional — and continues, so one command starts the work. A release grant may also be
  declared as standing in the project's own instructions instead of being retyped per run.
- `handoff` and `resume` scope the goal-gap review as the next step when nothing startable is left,
  and still name `backlog-discover` for the outward-looking lanes.

### Fixed

- **The early-termination audit reads the handoff's `## Next`, not only the roadmap.** A run takes
  its opening scope from `HANDOFF.md` when one exists, but the `FRONTIER-EXHAUSTED:` audit was handed
  only the two newest cycle logs and `ROADMAP.md`. A project that keeps its work list in the handoff
  — or has no roadmap at all — gave the auditor nothing to check against, so an unstarted `## Next`
  item never counted against the claim. The hook now resolves `HANDOFF.md` beside the roadmap and
  the auditor judges its `## Next` items by the same reasons as roadmap phases; rule 9(d) names both.
  New dry-run fixture `t-exhausted-handoff-next-block`.

## [1.49.1] — 2026-11-06

### Changed

- **`issue-triage` describes what it does and when, instead of listing trigger phrases.** The list
  overlapped `mindset` ("is this in scope") and invited matching on wording. Trigger evals pass on
  sonnet and haiku, including a new `issue-triage-fires-short` case that uses a phrase the old list
  carried.
- **`resume` no longer reads as discouraging research.** "not new research" meant "not discovering
  new work"; it now says so, since its own grounding step researches.

## [1.49.0] — 2026-11-06

### Added

- **Goal-bound delivery: `charter`, `drive`, `accept`.** `run-cycle` derives each cycle's scope from
  the last cycle's output and may end when nothing is left, so a product could reach "backlog
  exhausted" without ever reaching a state anyone had defined as done. Three new manual skills add a
  goal-bound path and leave `run-cycle` untouched. `/iyu:charter` interviews the owner and writes a
  **stage contract** — an ordered ladder of stages that each work on their own, with scenarios an
  observer can watch, a rubric with thresholds calibrated on the owner's own scores, a claims ledger
  (`goal → first → works`), the owner decisions that could block each stage (collected up front), and
  the seam between mock/UI and core. `/iyu:drive` pushes the open stage to that bar one failing
  scenario at a time and ends only when the stage passes or needs something only the owner can supply
  (a measured stall rule; one question with evidence). `/iyu:accept` dispatches an independent
  evaluator subagent that drives the running build; only the evaluator writes `passes`, claim states
  and `status`, and `drive` calls it when a round claims a new pass rather than after every edit. The contract (`<root>/stages/`) is defined once in `_shared/stages.md`; it is a
  contract artifact, not a continuity doc, so `docs-lint` does not read it. `resume`, `handoff` and
  `backlog-discover` gained a short clause each that applies only while a stage is open. Behavior
  evals (tag `stages`) cover the guard paths — no contract, and charter interviewing rather than
  building. **Known gaps:** `drive` has no Stop hook in this version, and the evaluator-on-a-running-
  build path and the full `drive` loop have no eval yet.

### Fixed

- **Stale facts the skills contradicted themselves on.** References to skills and flags that no
  longer exist (`issue`, `pr`, `run`, `--no-research`, `--quick`, `Bash(gh *)`) are gone; activity
  and row counts that no longer matched the `backlog-discover` schema and symptom table are no
  longer stated as numbers; the same-day `telemetry-az` report rule and the sections `resume`
  writes now match their definitions; a dangling step reference in `handoff`, a borrowed status
  label in `backlog-discover` and an off-scale alignment level in a `mindset` example are fixed;
  `handoff` states current behavior instead of comparing with an earlier version.

## [1.48.0] — 2026-11-04

### Added

- **A strand that nothing advances leaves `## 진행 중`.** `STRANDS.md` moved an entry out of
  `## 진행 중` only when a later unit named a different strand, so a strand that ran once and was
  never named again stayed there for good — and the two `backlog-discover` symptom rows that read it
  (`strand-deepening`, `dormant-strand-review`) had nothing to compare against or never fired.
  `handoff` now settles every entry that has been untouched for more than 14 days (the newer of its
  `최근` date and the new optional `확인` date): graduate it, stop it into `## 중단됨` with a
  `재개 조건`, or keep it with a dated one-line reason. The age counts from that act of looking, not
  from an edit, so a bulk rewrite of the file does not restart it. `docs-lint.sh` reports the
  entries that hit the threshold as `L11` (warn class); new dryrun fixtures `l11-stale-strand-warn`
  and `l11-confirmed-strand-pass`.

## [1.47.3] — 2026-10-31

### Fixed

- **The `FRONTIER-EXHAUSTED:` audit judges which reasons count for parking a phase.** The auditor was
  told to judge the reason, not the label, but not which reasons are not reasons, so a run could park
  startable work as a pending decision for its size or lack of user benefit, or as blocked on a
  person's check of the finished result, and pass; only the next `resume` caught it. The audit prompt
  now names them: how much work it is, no user-visible benefit, a breaking change below 1.0, and a
  condition on closing or approving the work (as opposed to what its start waits on) never account
  for a phase. `run-cycle`'s self-unblock check (step 5) says the same from the run's side. New
  hook-dryrun fixture `s-exhausted-reason-categories-block`.

## [1.47.2] — 2026-10-25

### Fixed

- **Roadmap order is no longer read as blocking.** A front phase waiting on a person or an outside
  party used to hold every later phase back: a later, independent phase could be parked as a pending
  decision only for coming later in the order, the run ended on `FRONTIER-EXHAUSTED:` with budget
  left, `handoff` copied only the blocked front of the roadmap into `## Next`, and `resume` then
  recommended discovering new phases. Now:
  - `_shared/continuity-docs.md` §4 states it once: each remaining phase is done, blocked (what it
    waits on named), a design question (level and question stated) or startable, and «later in the
    order» is none of the first three. A phase that is only a direction is startable as decomposition;
  - `## Next` descends the roadmap past blocked phases until it holds startable work, keeping the
    blocked ones listed as waiting (`handoff`); a run's Preparation falls through to the roadmap when
    every `## Next` item is blocked;
  - `run-cycle`'s termination test and the Stop hook's exhaustion audit require that classification
    and judge a parked phase by its reason, so a cycle that only relabels a phase to answer an audit
    finding no longer passes; the hook's block reason says the order is not a reason to park;
  - `resume` scans the roadmap for startable phases when `## Next` is empty or wholly blocked, flags
    their absence from `## Next`, and names `/iyu:backlog-discover` only when none is left;
  - `backlog-discover` decomposes a not-started direction-level phase (`roadmap-decomposition`)
    ahead of proposing new phases.
- `scripts/hook-dryrun/` asserts what the stub auditor is asked (`promptContains`); new fixture
  `r-exhausted-order-park-block`.

## [1.47.1] — 2026-10-23

### Fixed

- Reference files follow the skill authoring guidance: the two long references without a table of
  contents (`run-cycle/references/run-level-procedures.md`, `_shared/release-cadence.md`) now open
  with one, and `backlog-discover`'s scoring rubric no longer links on to another skill's reference
  (references stay one level deep from `SKILL.md`) — it names the P5 score it reuses instead.

## [1.47.0] — 2026-10-21

### Changed

- **A run's release review no longer releases on every run.** It judged one thing — is the batch
  closed — and when no gate stood it cut one at run end from the run's own work, which is closed by
  construction. A loop running several times a day therefore released several times a day. Now:
  - the gate is fixed at run start (the inherited marker, or a cut for the surfaces the run is about
    to change) and recorded in the first cycle's Re-plan; the run may widen it, not narrow it, and a
    gate first cut at run end is handed over instead of judged;
  - the change needs a named receiver — a waiting consumer, a pin it unlocks, a defect in the
    released version; "finished" is not one;
  - a declared minimum interval is counted per package from its last regular release. A blocked
    consumer or a defect in the released version releases past the interval and the batch.
  The review records which check held a release, and `handoff` carries it into the marker (with the
  earliest date for an interval). `ship`'s Step 0 checks the interval and the receiver too.

## [1.46.0] — 2026-10-20

### Fixed

- **The Stop hook no longer dies when a run ends without its report.** The report instruction wrote
  `$start–`; under a UTF-8 locale bash read the en dash's first byte as part of the variable name,
  failed on `set -u`, and the block went out with an empty instruction. The name is braced now.
- **`docs-lint.sh` counts characters on every awk.** It relied on `C.UTF-8`, which macOS lacks, and
  macOS awk counts bytes in every locale anyway, so `L01` budgets fired early on non-ASCII text and a
  leading BOM was never stripped. The script now runs awk on bytes (`LC_ALL=C`) and counts UTF-8
  characters itself; finding snippets are cut on a character boundary.

### Changed

- **`run-cycle` sizes its checks to the change instead of re-running everything each cycle.**
  STEP 3 used to say "run the project's test suite, linter, and build" — in a long run that is the
  same few hundred tests every cycle, whatever changed. A cycle now runs the build/lint and the tests
  the change reaches (none for a text-only change); a broad change — public contract, build
  configuration, dependency versions, cross-module refactor, concurrency, security path — widens to
  the affected projects' full suite, and an unclear reach widens too. Unchanged code is not re-run,
  fixes re-run the failing tests first, and heavy checks (E2E, browser, benchmarks, model calls, a
  dev stack) run only when their surface changed. The log records the range run and what was left
  out; a suite that cannot run in parts, or a flaky test, is a defect. "Evidence, not assertion" is
  unchanged — the evidence is the output of the range the change needed.
- **`ship` requires the full set before a release.** Step 2 now runs the full suite, build, lint and
  the project's integration/E2E checks; a scoped run from a cycle does not count. The run's
  release-readiness block names what no full run has covered since the last one, for `ship` to
  collect.

## [1.45.0] — 2026-10-18

### Added

- **The structural checks are a script: `_shared/scripts/docs-lint.sh <root>`.** It runs the
  `continuity-docs.md` §7 checks by code — completed items left in `ROADMAP.md`/`HANDOFF.md`
  (`L04`), incomplete `## Waiting on you` entries (`L05`), broken relative links (`L07`),
  live-window caps and `STRANDS.md` shape (`L10`), character budgets (`L01`) and gates older than
  14 days (`L08`) — and prints a verdict per code with file and line. It only reads, exits 1 only on
  an error-class violation, and reports anything it cannot judge as `UNCHECKED` rather than failing:
  a prose roadmap, a handoff in another format, a history without dated entries. `L06` needs reading
  and is always left to the pass. The hygiene pass, `handoff` step 3 and `run-cycle`'s hygiene now
  run the script instead of checking by eye; the error semantics are unchanged. `L01`'s file budgets
  are now stated in characters (60,000 · 30,000 · 12,000), and the handoff headings and
  `## Waiting on you` field labels the script matches are literal English tokens (§5).

### Changed

- **The hygiene pass now ends with structural checks, and `handoff` will not finish on an error.**
  The continuity docs already had ceilings — a 30-entry `HISTORY.md`, a 10-entry `## 완료·졸업`,
  a `ROADMAP.md` free of completed work — but nothing checked them, so they were passed one entry at
  a time. `continuity-docs.md` §7 defines stable codes: error-class checks (no completed item left
  in `ROADMAP.md`/`HANDOFF.md`, every `## Waiting on you` entry complete, relative links resolve,
  live-window caps and `STRANDS.md` shape) must be fixed before `handoff` commits; size budgets, a
  restated fact that disagrees with its home, and gates older than 14 days are warnings. Budgets are
  in characters, not lines. `run-cycle` runs the same checks each cycle and never stops on them; a
  check that cannot be evaluated counts as passed and is reported as unchecked.
- **Each kind of fact has one home** (`continuity-docs.md` §2): remaining work in `ROADMAP.md`,
  what waits on a human in `HANDOFF.md`, decisions in the project's decision ledger when it keeps
  one (otherwise `## Decided this session`), strands in `STRANDS.md`, completed work and versions in
  `HISTORY.md` or the project's release record. Other documents cite or link.
- **`## Waiting on you` entries carry `Registered` and `Blocks`.** `handoff` writes both and keeps a
  carried entry's original date; `resume` adds `Default` (what stands without an answer) and
  `Meanwhile` (what proceeds — never the gated act). Decision-class flags stay unbriefed.
- **A `STRANDS.md` entry is one line.** Progress written beneath an entry is a chronology that
  belongs in cycle logs and `HISTORY.md`; the checks relocate such lines to the strand archive.

## [1.44.0] — 2026-10-17

### Changed

- **A release grant given to `run-cycle` is permission for the run's end, not for each cycle.**
  Cycles are self-contained, so every cycle's end looked like a phase boundary, and a run invoked
  with "push+ship approved" could release once per cycle — the most expensive cadence for consumers
  and for whoever operates the release. Now cycles never release on a grant, except for a defect
  users are hitting now or an external window that closes before the run does (the cycle log names
  which). After the end-of-run commit, a single **release review** releases once if the release
  batch is closed; otherwise the open gate is handed over through `/iyu:handoff` — the release
  marker goes into `## Next`, and the act waits on the owner (the next run's grant, or `/iyu:ship`).
  In the budget's final cycle, a run holding a grant prefers scope that closes the open batch.
  `/iyu:ship` remains the explicit instruction to release.
- **A deferred release now waits on a frozen batch, not on the live backlog.** Read against the
  whole backlog, "is anything left on this surface?" either never clears on a long project or clears
  after every unit of work. `release-cadence.md` §2 now cuts the gate as the items known when the
  release is deferred; later discoveries go to the next batch (except regressions of this batch), and
  a marker already written down is judged as-is rather than re-cut. `handoff` and `ship` read the
  same gate.

## [1.43.1] — 2026-10-04

### Fixed

- **The `run-cycle` Stop hook could resume long-finished work after a run had ended.** Once a run
  was over and the human had moved on to other requests, ending a turn could be blocked with an
  instruction to continue a scope that an early cycle log had named long before. Two causes,
  neither fixable in the prompt: the hook was a model that found logs with `Glob`, which returns at
  most 100 files, so past 100 logs it could not see the newest one and read an old, header-less log as
  this run's; and its check for "the human has taken over" was a model reading the transcript, which
  it could skip. The hook is now a script, `skills/run-cycle/scripts/stop-gate.sh`
  (`type: command`): who is driving, which log is newest (by number, across any number of logs),
  the budget, the completed count, the frontier token, `HUMAN-NEEDED:`, and the report check are
  decided deterministically from the files. A run whose report covers its `Start:` is recognized as
  over even when the transcript cannot be read, and a newest log without a `Budget:`/`Start:` header
  no longer stands in for this run unless the run is visibly driving.
- **An early `FRONTIER-EXHAUSTED:` is still audited, by a reader the run does not control.** It is
  the one judgment that needs reading: the script hands the claim, with the latest log, the one
  before it, and `ROADMAP.md` as resolved absolute paths, to `claude -p` with only read tools, and
  blocks if work plainly remains unparked — a backlog phase, a scope named in the log, or a ledger
  entry dropped between the two logs. The audit runs at most once per run end instead of a model run
  at every turn end, and if it cannot reach a verdict (no `claude` on `PATH`, no answer) the stop is
  allowed and the user is told the claim went unaudited.
- **A block that keeps a run going names the next step precisely**: the cycle to continue when its
  stub is already open, or the header of the stub to open, and for a missing report its absolute path
  with the exact `Run: cycles {Start}–{last}` line filled in.
- Shell scripts are checked out with LF line endings on every platform (`.gitattributes`), since the
  plugin installs by `git clone` and a CR breaks `sh`.

### Changed

- `scripts/hook-dryrun/` tests the script directly and deterministically, with the auditor replaced
  by a stub; `-LiveAudit` runs the real auditor on the fixtures that reach it. New fixtures cover a
  finished run followed by unrelated turns (with and without a readable transcript, beyond 100
  logs), the audit passing, failing, and giving no verdict, a run that has not opened its stub, a
  first cycle still in progress, and a run-fatal `HUMAN-NEEDED:` without a report.

## [1.43.0] — 2026-10-03

### Changed

- **Reversible structural improvements are self-decided (L1), not proposed.** `run-cycle` STEP 4 no
  longer parks refactoring candidates as "proposals for human decision": a change inside the
  repository is reversible until it is published, so it is judged on the decision lenses, done this
  cycle or scheduled as the next (or as a roadmap phase when it spans several), and recorded in the
  Decisions Ledger for confirmation or reversal. A structural defect the current work can only route
  around is fixed at the root in the same cycle. The cycle log's `Structural Improvement Proposals`
  line becomes `Structural Improvements` (done or scheduled, with reason). The value ladder's
  execution guard follows the same rule: size decides staging, reversibility decides autonomy.
- **L2 is defined by the act, not the edit.** `_shared/decision-lenses.md` now states that the
  human gate sits on acts that leave the repo — push, publish, a major-version bump, changing a
  contract published at 1.0+ — and never on the size of a change. Pending Human Decisions holds only
  those, irreducible lens conflicts, owner-only scope, and discussion-class emergent candidates; a
  breaking change before 1.0 is L1.
- **The emergent-scope derivation gate uses the same line.** A candidate is autonomous-eligible
  unless it carries a trade-off only the owner can weigh; a reversible trade-off inside the
  project's declared role is decided and recorded rather than routed to a proposal
  (`run-cycle` STEP 5, `_shared/continuity-docs.md` §4).
- **Request count, effort, and breaking-ness are no longer scoring inputs.** The philosophy
  dimension *User Base Impact* now scores how widely a request's root cause is shared; request
  counts and reactions are evidence for that reading, not the score. "Breaking change" is removed
  from the red-flag reductions and read by version stage instead (pre-1.0: ordinary, released as a
  minor; 1.0+: reported as a version decision). "Maintenance burden" means complexity the design
  leaves behind, not the effort to build it.
- **Feasibility in the triage matrix means real blockers, not effort.** LOW now requires a named
  prerequisite (an open design decision, an unavailable external dependency, earlier work on the
  same surface); large aligned work is staged rather than deferred. The DEFER example and response
  template use the blocker as the resume condition instead of votes, surveys, or sponsorship.
- **`backlog-discover`**: a breaking item is an ordinary minor-scale item before 1.0 and a version
  decision only at 1.0+; an item whose cost comes from size alone is decomposed, not marked
  `Discussion 필요`.
- **`mindset`**: Constitution principle 1 is renamed *Thin Layer (harness-native)* and states that it
  governs the plugin's relationship to the harness, not how much code a change may touch. "Scope
  discipline" becomes "Finish what you take on" — split a large solution into stages rather than
  shrinking the goal into a workaround.
- A "do nothing / defer" option in a decision briefing now states what it leaves standing as its
  cost, and deferred matches in pattern detection each carry an issue entry and a concrete reason.

## [1.42.0] — 2026-09-27

### Added

- **Session-boundary inbox check** (`_shared/continuity-docs.md` §6). Work filed in an external queue
  was seen only by `/iyu:resume`, so a session that went straight to `/iyu:run-cycle` and closed with
  `/iyu:handoff` handed over a `HANDOFF.md` that never mentioned it. When the project's instructions
  define how to query an external inbox, `resume`, `run-cycle` Preparation, and `handoff` now run it
  and record the result, including "nothing new"; `backlog-discover`'s `issue-community` reads the
  same definition. No tracker is named, and nothing happens without a definition.

- **Trigger eval suite** (`plugins/iyu/evals/`, run with `claude plugin eval`). One case per
  model-invoked skill (`issue-triage`, `mindset`, `handoff`, `resume`) checks it is chosen for a request
  that does not name it, and one checks a general question loads none of them.

### Changed

- **`/iyu:run-cycle` ends every run by invoking `/iyu:handoff`.** After the End-of-Run Report and the
  commit, the run hands off itself, so the everyday loop is `run-cycle → /clear → resume → run-cycle`
  with no manual step. The report's deferred decisions become flagged entries in `HANDOFF.md`, and
  its self-made ones become "Decided this session" entries.
- **`/iyu:handoff` is a checkpoint, not only a closeout.** It can run mid-session — before `/clear`, a
  topic switch, or when the context is getting long — and says exactly where half-done work stopped.
  Every handoff ends by pointing at `/clear` → `/iyu:resume`. `STRANDS.md` counts each unit once, so
  repeated handoffs on the same day and a handoff that closes a run do not inflate a strand's count.
- **`version` and every other per-plugin field live only in `plugin.json`.** The marketplace entry
  carried copies; the official docs say not to set `version` in both, and an entry's display fields
  silently override the manifest's (the entry's `homepage` already differed). `plugin.json` gains
  `displayName`, a shorter `description`, and on-topic `keywords`. `ship` and `run-cycle`'s
  release-readiness check no longer ask for a version on the marketplace entry.
- **`run-cycle` moves between cycles without ending its turn.** Claude Code ends a turn after eight
  consecutive Stop-hook blocks, so a run that stopped after every cycle was cut short with no report.
- Reference files over 100 lines open with a contents line, and the two references that were reached
  only through another reference are now linked from the skill that needs them.

### Fixed

- **`mindset` now triggers.** Its description named an attitude rather than what it does and when, and
  the new trigger eval showed it was never chosen (0/3). Rewritten as what it does plus when to use
  it: 3/3, with no loading for a general question.
- **The Stop hook lets an unrelated turn end once the human has taken over.** The hook stays
  registered for the rest of the session; after the human typed a new request, it still blocked every
  turn to continue the run. It now reads the human's latest message from the transcript and allows the
  stop when that message is not the `/iyu:run-cycle` invocation. When the transcript cannot be read,
  the check is skipped.
- **`STRANDS.md` sections are found by their heading lines only.** An entry inserted after the first
  occurrence of `## 진행 중` could land inside a header note that merely mentioned the section name,
  producing a duplicated heading. The update now anchors on the heading line and first checks that
  each of the three headings occurs exactly once — reporting, not repairing, when one does not.
- **`backlog-discover`'s onboarding/DX symptom counts unresolved issues only.** Counting `closed/`
  made the row permanently true in any repo that moves issues instead of deleting them. Matched
  filenames are now cited in the diagnosis.
- **`backlog-discover`'s P1.5 coverage floor reads each activity's `lastRunUtc`.** It read
  `history[].selected`, which records only P2's picks, so activities run by cadence or the dry-backlog
  ladder looked absent and the floor fired almost every run.

- **The `run-cycle` Stop hook no longer writes.** It is an auditor, but nothing said so, and agent
  hooks have no setting that removes write tools. A hook was observed replacing a same-day
  `RUN-SUMMARY` with its own audit text, deleting the earlier run's block. The prompt now opens by
  forbidding any file change; a missing report is the run's to write.
- **A same-day second run is recognized.** The hook read only the first `Run:` line of a report, so a
  run that appended its block below an earlier one was told to write the report again. It now
  searches the whole file.
- **The newest cycle log is chosen by the number in its name**, never by string order or modification
  time, and an in-progress stub counts. Frontier and ledger checks read the newest *complete* log of
  this run, so a block no longer cites a stub for lacking the sections it has not written yet.
- **An existing report is no longer reported missing.** The hook searched with a pattern that
  included the `cycle-logs/` directory; in a headless session such a pattern can match nothing even
  when the file exists. It now searches the log directory itself for the file name. The only thing it
  compares is the report's cycle range against the run's start — never a filename or `ended` date.
- **A run with work left is told to keep working, not to write its report.** With budget and an open
  frontier remaining, the hook could run the report check anyway and answer "write the report, then
  the run may stop". A block for remaining work now ends the check there.
- **The missing-report path is absolute** — built from the hook input's `cwd` — instead of sometimes
  coming back relative.

## [1.41.1] — 2026-09-24

### Fixed

- **Continuity root no longer anchors on a directory that merely shares a name.** Rule 1 of
  `continuity-docs.md` §1 matched `cycle-logs/`, `backlog-discovery/`, and `telemetry/` by name, so a
  source package called `telemetry/` became the root and the next skill would have written a second
  `ROADMAP.md` inside it. An anchor now counts only when it holds the files its skill writes
  (`cycle-*.md`, `state.json`/`INDEX.md`/`proposal-*.md`, `config.json`/`TREND.md`/`report-*.md`).
  A new conflict guard reports, instead of silently following, a rule-1 pick whose parent has no
  continuity docs while they exist elsewhere.
- **Same-day re-runs no longer overwrite the earlier run's output.** `backlog-discover` and
  `telemetry-az` write `…-YYYY-MM-DD-{k}.md` from the second run of a date on; "most recent" is read
  from `INDEX.md`/`TREND.md` order, not from filename sort (a `-2` file sorts before the plain one).
  `backlog-discover` item ids continue `nn` from the same date's `lastItemSeq` instead of restarting
  at 01, so ids stay unique within the date.

## [1.41.0] — 2026-09-18

`/iyu:resume` briefed decisions well but still handed them up as "which option?" and waited — the
behavior a capable employee opening the day avoids. It now decides, and asks the owner only for what
it genuinely cannot supply.

### Changed

- **`/iyu:resume` pre-decides.** A recommendation becomes the provisional decision, recorded in
  `## Decided this session` at once with its "to correct" line and presented for correction, not for
  an answer. Deciding is separated from acting: an act the central policy gates on a human (push,
  publish/release, GitHub issue registration, major bump) still never runs on silence, but only the
  act waits — as a resource-blocked entry whose missing resource is the owner's approval.
- **Criterion requests replace open questions.** When a decision won't settle after bounded research
  — an irreducible lens conflict, or a criterion that is ambiguous or contradicts common sense (new
  cause (d) in `decision-lenses.md`) — the owner is asked to confirm a proposed criterion, and resume
  decides under it meanwhile. After resume, "Waiting on you" holds only external blockers,
  owner-gated acts, and criterion requests.
- **Overrides tune the criteria.** When the owner picks against the recommendation, resume applies
  the pick and asks which criterion should be revised (or whether it was a one-off); a confirmed
  revision is queued as a non-code `## Next` item to persist it.
- `decision-briefing.md` gains a third entry shape (criterion request) and narrows "silence is not
  consent" to acts; `handoff` flags decisions for resume to decide and carries unanswered criterion
  requests over; `run-cycle`'s End-of-Run report states its recommendations as provisional decisions.
  Resume's rationale moved to `resume/references/rationale.md`.

## [1.40.0] — 2026-09-17

`/iyu:run-cycle` never listed `Agent`/`Task` in its `allowed-tools`, so every attempt to delegate a
step to a subagent stalled on a mid-cycle permission prompt — a native Claude Code feature the skill
effectively fenced off, and a direct hit on rule 1 ("no interruptions within a cycle").

### Added

- **`/iyu:run-cycle`** now pre-approves the `Agent`/`Task` tool (both names, for compatibility across
  the Claude Code versions this skill runs on — the tool was renamed `Task` → `Agent` in v2.1.63) and
  documents where delegation actually pays off: a step whose raw tool output doesn't need to persist
  in this run's context — STEP 1's codebase survey/research, a STEP 3 verification run — is a
  candidate; STEP 0 and STEP 5 stay in-thread since they need this run's accumulated judgment.
  Delegation is optional per step, not a default.

> Note: 1.38.0, 1.39.0, and 1.39.1 shipped without changelog entries — git log is the record for
> that gap; not backfilled here.

## [1.37.0] — 2026-08-31

`/iyu:handoff` used to describe the session's end state without changing it — rule 3 explicitly
forbade committing, on the theory that the human should decide when a commit happens and might want
the handoff diff visible while deciding. In practice this left the working tree dirty at the end of
nearly every session: this session's own edits, whatever the handoff itself just wrote (`HANDOFF.md`,
`ROADMAP.md`, `HISTORY.md`, `STRANDS.md`), and any pre-existing uncommitted leftovers from a session
that never got that far, all sat uncommitted with no record of why.

### Changed

- **`/iyu:handoff`** now commits toward a clean `git status` as its last step, after the continuity
  docs are in their final form. In scope: this session's work, pre-existing uncommitted changes that
  predate the session, and the handoff's own doc edits, grouped into logical commits per the
  project's own message convention. Out of scope, unconditionally: pushing, and opening a PR — those
  stay the human's call regardless of how clean the tree ends up. A change the skill cannot
  confidently attribute (unfinished work, an ambiguous partial edit) is left uncommitted and named in
  "State of play" instead of guessed at.

## [1.36.1] — 2026-08-28

`decision-lenses.md`'s "irreducible conflict" escape hatch covered only one reason a recommendation
can't be formed — the five lenses disagreeing irreducibly. `/iyu:resume`'s decision briefings (and
`run-cycle`/`ship`, which read the same shared file) had no prescribed response for two other causes:
the lenses having nothing to read against because the missing fact lives outside the repo, or because
the project itself has never established a convention or stated identity for this kind of call —
both risked a recommendation that was really a fabricated preference stated with confidence.

### Fixed

- **`decision-lenses.md`** now names three distinct no-recommendation causes — value conflict
  (unchanged), missing external information, missing internal anchor — each with its own prescribed
  response instead of one generic "say so". `resume`/`run-cycle` point at a knowledge or convention
  gap; they never fill it themselves (no `WebSearch`, and filling it would cross `resume`'s
  known-work-only boundary).
- **`decision-briefing.md`**'s recommendation part now names which of the three causes applies
  instead of a bare "lenses conflict, say so"; its resource-blocked entry shape now requires the
  *why* behind the blocker and the *concrete* unblocking step, not just their names.

## [1.36.0] — 2026-08-25

`STRANDS.md` exists to stop a big thread of work from being silently forgotten when a session jumps
to something else — but only `/iyu:run-cycle` ever wrote its transitions. Most sessions close via
`/iyu:handoff` instead (usage data: continuity-cleanup requests outnumber `run-cycle` invocations),
so on the majority path a finished strand was never graduated and a stalled one was never flagged.
Separately, `STRANDS.md`/`HISTORY.md` had no size ceiling, and `/iyu:backlog-discover` under-filled
the backlog on both breadth (quarterly/half-yearly lanes rarely fire in steady state) and depth
(nothing flagged an all-patch-scale run).

### Added

- **`/iyu:handoff` now writes `STRANDS.md` transitions**, the same procedure `/iyu:run-cycle`
  already applied per cycle — promoted to `_shared/continuity-docs.md` as the single source both
  skills follow, keyed to a generalized "unit" (a cycle or a closing session) instead of cycle
  numbers alone.
- **`STRANDS.md`/`HISTORY.md` archive instead of dropping.** Both keep a live recent window
  (`STRANDS.md`: 10 완료·졸업 entries; `HISTORY.md`: 30 entries); overflow rolls into numbered
  `STRANDS-ARCHIVE-{NN}.md` / `HISTORY-ARCHIVE-{NN}.md` files instead of being deleted. `## 진행 중`
  and `## 중단됨` are never archived.
- **`/iyu:backlog-discover` coverage floor**: if none of the 15 quarterly/half-yearly-tier
  activities ran in the last 3 recorded runs, the most-overdue one is forced due this run.
- **`/iyu:backlog-discover` 규모(scale) skew reporting**: the existing skew-reporting constraint
  (value/inquiry/temporal axes) gains a fourth check — a run whose future-facing items are all
  patch-scale (or absent) now says so explicitly, rather than silently passing as complete.

### Changed

- `/iyu:handoff` names `/iyu:backlog-discover` as a bare pointer when `## Next` is empty after its
  own discovery pass — matching the wording `/iyu:run-cycle` and `/iyu:resume` already use — but
  never generates options or a recommendation there; that stays `/iyu:resume`'s job.

## [1.35.0] — 2026-08-19

Usage feedback: `/iyu:backlog-discover` was producing only 1-2 items per run, even on the exact
condition (an empty backlog) meant to trigger a fuller reassessment — the dry-backlog "deepen ladder"
stopped at the first lane that produced anything, and nothing tracked whether in-flight or interrupted
work was quietly stalling or drifting apart from the rest of the backlog.

### Added

- **`STRANDS.md`**, a new continuity artifact tracking which dominant strand of work each cycle
  serves, across sessions — written by `/iyu:run-cycle` every cycle, read by `/iyu:resume` (recent
  interruptions) and `/iyu:backlog-discover` (long-stale ones). Compressed by the existing
  continuity-doc hygiene pass; a strand only retires once a human reviews and accepts a
  `dormant-strand-review` verdict — nothing auto-retires.
- **Two new `/iyu:backlog-discover` activities**: `strand-deepening` investigates the surface around a
  strand that's stayed active without finishing; `dormant-strand-review` judges reignite /
  shrink-and-resume / retire for a strand that's stayed interrupted well past normal cadence.
- **A self-correcting temporal-axis balance check** (past/present/future), derived automatically from
  each activity's own nature rather than a manual tag, so the two activities above never crowd out
  vision-pulling ones like `vision-gap` or `working-backwards`.

### Changed

- **`/iyu:backlog-discover`'s dry-backlog trigger now forces a full four-lane sweep** instead of
  stopping at the first lane with material — an empty backlog is exactly the condition where search
  should widen, not narrow. Steady-state (cadence-driven) behavior is unchanged.
- **Every discovery proposal now requires all three horizons (now/next/later) populated or explicitly
  explained**, with the near horizon staying concrete and the far horizon allowed to stay directional.

## [1.34.0] — 2026-08-16

Usage feedback: `/iyu:resume` was proceeding straight into implementation once decisions were
answered, collapsing the boundary with `/iyu:run-cycle` it was designed to keep. Separately, it only
replayed `## In flight`/`## Next` as written, even when circumstances had visibly moved past what the
docs still assumed — leaving reprioritization, missing prerequisites, and questionable plan items for
someone to catch by hand.

### Changed

- **`/iyu:resume` no longer starts the work.** Step 6 ("Start the work") is replaced with a hard stop:
  the skill ends at a settled, confirmed scope and never proceeds into implementation on its own.
  Starting the work is a separate, explicit instruction or `/iyu:run-cycle`.
- **`/iyu:resume` now synthesizes instead of replaying.** Step 3 applies judgment to `## In
  flight`/`## Next` against current state (git log/status, `HISTORY.md` tail, recent memory): it
  proposes reordering when recorded priority no longer fits, derives prerequisites the plan is
  missing, and objects to items that no longer look reasonable — all as proposals, not silent edits.
  A proposal that rises to decision-class is briefed the same as a handoff-flagged one (step 4); a
  confirmed reorder is recorded in `HANDOFF.md`'s "Decided this session" for the next `/iyu:handoff` to
  apply to `ROADMAP.md` — resume still never writes `ROADMAP.md` directly.

## [1.33.0] — 2026-08-14

### Changed

- **`/iyu:resume` splits "In flight"/"Next" into 코드 작업 / 비코드 작업**, and feeds that split into
  step 4's reversibility read: a code decision defaults toward self-decide once a recommendation
  exists, while a non-code decision touching an action central policy already gates on a human
  (`git push`, a GitHub issue registration, a major-version bump, publish/release) stays briefed
  regardless of confidence — closing a gap where the "recommendable + reversible → self-decide" guard
  had no principled way to tell the two apart.
- **`/iyu:resume` points at `/iyu:backlog-discover` when `## Next` is empty**, mirroring the closing
  line `run-cycle`'s End-of-Run Report already writes when a run ends on `FRONTIER-EXHAUSTED:` with
  budget left. A pointer only — resume never invokes it, keeping the two skills' non-merging boundary
  intact.
- **`/iyu:resume` surfaces self-decided step-4 entries alongside the briefing** instead of silently
  proceeding — decision · trade-off · to correct, the same shape `run-cycle`'s End-of-Run Report part 3
  uses for its Decisions Ledger. Confirm-not-approval: it doesn't wait on a reply, but it gives the
  human a quick "anything different?" look at what got decided for them.

## [1.32.0] — 2026-08-13

Usage analysis found `/iyu:handoff` doing double duty: called at session close as designed, and again
at session open — manually, since nothing else read the docs it wrote and briefed what was left
undecided. Splitting that second use into its own skill fixes both the redundant re-derivation (a
full evidence-reconstruction + hygiene pass run against a session that had not started yet) and a
durability gap (a decision settled in conversation at session-open had no write-back path until the
*next* `/iyu:handoff` tried to infer it from a git diff that might not even show it).

### Added

- **`/iyu:resume` — opens a session from the files `/iyu:handoff` left.** Read-only against
  `HANDOFF.md`/`ROADMAP.md` (no git-log reconstruction, no hygiene pass, nothing migrated to
  `HISTORY.md` — that stays entirely `/iyu:handoff`'s job), it presents in-flight/next for
  confirmation and **briefs** every decision handoff only flagged: grounded options, the cross-lens
  read, and a named recommendation with what it locks in — the same four-part shape
  `/iyu:handoff` used to produce at close, now produced fresh at open instead. It is the one skill in
  the plugin whose entire point is to pause and wait for an answer, and the moment one lands it is
  written into `HANDOFF.md`'s "Decided this session" section immediately, not deferred to the next
  handoff's reconstruction. Safe to self-invoke on the same narrow bar as `/iyu:handoff` (a fresh
  session with no stated task and an existing `HANDOFF.md`), since it only reads and appends one
  decision record.

### Changed

- **`/iyu:handoff` step 6 now *flags* decisions instead of *briefing* them.** A decision-class entry
  in "Waiting on you" is one line naming the choice — no options, no cross-lens read, no
  recommendation generated at close time, where they would sit stale until someone actually acts on
  them. Resource-blocked entries (a missing credential, an access grant) are unaffected — that shape
  was always a fact, not a decision, so `/iyu:handoff` keeps writing it in full.
- **`decision-briefing.md` and `decision-lenses.md`** now name `/iyu:resume` as the briefing consumer
  in place of `/iyu:handoff` step 6; `/iyu:handoff`'s use of `decision-briefing.md` narrows to §1's
  entry shapes only.
- **`continuity-docs.md`'s artifact table** notes `/iyu:resume` as a (partial) writer of
  `HANDOFF.md` — its `## Decided this session` section only; every other document and section stays
  `/iyu:handoff`'s alone.

## [1.31.0] — 2026-08-11

`/iyu:handoff` was the only one of five command skills with no irreversible step (no commit, no push,
no implement), which made locking it to manual-only an unjustified exception under the plugin's own
reversibility bias.

### Added

- **`/iyu:handoff` can self-invoke.** Only on a concrete session-ending or doc-staleness signal,
  announcing before it touches a file; the other command skills stay manual since each carries an
  irreversible or human-only step.
- **`continuity-docs.md` §5 — output language follows the session.** Templates are shown in English
  because the files defining them are English, not as an instruction to write output in English;
  reports and continuity docs now match the session's actual language, with machine-matched tokens
  (`HUMAN-NEEDED:`, decision IDs, …) staying literal regardless.

### Fixed

- Reports and continuity docs were defaulting to English even in a non-English session — the
  templates' own English text was being reproduced instead of translated.

## [1.30.0] — 2026-08-07

The skills listed the owner's decisions as bare questions. A question hands the whole investigation
back to the person with the least context on the work that produced it — so all three decision
surfaces now hand up a **briefing** instead: options, a multi-angle read, and a recommendation.

### Added

- **`skills/_shared/decision-briefing.md` — the shape a decision takes when it goes up.** Read by
  **`handoff` step 6 · `run-cycle` End-of-Run Report part 2 · `ship` step 0** — the same trio that
  shares `release-cadence.md`. The four parts are constant; the carrier differs: handoff writes a
  `HANDOFF.md` section, run-cycle a `RUN-SUMMARY` section, and **ship asks interactively and waits**,
  which is why its briefing lands *in the question* rather than in a document.
- **Decision briefing in `/iyu:handoff` step 6.** "Waiting on you" now holds two distinct entry
  shapes rather than one blurred list:
  - **Resource-blocked** (a missing credential, an access grant) keeps the short blocker · what was
    tried · what would unblock it form. There is nothing to choose there, and forcing an options
    table onto it produces filler.
  - **Decision-class** carries four things: the decision in one line; **at least two options** with
    their concrete consequences (usually one of them "defer"); a **cross-lens read** of how the
    leading options differ; and a **recommendation** naming one option, its reason, and **what it
    locks in** — the irreversibility being what the owner is actually deciding about.
  The slots live in the `HANDOFF.md` output template, not only in the prose: the template is what
  gets filled in. The chat report carries them too, since compressing a briefed decision back into
  "needs your input" would undo the step.
- **`skills/_shared/decision-lenses.md` — the five co-equal lenses, defined once.**
  근본/정석/표준/세련/철학, with 철학 deferring to `mindset`'s four-dimension guide. Two consumers,
  two purposes: `run-cycle` rule 2.5 reads them to **self-decide** a reversible choice without
  asking, `handoff` step 6 reads them to **brief** an irreversible one. Which purpose applies is
  settled by reversibility before the file is opened. Irreducible cross-lens conflict stays an
  escalation signal in both.

### Changed

- **`/iyu:run-cycle`'s End-of-Run Report part 2 and `/iyu:ship`'s step 0 use the same shape.** The
  run's deferred L2 decisions are briefed at report time — a synthesis of ledgers that already
  exist; the per-cycle `BLOCKED-ITEM:` entry format is deliberately **unchanged**, since those
  entries govern termination and adding briefing work to the parking path would slow the run.
  `ship` step 0 now poses the release-timing trade-off as options + recommendation, and its report
  records which option was chosen.
- **Three guards keep the briefing from inverting the plugin's autonomy bias.** A polished
  escalation format is an incentive to escalate more, so: options must be **observed, not invented**
  (feasibility and cost come from what was actually read; unknown cost stays "unknown" with the
  command that would settle it); *having* a recommendation never makes an entry human-only — a
  recommendable **reversible** choice belongs under "Decided this session" (this guard applies only
  where the consumer has an autonomy path, not to `ship`, whose decision is irreversible by
  definition); and **an empty section is a valid, often preferable outcome** — if everything left can
  be carried autonomously, the answer is "None", and manufacturing a decision to fill the slots is
  worse than a blank section. Silence is not consent: nothing proceeds on a recommendation by
  default.
- **Personas made explicit where they were missing.** `/iyu:handoff` works like a capable **team
  lead**, `/iyu:telemetry-az` like a capable **analyst** — matching `run-cycle`'s capable employee
  and `backlog-discover`'s owner-manager, which already said so.
- Rule 2.5 in `/iyu:run-cycle` now links the shared lens file instead of restating the list. Behavior
  is unchanged; it is the extraction's second consumer.
- **Rationale moved out of `run-cycle` and `backlog-discover` into their `references/`.** A loaded
  skill's body is a recurring token cost, so instruction stays inline and explanation moves out —
  `run-cycle` gains a `references/design-rationale.md` (why cycles, the cycle-numbered-roadmap
  failure, why STEP 5 derives, the L0–L3 rationale, worked gate examples, the unscoped-`Bash` and
  logs-are-memory decisions) and `backlog-discover` appends the same kind of material to its
  existing one. Guidance that *counters a rationalization in the moment* — "'I would need X' is not
  evidence that X is absent", "assumed blockers are how a run stalls with budget left" — stays
  inline deliberately: for a discipline rule, the justification is the mechanism. No behavior
  changes; both files move further under the 500-line guidance (483→471, 489→475).

## [1.29.0] — 2026-08-07

Addresses the second gap the usage analysis found — 1,587 distinct release-related requests across
107 projects, with `bump version, commit, push` and `push, cicd tracking` repeating near-verbatim
250+ times — plus the scheduling problem underneath it.

### Added

- **`/iyu:ship` — take finished work out, and confirm it landed.** Version bump → commit → push →
  **watch the CI run to completion**, reporting the failing step if it fails. The watching is the
  part that usually gets skipped: a push whose pipeline failed twenty minutes later is not a
  completed release.
  - **Staged, because the stages cost differently.** `bump + commit` is local; `push` reaches the
    remote and spends CI budget; `publish` reaches consumers and cannot be undone. `--commit-only`
    and `--no-publish` stop at each boundary.
  - **Step 0 asks whether now is the moment.** It reads the remaining backlog first, and if
    unfinished work would touch the same consumer-facing surface it reports the trade-off and asks
    rather than deciding. Publishing is irreversible and the project's rhythm is the project's to
    set — the skill surfaces the judgment, it does not impose one.
  - Never bumps MAJOR. Never fix-and-retries a red pipeline — it reports the cause and stops, since
    whether that is a code defect, a flaky run, or an infrastructure problem is a human call. Never
    reorders the backlog itself; that is `handoff`'s job.
- **`skills/_shared/release-cadence.md` — when releasing belongs in the order.** Read by `handoff`
  step 5, `run-cycle` STEP 5, and `ship` step 0. Deliberately separate from `continuity-docs.md`:
  `ship` must answer "is now the moment?" without importing doc-hygiene rules, and release placement
  is a scheduling rule that merely happens to be applied while writing those docs. Its core: release
  is three stages with three costs; **a release that will require a re-release shortly is close to
  no release at all**; and cadence is *declared by the project* (free-form) or inferred from tag
  history **with the inference stated** — never a fixed set of named tiers the skill sorts projects
  into.

### Changed

- **`/iyu:handoff` gained a re-ordering step.** Deriving *what* comes next and deciding *what order
  the rest sits in* are different jobs, and skipping the second is how a release ends up scheduled
  mid-phase — where publishing buys a version the next few items obsolete and each pushed pipeline
  spends a shared CI budget. The outcome is an **edit to the order** in `ROADMAP.md`/`HANDOFF.md`
  with a one-line reason at the marker, not a paragraph of reasoning the next session skips.
- **`run-cycle` STEP 5 applies the same placement test** to any release item in the backlog, and
  logs the move under Roadmap Revisions.
- **`run-cycle`'s "do not perform the release" rule now says why**, and points at `/iyu:ship`: a run
  ends at a commit because pushing spends CI budget and publishing cannot be undone. If the run left
  the project at a point worth releasing, the End-of-Run Report says so and stops there.

## [1.28.0] — 2026-08-07

Driven by measurement rather than guesswork: 27,121 recorded invocations over ~7 months were
analyzed to see which skills were actually used and what users kept typing by hand.

### Removed

**`/iyu:run`, `/iyu:issue`, and `/iyu:pr` are gone.** There is no rename mechanism for skills, so
invoking them now yields an unknown command — read this section before upgrading.

- **Triage moved, it did not disappear.** The `issue-triage` skill (automatic, conversational) is
  the replacement and is where the work was actually happening: ask "should I accept this?" or
  "review this PR" in conversation and it activates. It absorbed the removed skills' references —
  `response-templates.md`, `research-methodology.md`, `tone-rules.md` — and now links them from its
  body at the step where each applies.
- **`/iyu:run` is `/iyu:run-cycle` with a budget of 1.** It was the earlier, single-phase form and
  had no capability the cycle runner lacks.
- Usage across the analyzed period: `/iyu:run-cycle` 1,052 invocations; `/iyu:run` 187, none after
  2026-04; `/iyu:issue` 171, none after 2026-03; `/iyu:pr` 4. `/iyu:telemetry-az` is **kept** despite
  0 invocations in the analyzed account — it is in active use by others, which is also the caveat
  that applies to any single-account measurement.

### Added

- **`/iyu:handoff` — session closeout.** The largest unmet need the analysis found: 1,510 distinct
  requests across 75 projects to update `HANDOFF.md`/`ROADMAP.md`, record where things stand, or
  propose the next scope — *more than `run-cycle` was invoked*. `run-cycle` already did this, but
  only for its own runs, and most sessions are not cycle runs. The skill reconstructs the session
  from `git log` and the continuity docs rather than the conversation (which may already be
  compacted), applies the hygiene pass, derives next scope across the user/developer/operator
  lenses, and separates human-blocked decisions from reversible ones it made itself. It does not
  commit and does not implement — either would change the state it is describing.
- **`skills/_shared/continuity-docs.md` — one definition, four readers.** Root resolution, what
  belongs in each document, the hygiene pass, and next-scope derivation were duplicated across
  `run-cycle`, `backlog-discover`, and `telemetry-az`, and adding a fourth copy for `handoff` would
  have guaranteed drift. All four now link to this file instead.

### Changed

- **Default cycle budget 5 → 10.** Observed usage is 10 (54%), 20 (30%), 5 (12%); the old default
  matched almost nobody, and invocations that omitted the argument got an unintentionally short run.
- **`run-cycle` Plan Discovery reads `<root>/HANDOFF.md` before `ROADMAP.md`.** 40% of invocations
  pasted a handoff path by hand — the handoff's "Next" is the previous session's considered judgment
  about what to do now, while the roadmap is direction not yet narrowed to a session. This is where
  `/iyu:handoff` and `run-cycle` meet.
- **STEP 3 verification now drives the real surface for user-facing changes.** 17% of invocations
  appended "use playwright" or similar. A green test suite is not evidence that a UI or CLI change
  works; exercise it on a browser-automation MCP, the CLI, or the running service and report what
  was observed. No runnable surface: skip with a reason — never add a dependency for this.

## [1.27.0] — 2026-08-07

Conformance pass against the current Claude Code skill/plugin specification. Three of these were
features that could not run at all.

### Fixed
- **The `run-cycle` Stop hook judged from conversation instead of from disk.** It was a
  `type: prompt` hook — a single tool-less LLM call — while its instructions told it to glob the
  cycle logs, read the latest *and previous* log, and confirm the End-of-Run Report exists. It did
  produce correct verdicts much of the time, by reading the log content still present in the
  conversation, but that is exactly what its own opening line forbids ("do not rely on conversation
  memory"): after a compaction, or whenever the answer depends on a log this turn did not write, the
  evidence simply is not there. It is now a `type: agent` hook (tool access, up to 50 turns) with
  `timeout: 180`, so it reads what it is told to read.
- **The hook was reading a budget it never received.** `$ARGUMENTS` in a hook prompt is the hook
  input JSON (`session_id`, `transcript_path`, `cwd`, …), not the skill's invocation arguments, so
  the cycle budget was simply absent from every `completed < budget` comparison. Each cycle log
  header now carries `Budget:` / `Start:` / `Status:`, and the hook reads them from disk — the same
  durable-state-over-memory rule the rest of the skill already follows. Because the hook can only
  trust a log *this* run wrote, a cycle's log is opened as a header-only stub when the cycle starts
  (the first in Preparation) and flipped to `Status: complete` when it ends; the hook counts
  completed logs only, and treats a newest log with no header at all as "this run wrote nothing yet"
  rather than as budget exhaustion.
- **The hook's answer format did not match the contract.** Prompt and agent hooks must return
  `{"ok": true|false, "reason": "…"}`; the prompt asked for the words BLOCK and ALLOW. The output
  contract is now stated explicitly.
- **`/iyu:issue --save` and `/iyu:pr --save` could not write anything.** Both skills forked into
  `agent: Explore`, whose tool set excludes `Write` — and `allowed-tools` grants approval, not
  capability, so listing tools there never helped. Both now fork into `general-purpose`, which also
  restores automatic CLAUDE.md loading for skills whose whole job is philosophy alignment.
- **Both triage skills returned asynchronously.** Since Claude Code v2.1.218 a forked skill runs in
  the background by default, which does not fit an interactive triage. Both set `background: false`.
- **`marketplace.json` failed `claude plugin validate --strict`** — `homepage` and `license` sat
  under `metadata`, which only recognizes `pluginRoot`. They moved to the plugin entry, where they
  are valid. Both manifests now pass `--strict`.
- Cross-skill reference links (`../mindset/references/…`) resolved against the working directory
  rather than the skill directory. All skill-to-reference links now use `${CLAUDE_SKILL_DIR}`.
- The plugin README's version badge pointed at a non-existent `./plugin.json`, and doc links across
  both READMEs pointed at the retired `docs.anthropic.com` paths.

### Changed
- **`run-cycle` takes one parameter: the cycle budget.** `--dry-run` and `--no-commit` are gone, and
  the starting cycle number is no longer passed — Preparation derives it from the existing logs
  (highest index + 1). Anything written alongside the invocation is read as scope context. Removing
  the flags also removes the positional-argument collision that made `/iyu:run-cycle --dry-run` read
  `--dry-run` as the cycle count. `/iyu:run` keeps its flags and now parses them flags-first.
- `backlog-discover`'s design rationale moved to `references/design-rationale.md`, bringing
  `SKILL.md` back under the 500-line guidance with a summary and a link in its place.
- `backlog-discover` and `telemetry-az` descriptions were compressed and their trigger text split
  into `when_to_use` (1497 → 1188 and 810 → 767 characters). Nothing was being truncated: both skills
  are `disable-model-invocation: true`, so their descriptions never enter the skill listing where the
  1,536-character cap applies. `backlog-discover` sitting at 1497 was a trap waiting for the day that
  flag comes off, not a live defect.
- `plugin.json` gained `$schema`, `homepage`, `repository`, and `license`; `marketplace.json` gained
  `$schema` and moved `description`/`version` to the top level.
- `CLAUDE.md` documented commands and agents this plugin does not ship, in a format Claude Code has
  since merged into skills. It now describes the skill frontmatter actually in use, plus the two
  traps this release hit: `allowed-tools` is approval rather than capability, and a `type: prompt`
  hook cannot read files.

## [1.26.0] — 2026-08-04

### Changed
- **Continuity root replaces hardcoded doc paths (`run-cycle`, `backlog-discover`, `telemetry-az`,
  `run`)** — a run's five
  durable artifacts (`ROADMAP.md`, `HANDOFF.md`, `HISTORY.md`, `cycle-logs/`, `RUN-SUMMARY-*.md`)
  now live in one *resolved* directory instead of a literal path baked into the skill. Resolution
  is first-match: an existing `cycle-logs/` anchors the root at its parent; otherwise an existing
  `ROADMAP.md`/`HANDOFF.md` anchors it at its own directory; otherwise `claudedocs/` is created as
  the default. This lets a repo keep the set wherever it already does — including an umbrella repo
  that nests it per submodule (`claudedocs/<Submodule>/`) — instead of getting a second roadmap
  created beside the one it already maintains. All four skills resolve the same root by the same
  rules — so the roadmap `backlog-discover` proposes into is the one `run-cycle` consumes and
  `run` executes, and the `telemetry/` + `issues/` directories `telemetry-az` writes are the ones
  `backlog-discover`'s telemetry and archive-mining lanes read.
- **Stop hook resolves the log directory from disk** — it has no session context, so it globs
  `**/cycle-logs/cycle-*.md` and, when several exist (an umbrella repo), takes the directory
  holding the most recently modified log. All of its reads — latest log, previous log,
  `RUN-SUMMARY-*.md` — come from that one directory, so a sibling submodule's logs cannot leak
  into the cycles-completed count. When *nothing* matches, cycles completed is 0 and evaluation
  continues (a run that stopped before writing its first log still blocks); an unresolvable
  directory is explicitly not a reason to allow.

### Fixed
- **`run-cycle` created a roadmap it would never read back.** Plan Discovery searched for a bare
  `ROADMAP.md` (repo root) while the phase-backlog step created `claudedocs/cycle-logs/ROADMAP.md`
  — so a project that already kept a roadmap got a second, empty one written elsewhere. Both paths
  now resolve through the same rule.
- Continuity docs found *inside* `cycle-logs/` (the pre-1.26 placement) are migrated up to the
  resolved root by Preparation step 0, which also prevents `<root>/cycle-logs/` from resolving
  recursively.
- `/iyu:run` discovered a bare `ROADMAP.md` (repo root) and so could miss the roadmap
  `/iyu:run-cycle` maintains; it now looks where the repo actually keeps it.
- `run/SKILL.md` frontmatter `argument-hint` was not valid YAML (unquoted bracket text) — the
  same defect fixed for `run-cycle` in 1.24.0, missed on that pass. All eight skills' frontmatter
  now parses.
- CHANGELOG was missing the 1.25.0 entry (added below).

## [1.25.0] — 2026-08-01

### Added
- **`stewardship-check` activity (`backlog-discover`, sprint cadence, deepen-ladder lane ①)** —
  dependency currency, project configuration, doc/link hygiene, and repo hygiene, verified by
  *running* the checks rather than reasoning about them. Forward-looking discovery alone lets what
  already exists decay unobserved; this is the upkeep half of the same job.

### Changed
- **Stop-hook inputs become tokens rather than prose (`run-cycle`)** — the frontier verdict is
  written as `FRONTIER-OPEN:` / `FRONTIER-EXHAUSTED:`, read literally by the hook; neither token
  present means derivation was skipped, which is never a valid stop. Cycles are counted relative
  to `start_cycle` rather than by raw log-file count, so a repo carrying logs from an earlier run
  can no longer read as already over budget and allow a stop before any work is done.
- Rule 9 designated the normative home for the termination test; the trigger matrix, rule 2, and
  the value ladder defer to it instead of restating it. Philosophy alignment points at the shared
  four-dimension guide, with Dependency Direction separated out as a run-specific extra.
- Commit boundary stays one per run by default, splitting on verified-cycle boundaries only when a
  long run's single diff stops being reviewable. The End-of-Run Report closes with a backlog-refill
  pointer when the run ended on an exhausted frontier with budget left.
- **Cadence mechanisms repaired (`backlog-discover`)** — `nowUtc` established once via `date -u`
  (nothing previously obtained it, so a guessed timestamp could corrupt future due-checks);
  symptoms diagnosed in the last 3 runs suppressed (first-match-wins on an almost-always-true
  row-1 condition left six rows and a 14-item rotation pool unreachable); the always-cadence floor
  separated from the deepen ladder; stable item ids with re-discovery against the last two
  proposals; three `runUtc`-joined histories collapsed into one `history[]`; a first-run split that
  runs an ordered core to completion instead of touching twenty lanes shallowly; and `--dry-run`
  bounded to read-only lanes.

## [1.24.0] — 2026-08-01

### Added
- **Synthesis stage `P6` (`backlog-discover`)** — discovery no longer ends at a flat tagged list.
  Every run now produces a four-axis **현재 상태 진단** (비전 대비 지점 · 시장 내 자리 · 도메인
  적합성 · 내부 체력, each observed or explicitly "이번 주기 미관측") closing with a one-sentence
  verdict; an **중요도 판정** scoring 비전 기여도 × 철학 정렬 × 증거 강도 into a value score, with
  비용·리스크 scored separately and used only for placement; and a **단계 구성** onto 지금/다음/나중.
  Horizons are an *ordering, never a schedule* — no cycle numbers, dates, or durations, mirroring
  the roadmap-is-a-phase-backlog invariant. Scoring tables and overriding constraints live in the
  new `references/synthesis-rubric.md`.
- **Inquiry axis (`SW기술` / `도메인전문`) as a second, co-equal tag** — recorded per item alongside
  the value axis, aggregated per run in `state.json.inquiryAxisHistory`, and reported in the
  proposal. Research drifts naturally toward how the product is *built* while the subject area it
  is *for* gets treated as settled; the skew is now detectable, is its own diagnosable symptom
  ("도메인 이해가 정체돼 있다"), and is reported rather than silently rebalanced.
- **Five playbook activities** — `research-scan` (papers/theory, **two mandatory axes**: the
  implementation's algorithms *and* the subject area's own methods and evaluation criteria),
  `domain-practice` (the domain's standards bodies, normative change, practitioner workflows, and
  the tools domain experts reach for), `appropriate-tech` (adoption verdict `채택/시범/보류/기각`,
  central test: "does the problem it solves actually exist in this product?"), `positioning-review`
  (누구를 위한 것인가 / 무엇으로 선택받는가 / 무엇을 하지 않기로 했는가, tested against evidence),
  and `tooling-development` (repeated manual work asset-ized into scripts/harnesses/generators —
  team throughput, distinct from product refactoring). `benchmarking` additionally compares how each
  competitor *models the domain*, not only what it ships.
- **Dry-backlog deepen ladder (`P1`)** — when the always-on dogfooding floor yields little, dig
  successively: ① 실사용 → ② 기술 건전성·도구 → ③ 지식 (기술 이론 + 도메인 이론·실무) → ④ 시장·포지션,
  forcing the named activities due and stopping at the first productive lane. Only after ④ is
  "nothing to propose" a grounded verdict; the diagnosis is written either way.
- **Self-unblock check before parking (`run-cycle`)** — a `BLOCKED-ITEM` may only be parked after a
  bounded attempt to remove the blocker: is the resource actually missing (look, don't assume), is
  the "user-only decision" already answered in a governing doc / accepted issue / prior ledger
  entry, can a useful slice proceed without the blocked part, and is it really L2 rather than a
  reversible L1. Ledger entries now record what was tried, so an *assumed* blocker cannot stall a
  run that still has budget.

### Changed
- **Stop hook gains two enforcement clauses (`run-cycle`)** — the hook is the run's only durable
  enforcement surface, so it now also (a) performs a **ledger-continuity check** against the
  previous cycle log, blocking when an entry was neither carried forward nor resolved, and
  (b) requires the **End-of-Run Report to exist before any ALLOW**, including at the budget
  ceiling (the one permitted block there, resolved by writing the report).
- Process steps `P6`–`P8` renumbered to `P7`–`P9` to make room for synthesis; proposal template
  gains 현재 상태 진단, 우선순위 및 단계 구성, and 기술 채택 판정 sections plus per-item 판정/배치 fields.

### Fixed
- `run-cycle` frontmatter `argument-hint` was not valid YAML (an unterminated quoted scalar
  followed by bare bracket text); now a single quoted string.
- CHANGELOG was missing the 1.23.0 entry (added below).

## [1.23.0] — 2026-07-21

### Added
- **Continuity-doc hygiene (`run-cycle`)** — `ROADMAP.md`/`HANDOFF.md` hold remaining work only.
  STEP 5 migrates every completed phase/item found (pre-existing leftovers included) into a
  same-directory `HISTORY.md` pure index linking to cycle logs, rewrites the handoff to
  current + next only, and keeps a `> History:` link atop each continuity doc. A still-long doc
  (~200+ lines) after migration is treated as a "detail at the wrong layer" signal.

### Changed
- The lean check folds into the ladder-② doc-sync floor and the release-readiness Docs item.
  Hygiene never gates termination; Stop-hook logic unchanged.

## [1.22.0] — 2026-07-17

### Added
- **Autonomy leveling by stakes × reversibility (`run-cycle`)** — decision handling is now an
  explicit four-level overlay so the run behaves like a capable delegate instead of asking about
  every choice. **L0** (taste/convention) is decided silently; **L1** (a real trade-off but a
  *reversible* two-way-door choice) is self-decided, acted on immediately, and recorded
  `provisional`; **L2** (irreversible or human-only, other work independent) is batched; **L3**
  (run-fatal) issues HARD STOP. The bias is **in-dubio-pro-autonomy** — ambiguity between L1 and
  L2 resolves to L1 — with the sole exception that an irreducible cross-lens conflict escalates.
- **Decisions Ledger** — a persistent Carry-Forward bucket accumulating `provisional` L1
  self-decisions (decision · alternatives · trade-off · cross-lens rationale · cost-to-reverse ·
  status), carried forward and re-checked at each STEP 0. It *never gates termination* — the run
  proceeds on provisional decisions and lets the human confirm/reverse afterward.
- **End-of-Run Report** (`RUN-SUMMARY-{date}.md` + final chat response, generated on every
  termination path) — the delegate's report-to-manager in three parts: progress/achievements with
  evidence, deferred L2 decisions awaiting the human, and self-made L1 decisions each with its
  trade-off and a one-line "to correct". Anchored just before the final commit.

### Changed
- **Five decision lenses are co-equal, not a priority chain (`run-cycle` rule 2.5)** — the former
  `근본 > 정석 > 표준 > 세련 > philosophy` lexicographic order is replaced by weighing all five
  *together* and picking the option best across them as a whole. A one-line rationale log becomes,
  for L1, a full Decisions-Ledger entry.
- **Dual-channel correction intake** — a reverted L1 decision is absorbed from conversation
  (Preparation §1) *and* written durably to the ledger so a compaction cannot lose it, then
  re-opened at the next cycle's STEP 0 as new scope re-evaluated *together with whatever was built
  on top of it* (not a blind swap to the opposite option).
- L0–L3 are an explanatory overlay only: the `HUMAN-NEEDED:` / `BLOCKED-ITEM:` markers and the
  Stop-hook termination logic are unchanged (L2 = BLOCKED-ITEM, L3 = HARD STOP). Backward-compatible:
  arguments unchanged.

## [1.21.0] — 2026-07-03

### Changed
- **Active dogfooding — live use, not passive re-mining (`backlog-discover`)** — the always-on
  dogfooding activity is redefined from re-reading already-recorded friction to **driving the
  product live in a fresh, vision-anchored scenario** on its real runnable surface (CLI /
  library consumer-script / service HTTP; pure-GUI surfaces skip-with-reason), observing
  feature/UI/UX/app-flow gaps first-hand. An empty or recently-run backlog becomes a
  **deepen-signal** ("go use the product, re-check the vision"), not a done-signal. The
  mindset "no invention" rule is reconciled by a **run-evidence discriminator**: every
  active-use finding must carry commands run + behavior observed + steps walked, or it is
  dropped as a guess. Concrete defects route to `claudedocs/issues/`; only systemic/UX/vision
  gaps become proposal items. Adds `dogfooding.scenariosRun[]` scenario-rotation state.

## [1.20.0] — 2026-07-03

### Added
- **Playbook-driven backlog discovery (`backlog-discover`)** — a new skill, fully independent
  of `run-cycle` (which only *consumes* `ROADMAP.md`), that adaptively runs a convergent /
  emergent research playbook — vision-gap analysis, web/trend research, benchmarking,
  `telemetry-az` output reuse, voice-of-customer mining, technical-debt/security audits, plus
  deliberately emergent techniques (pre-mortems, subtraction sessions, chaos engineering) —
  selected via **persistent per-activity cadence** (`claudedocs/backlog-discovery/state.json`)
  and **self-diagnosed backlog symptoms**, falling back to round-robin rotation. Every
  discovery is tagged by source activity and value axis and lands in a **human-reviewed
  proposal document only** — `ROADMAP.md` is never auto-merged, since these discoveries are
  speculative/external rather than `run-cycle`'s narrow in-cycle derivation.

## [1.19.0] — 2026-07-01

### Changed
- **Human blockers no longer end the run prematurely (`run-cycle`)** — human blockers are
  now split into two kinds that behave oppositely. A **run-fatal HARD STOP** (`HUMAN-NEEDED:`,
  a constitution conflict or structural invalidation that poisons *all* remaining work) still
  terminates the whole run. But an **item-level `BLOCKED-ITEM:`** (one scope needs a credential
  or a user-only decision, while other work stays independent) is *parked* in a new persistent
  **Blocked-on-Human ledger** and the cycle **falls through to the next unblocked candidate**
  instead of stopping. This fixes the observed early-termination where the first human blocker
  killed the entire run even though independent backlog / carry-forward / emergent work remained.

### Added
- **Blocked-on-Human ledger** — a persistent Carry-Forward bucket that accumulates parked
  item-level blockers (scope + blocker + what would unblock it), carried forward and re-checked
  at each cycle's STEP 0. Added to the trigger matrix (🔵 BLOCKED row), STEP 5 buckets, and the
  cycle-log template.
- **Termination redefined** — the run now terminates only when **every** remaining candidate
  (backlog phase, Carry-Forward item, autonomous-eligible emergent capability, ladder signal)
  is done or parked in the ledger — i.e. no unblocked autonomous work remains anywhere — AND
  the frontier + ladder are explicitly judged exhausted. The Stop hook, value ladder, and rules
  2 / 2.5 / 9 were updated so an item-level blocker never forces ALLOW while unblocked work
  exists. Backward-compatible: arguments unchanged.

## [1.16.0] — 2026-06-26

### Added
- **Emergent scope derivation (`run-cycle`)** — STEP 5 (Derive Next) is now an *active
  derivation* engine, not just a reactive record. After building a capability, the cycle
  derives the natural follow-on its own output implies — from three stakeholder lenses
  (**user / developer-maintainer / operator**) — and runs every candidate through a
  **derivation gate**: pattern-following completion within the project's declared role
  becomes autonomous next scope, while anything opening a new product direction, paradigm,
  dependency, or real trade-off is routed to a human-decision proposal (never self-decided).
  This addresses the observed failure where a cycle found no defects, saw a stable roadmap,
  wrote "Next-Cycle Scope: none", and terminated even though the capability it just built
  was visibly incomplete (e.g. file upload with no validation / multi-file / safety follow-up).

### Changed
- **Termination requires explicit frontier-exhaustion judgment** — early stop now demands a
  *stated* "feature frontier exhausted" judgment in the cycle log (across all three lenses),
  not an unfilled blank. The Stop hook treats an empty Emergent Next Capability line as
  "derivation skipped" (continue), and only allows termination when both the frontier and the
  value ladder are explicitly exhausted. Cycle-log template adds an **Emergent Next Capability**
  line; value-ladder track ① now counts an autonomous-eligible emergent capability as main-loop
  work. Backward-compatible: arguments unchanged.

## [1.15.0] — 2026-06-24

### Changed
- **Just-in-time scoping (`run-cycle`)** — the runner no longer plans all `N` cycles
  upfront. Concrete scope now exists for **one cycle at a time** (the current one); the
  roadmap is a phase-level backlog that **never knows cycle numbers**, and each cycle's
  STEP 5 decides the *next* cycle's scope once it knows what that cycle revealed. `N` is
  now explicitly a **ceiling, not a target** — never pre-partitioned into `N` scopes.
  This fixes an observed failure where `/iyu:run-cycle N` produced a binding `Cycle 1 = …,
  Cycle N = …` table under a "directional" label, collapsing the multi-turn structure back
  into a single turn. Work too large for a cycle (or deserving its own) is now promoted to
  the next cycle instead of being pre-assigned. Backward-compatible: arguments and cycle-log
  format are unchanged.

## [1.14.0] — 2026-06-24

### Added
- **Release-readiness check (`run-cycle`)** — a lightweight checklist absorbed into
  the end-of-run commit step (skipped on `--no-commit` / `--dry-run`). Verifies version
  consistency across version-bearing files, CHANGELOG coverage, doc-sync, and packages
  the actual verification output as an evidence block in the final cycle log. It verifies
  and packages only — it never tags, publishes, or pushes; the release stays with human/CI.

## [1.13.0] — 2026-06-24

Identity release — formalizes the plugin's constitution and generalizes the
adaptive cycle into a full software-lifecycle model.

### Added
- **Constitution (`mindset`)** — three governing principles made explicit:
  Minimal Intervention, Critical-but-Constructive (Rule of Law), Adaptive Iteration.
- **Rule of Law / amendment protocol** — human instructions are subordinate to the
  project constitution (CLAUDE.md / philosophy / architecture). A conflict triggers a
  documented amendment (revise the instruction *or* propose a concrete diff to the
  governing doc), never silent compliance and never unilateral override.
- **No-invention rule** — data not directly observed stays "unknown"; guesses are
  never presented as fact (`mindset`, `run-cycle` execution rule 7.5).
- **Surplus-Cycle Value Ladder (`run-cycle`)** — when primary work is exhausted and
  cycles remain, the run climbs a lifecycle ladder instead of stopping:
  ① main loop → ② durable value (research → refactoring → docs/assets)
  → ③ stability (tests/monitoring → security/compliance → resilience)
  → ④ efficiency (DevOps → DX). Signal-gated; additive work is done in-cycle,
  invasive work is proposed for human decision.
- **Regression back-flow** — a defect surfaced in any surplus track returns the run
  to the main loop; defects always outrank surplus value.
- **Durable-state-over-conversation** — cycles reconstruct state from on-disk logs so
  the run survives native context compaction without an external reset loop.
- **Evidence-based verification** — completion is proven by command output, not asserted.
- **`AGENTS.md`** added to the plan-discovery chain.
- **Reference tables of contents** added to long reference files (>100 lines).

### Changed
- `run-cycle` HARD STOP trigger now follows the constitutional amendment protocol.
- Early-termination doc-sync gate generalized into the value ladder (doc-sync is its floor).
- Plugin `keywords` consolidated as the single source, mirrored into the marketplace entry.

## [1.12.1] — 2026

### Added
- `run-cycle`: documentation-consistency gate before early termination.

## [1.12.0] — 2026

### Added
- `telemetry-az`: run-over-run user-analytics report (cadence-normalized, bounded history).

## [1.11.1] — 2026

### Fixed
- `telemetry-az`: corrected `az` CLI usage; strengthened analysis.

## [1.11.0] — 2026

### Added
- `telemetry-az`: Azure Application Insights telemetry triage skill — defects,
  performance regressions, feature-drop signals; files issues for threshold-crossing findings.
