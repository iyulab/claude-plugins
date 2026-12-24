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

Run both, from the directory the session was opened in (read-only, at most 3KB each):

```sh
sh "${CLAUDE_SKILL_DIR}/scripts/digest.sh" <root>        # git state, line ranges to read, due Watching entries
sh "${CLAUDE_SKILL_DIR}/scripts/last-session.sh" <root>  # what earlier sessions did after the handoff was written
```

Then follow [references/step-2-read.md](${CLAUDE_SKILL_DIR}/references/step-2-read.md): which ranges to read now and which only when a step uses them,
how recovered requests are settled, and what an open stage contract changes. No `HANDOFF.md` → say so,
point at `ROADMAP.md` or `/iyu:backlog-discover` if neither exists, and stop.

### 3. Synthesize and present In flight + Next

Follow [references/step-3-synthesize.md](${CLAUDE_SKILL_DIR}/references/step-3-synthesize.md): flag staleness and a recent interruption, reorder, derive
missing prerequisites, find decided work with no row, object — over known work only (rule 9) — and
split the result into code and non-code work.

### 4. Settle what needs deciding — decide it, don't hand it back

Follow [references/step-4-settle.md](${CLAUDE_SKILL_DIR}/references/step-4-settle.md) for the due `## Watching` checks, every `## Waiting on you` entry, and
every proposal step 3 raised. What must hold whatever the entry: a recommendation, once formed, *is*
the decision, recorded `provisional`; the one unknown that separates the options is searched for, bounded,
before anything is called unknown; a gated act stays gated however sure the decision is (rule 3); what is
left for the owner is a resource, an act only they can open, or a criterion (rule 4).

### 5. Record immediately, then take feedback

**Record before presenting**, per [references/step-5-record.md](${CLAUDE_SKILL_DIR}/references/step-5-record.md): decisions into `## Decided this session`
(and the project's decision ledger), the decided order into `## Next` itself, and what is left into
`## Waiting on you` with its **Default** and **Meanwhile** lines. A session that ends first must not lose it.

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
