---
name: resume
description: Opens a work session — reads the continuity docs and recent state, synthesizes where things actually stand, proposes a re-prioritized next scope with any derived prerequisites or objections, and settles the decisions `/iyu:handoff` flagged the way a capable employee would — grounded options, trade-offs, and a recommendation that becomes the provisional decision, recorded at once for the owner to correct rather than answer. Only external blockers, owner-gated acts, and criterion gaps are left waiting on the owner. Then stops — execution is a separate, explicit step.
when_to_use: User-invoked with "세션 시작", "다음 작업 확인", "핸드오프 확인하고 시작", "resume this session". Model-invoked (announce before running, per rule 8) when a fresh session's first message states no explicit task and the continuity root already has a `HANDOFF.md` — the same self-invoke bar `/iyu:handoff` uses, since this skill proposes and decides but never implements. Not for mid-session re-checks (read `HANDOFF.md` directly for that), and not a substitute for `/iyu:run-cycle` — resume always stops short of execution; run-cycle is the separate, explicit step that starts it.
argument-hint: "[focus or scope note]"
allowed-tools: Read, Glob, Grep, Edit, TodoWrite, Bash, WebSearch, WebFetch
---

# Session Resume

Read what `/iyu:handoff` left, synthesize where the work actually stands right now, and settle
anything flagged as undecided — before any real work begins. Work this like a capable employee
preparing to open the next work block, not like someone mechanically continuing where a diff left off:
pull the continuity docs and current repo state together, judge whether the recorded order still holds,
surface what it's missing, and question what looks wrong — then hand back a settled scope and **stop**.
Starting the work is a separate act this skill never takes on its own.

Why it is shaped this way — split from `/iyu:handoff`, pre-deciding instead of asking, asking for
criteria instead of decisions — is in
[references/rationale.md](${CLAUDE_SKILL_DIR}/references/rationale.md).

## Scope

`$ARGUMENTS`, when given, narrows what to confirm (a submodule, "just the decisions"). Without it,
cover the whole continuity root.

## Rules

1. **`HANDOFF.md` is the only file this skill writes** — plus the project's decision ledger, when
   its instructions define one, for the decisions step 4 made. It never migrates `ROADMAP.md` →
   `HISTORY.md`, never touches `ROADMAP.md`, `CLAUDE.md`, or `AGENTS.md`, and never runs
   `/iyu:handoff`'s hygiene pass. Inside `HANDOFF.md` it writes exactly four things (step 5), plus `## In flight` for work
   recovered from a session the handoff missed (step 2):
   `## Decided this session` entries, `## Next` (a decided reorder, any criterion-persistence
   item, and the runnable steps step 4 moved out of Waiting on you), `## Waiting on you` (what step 4 left there), and `## Watching` (Last seen / Next check after the
   due checks, and promotions out of it). Phase-level order in `ROADMAP.md` stays
   `/iyu:handoff`'s to apply.
2. **Ground options and proposals in what was actually read or run.** A step-3 reorder or
   prerequisite needs a stated reason grounded in step 2's read, not a hunch. An unknown that
   *separates the leading options* is **settled by step 4's grounding pass**, not reported as
   unknown. Only an unknown that survives that bounded pass stays "unknown", reported together with
   what was searched.
3. **Decisions don't wait; gated acts do.** A recommendation is decided and recorded `provisional`
   without waiting for a reply. An act the central policy gates on a human (push, publish/release,
   GitHub issue registration, major-version bump) or that is irreversible outside the repo never runs
   on silence — silence is not consent for an *act*.
4. **The owner is asked for resources and criteria, never for a pick.** Waiting on you holds
   resource-blocked entries (including owner-gated acts) and criterion requests only. "A or B?" is
   the one shape a decision may not reach the owner in.
5. **An override is a signal about the criteria.** When the owner picks against the
   recommendation, ask whether the criterion behind it should be revised — do not just record the
   pick.
6. **"None" is a complete outcome.** Nothing flagged and no step-3 proposal → say so; it is the good
   result, not a gap to fill.
7. **Never starts the work itself.** Step 6 ends the skill at a settled scope — implementation begins
   only on a separate explicit instruction or `/iyu:run-cycle`. Reading, running a cheap command, or
   searching to ground a decision is not starting the work.
8. **Model-invoked runs announce first.** Same as `/iyu:handoff` rule 7 — say in one line that a
   resume is running and why, before touching any file.
9. **Synthesis is judgment over known work, not discovery of new work.** Step 3 and step 4's
   grounding pass operate on what is already on the table — the boundary is what the work is aimed
   at, not whether reading or searching happens. Scoping work nobody has identified yet stays
   `/iyu:backlog-discover`'s job; a roadmap with no startable phase gets that skill as an `[auto]`
   row in `## Next` — resume does not run it (rule 7), the continuation after the card does.

## Process

### 1. Resolve the continuity root

Same rule as every other skill in this plugin —
[continuity-docs.md §1](${CLAUDE_SKILL_DIR}/../_shared/continuity/root.md). In an umbrella repo,
resolve the root covering what this session is actually about to touch; if that is not yet known,
ask.

### 2. Read — ground the synthesis, don't redo the archaeology

Start with the digest: `sh "${CLAUDE_SKILL_DIR}/scripts/digest.sh" <root>` — read-only, at most 3KB:
git state, commits since the handoff was committed, each doc against its size budget, **the line
ranges to read**, and the `## Watching` entries whose Next check date has come with the Check each
names. It runs none of those checks.

**Then check that the handoff is the last word**: `sh "${CLAUDE_SKILL_DIR}/scripts/last-session.sh" <root>`,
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
project defines one ([continuity-docs.md §6](${CLAUDE_SKILL_DIR}/../_shared/continuity/inbox.md)) — what
came in since the last handoff is part of current state. This is not `/iyu:handoff`'s evidence
reconstruction — no cycle-log reading, no transcript reading beyond the script above, no hygiene pass, no migrating anything to `HISTORY.md`. Those stay
`/iyu:handoff`'s job; this read grounds step 3's judgment in what changed since, it does not redo the
archaeology.

**A stage contract changes what "where things stand" means.** If `<root>/stages/stages.json` has an
`open` stage ([stages.md](${CLAUDE_SKILL_DIR}/../_shared/stages.md)), read it and its newest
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

### 3. Synthesize and present In flight + Next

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
  lists failed to show ([continuity-docs.md §4](${CLAUDE_SKILL_DIR}/../_shared/continuity/next-scope.md)).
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
[continuity-docs.md §2](${CLAUDE_SKILL_DIR}/../_shared/continuity/documents.md)). Each startable phase
there (classified per [continuity-docs.md §4](${CLAUDE_SKILL_DIR}/../_shared/continuity/next-scope.md) —
order is not a gate; a direction-only phase is startable as decomposition) is a staleness flag on
`## Next` and goes to step 4 as a reorder or prerequisite insertion.

**No startable phase in `ROADMAP.md` either → say so, put the goal-gap review
([continuity-docs.md §4](${CLAUDE_SKILL_DIR}/../_shared/continuity/next-scope.md)) first in `## Next`, and
put `/iyu:backlog-discover` right after it as an `[auto]` row for the wider lanes.** Same closing
move `run-cycle`'s End-of-Run Report makes when a run ends on `FRONTIER-EXHAUSTED:` with budget left:
an empty backlog isn't this skill's gap to fill — step 3's synthesis reorders and extends what's
already scoped, it does not discover unscoped work from nothing (rule 9). resume writes the row and
does not run it (rule 7); once work is started, Claude invokes that skill itself (it is
model-invocable). Only say this when no startable work is left;
an empty `## Waiting on you` with items still in `## Next` is step 4's good outcome, not this one.

### 4. Settle what needs deciding — decide it, don't hand it back

Two sources feed this step: handoff's `## Waiting on you` entries, and the reorder / prerequisite /
objection proposals step 3 raised. A proposal from step 3 is decision-class the moment it changes what
ships or in what order — where a decision came from doesn't change how it's handled.

**The default is that you decide.** Handing a decision up as a question gives the owner both the
work and the wait. A recommendation, once formed, *is* the decision: recorded `provisional` in step
5 and presented for correction, not for an answer. What reaches the owner as something to *supply*
is only what you genuinely cannot — a resource from outside, the owner's hand on a gated act, or a
criterion.

**Run the due checks of `## Watching` first** (those whose Next check has come): each Check is a read-only
command, so run it, update Last seen / Next check, and decide per **Raise when** — fired → it becomes a
Waiting on you entry or a decision here; a due entry whose Check cannot be run → promote it to Waiting on
you (the list must not go stale in silence); unchanged → it stays and is only counted in the card.

A Check that shows the third party **already answered** (the tracker turn is yours) takes the entry out of
`## Watching`: it is startable work, so it goes to `## Next` as `[auto]` and the card says the handoff list was stale.

For each entry, classify and handle:

- **Resource-blocked** (blocker · tried · unblocks) — re-run the self-unblock check (the same
  "Self-unblock before parking" logic `run-cycle` applies): is the resource *actually* still missing?
  Time has passed since it was parked. Still blocked → it stays in Waiting on you — unless it turns out the owner is not the resource and the
  agent can check it by command (waiting on time or a third party): then it moves to `## Watching`. Resolved →
  say so and drop it. **Then split it by what you can run yourself** — the self-run test
  ([decision-briefing.md §1](${CLAUDE_SKILL_DIR}/../_shared/decision-briefing.md)), on every such entry,
  carried ones included: a step you can run now with no gate moves to `## Next` as `[auto]`, a runnable but
  gated one is a G, and only a step you cannot run stays as an H, saying what stops you.
- **Decision-class** — brief it per
  [decision-briefing.md §2](${CLAUDE_SKILL_DIR}/../_shared/decision-briefing.md): the decision in one
  line, **at least two grounded options** (feasibility and cost from what you read in step 2 or the
  grounding pass below — never invented), the **cross-lens read**
  ([decision-lenses.md](${CLAUDE_SKILL_DIR}/../_shared/decision-lenses.md), only the lenses that
  separate the leading options), and a **named recommendation** with what it locks in. **Then decide
  it**: the recommendation is the provisional decision. Present it as "결정: X — 트레이드오프 …,
  이견 있으면 알려주세요", never as "A와 B 중 어느 쪽으로 할까요?".
  - **Decide ≠ act.** If carrying the decision out needs an act the central policy gates on a human —
    `git push`, publish/release, registering a GitHub issue, a major-version bump — or an act that is
    irreversible outside this repo, the *decision* is still made and recorded; only the *act* goes to
    Waiting on you, in the resource-blocked shape where the owner is the resource: **blocker** = the
    gate · **tried** = decision settled (`→ Decided this session`) · **unblocks** = approval to run
    `<the act>`. Confidence never lifts the gate; the gate never un-makes the decision.
  - The step-3 split (코드/비코드) is how you spot such acts: a code decision reverses through git and
    has none; a non-code decision is where push/publish/registration live.
- **Criterion request** — reachable only *after* the grounding pass, when the decision still will not
  settle because (a) the lenses conflict irreducibly, or (d) a criterion does exist but is ambiguous
  here or, followed faithfully, lands somewhere common sense says is wrong (decision-lenses.md's
  cause table). **Do not ask the owner to pick an option — ask for the criterion.** Name the criterion
  and where it breaks, propose the revised criterion, and **decide under it** (provisional, as
  above): "판단기준 X가 이 지점에서 모호/상식에 반함 → X′로 보완 제안, X′ 기준으로는 Y로 결정. X′를
  확정해 주세요." The decision does not wait for the answer; only its gated act, if any, does.

**Grounding pass — settle the unknown instead of reporting it.** When a recommendation does not form
on the first pass, close the gap before writing anything:

- **Name the one unknown that separates the leading options.** Not everything unknown about the
  decision — the single thing whose answer would move the pick. If nothing would, there is no gap and
  the recommendation was already available.
- **Settle it, bounded (~5 min per entry)**, per decision-lenses.md's cause table — (b) read the
  file/test/dependent or `WebSearch`/`WebFetch` the convention; (c) derive the missing criterion
  from CLAUDE.md/README and
  [philosophy-alignment-guide.md](${CLAUDE_SKILL_DIR}/../mindset/references/philosophy-alignment-guide.md) and recommend it with the option it
  implies. Run the cheap command rather than naming it. Only (a) and (d) become criterion requests,
  and only once (b) and (c) are ruled out.
- **If the bounded search came back empty, say what you searched**, not only what is still unknown.

This does not widen the skill (rule 9). Grounding a decision that is *already on the table* is
judgment over known work. Scoping work nobody has identified yet is still `/iyu:backlog-discover`'s
job.

**After this step, Waiting on you holds only resource-blocked entries (external, or an owner-gated
act) and criterion requests.** A decision-class entry never remains there as an open question.
Nothing to decide → "None", and move straight to confirming In flight / Next. Do not manufacture a
decision to fill the section.

### 5. Record immediately, then take feedback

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
([continuity-docs.md §2](${CLAUDE_SKILL_DIR}/../_shared/continuity/documents.md)), each decision goes
into it as well, in the ledger's own form, and `## Decided this session` carries its ID and the
to-correct line rather than a second copy of the entry.

**A reorder is applied to `## Next` itself, in the same edit** — self-decided or owner-confirmed.
Rewrite that section into the decided order (keeping the 코드/비코드 split), and mark the
`## Decided this session` entry as applied.
[continuity-docs.md §2](${CLAUDE_SKILL_DIR}/../_shared/continuity/documents.md) makes `## Next` the
authoritative statement of what comes next — what `/iyu:run-cycle` Preparation reads as its opening
scope — so a decision recorded only in prose is one a later session can start without ever seeing.

**`ROADMAP.md` is still not this skill's to write (rule 1).** `/iyu:handoff` reads
`## Decided this session` as an inherited fact and carries a reorder into `ROADMAP.md`; an entry
marked applied means applied *to `## Next`* only.

**Feedback is how the criteria get corrected — handle it, don't just transcribe it.** This applies
when an answer arrives later in the same conversation, after step 6 has presented and stopped —
resume does not wait for it.

- **Owner confirms or says nothing** → the provisional decision stands. Silence does not block a
  decision (it was already made); it never authorizes a gated act (rule 3).
- **Owner picks differently from the recommendation** → apply the new pick (update the entry and
  `## Next`), then ask one alignment question instead of silently moving on: **which criterion
  weighed differently — should it be revised, or is this a one-off exception?** Name the lens or
  rule that drove the recommendation so the owner is correcting something specific ("근본을 세련보다
  무겁게 봤는데, 이 프로젝트에선 반대로 둘까요?").
- **A criterion gets confirmed** (from that question, or an answered criterion request) → record it
  in `## Decided this session` as a criterion entry, re-derive any pending decision under it (update
  the entry if the pick changes), and insert a 비코드 `## Next` item to persist it where the
  criterion lives — the project's `CLAUDE.md`/`AGENTS.md`, or, for a plugin-level lens, a
  note in this plugin's own backlog. This skill does not write those files itself (rule 1).
- **One-off exception** → record it as such in the entry, so a later session does not read it as
  precedent.

### 6. Stop — hand off, don't execute

Once In flight / Next is settled (including step 3's proposals), every decision is recorded, and
Waiting on you holds only blockers and criterion requests, the session-opening work is done. **This
skill does not proceed into implementation from here.** Present the settled scope as one **briefing
card** — always this order, an empty block is one line ("None"), the labels in the session's language:

1. **State** (≤ 5 lines) — where things stand, staleness flags, what changed since the handoff; when the
   handoff has a `## Watching` section, one line `Watching N — next check <date>` and only the entries whose
   state changed (an unchanged one is never counted as an H).
2. **Q** to confirm — criterion requests, plus any decision the project's own policy reserves for the
   owner (step 4 resolves nothing else this way): each with the recommendation, the alternative and when
   it wins, the one fact that would flip it, and what stands if there is no reply.
3. **G** to approve — gated acts whose decision is settled: each names the act and **what a yes opens
   — that act only**. **H** to provide — only the steps you cannot run yourself (step 4's self-run test), each with what stops you (never the secret); never an item that only waits on time or a third party (that is Watching).
4. **D** decided by me — this session's provisional decisions, each with its reverse action.
5. **C** code / **N** non-code — the settled `## Next` in order; each row `[auto]` (startable with no
   answer) or `[after Gn]` / `[after Hn]` (the one row it waits on).
6. **Reply** — the grammar and one example built from this card's codes: "adopt all" confirms every Q
   at its recommendation and every D and opens **no** G or H; "approve G1 G3" opens exactly those
   acts; "Q2 → alternative" / "revert D3" overrides (step 5 then asks which criterion differed); ", start"
   is the explicit instruction below and runs the `[auto]` rows only — with a stage open, say that the
   stage's own next step is the owner's to type; no reply leaves Q and D standing and runs no G.

Number rows per briefing (`Q1`, `G2`), with the durable id beside it when one exists (`HD-12`). Row
shapes, guards and a worked example: [references/briefing-format.md](${CLAUDE_SKILL_DIR}/references/briefing-format.md).
Then stop. Starting the work is a separate, explicit act: the human instructs it directly (a reply ending
"start" counts), or `/iyu:run-cycle` is invoked. A settled scope is not that instruction. If the owner
answers with feedback instead, handle it per step 5's feedback rules, then stop again.
