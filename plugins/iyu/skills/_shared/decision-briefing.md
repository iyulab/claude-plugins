# Decision briefing — how a decision goes up to the human

**Contents** — 1. Three entry shapes — do not force one on another · 2. The four parts of a decision-class briefing · 3. Guards

**This file is the single definition** of the shape a decision takes when it leaves the agent and
reaches the person who owns it. Three consumers read it:

| Consumer | Where the briefing lands |
|---|---|
| `resume` step 4 | the **"Decided this session"** section of `HANDOFF.md` — briefed *and decided* at the moment someone is about to act on it; only blockers and criterion requests stay in "Waiting on you" |
| `run-cycle` End-of-Run Report part 2 | the **deferred-decisions (L2)** section of `RUN-SUMMARY-{date}.md` |
| `ship` step 0 | the **question itself** — asked interactively, and the run waits for the answer |

At the end of `resume` the same entries reach the owner as one coded card — Q (to confirm), G (to
approve), H (to provide), D (decided) — defined in
[resume/references/briefing-format.md](../resume/references/briefing-format.md).

`handoff` still *writes* the "Waiting on you" section, but only the entry shape (§1) — it names a
decision-class item in one line and stops there. The four-part briefing below is produced by `resume`,
not by `handoff`: flagging happens where the decision is discovered (session close), briefing happens
where it is about to be acted on (session open) — the same split `run-cycle` already draws between its
per-cycle `BLOCKED-ITEM:` ledger entry and its End-of-Run Report synthesis (§3).

A question hands the whole investigation back to the person with the *least* context on the work
that produced it. A briefing hands over the analysis and asks only for the judgment. That is the
difference this file exists to enforce — and where the consumer has an autonomy path (`resume`,
`run-cycle`), it goes one step further: the briefing carries a decision already made, and what the
owner supplies is a correction, not a choice (§3).

---

## 1. Three entry shapes — do not force one on another

- **Resource-blocked** (a missing credential, an access grant, an unavailable dependency) →
  **blocker (what's missing, and why it stops the work) · what was already tried · what would
  unblock it (the concrete credential/grant/step to obtain it, not just its name).** No options, no
  recommendation: there is nothing to choose, only something to supply. An options table here is
  filler, and filler teaches the reader to skim the section.

  **"Concrete" means the step, never the secret.** Name what to obtain and where it lives — the
  environment variable, the config key, the grant to request, the machine-local doc that records the
  address. Never write the operational value itself: no host IPs or hostnames, connection strings,
  credentials, tokens, or API keys. This is not a public-repo rule that a private repo can relax —
  these entries are written into files that get committed, and a value is far harder to remove from
  history than to leave out in the first place. Nothing is lost by it: the diagnostic content is the
  *failure*, not the address. `production DB (<env: APP_DB_HOST>) unreachable — 1433 timeout, DNS
  resolves` carries every bit of the debugging value that the literal address would, and travels
  safely.

  **The owner can be the resource.** When a decision is settled but carrying it out needs an act the
  central policy gates on a human (push, publish/release, GitHub issue registration, a major-version
  bump) or that is irreversible outside the repo, the entry is resource-blocked, not decision-class:
  blocker = the gate · tried = the decision already settled (pointer to where it is recorded) ·
  unblocks = approval to run that act. The decision is not re-asked.
- **Decision-class** (a real choice with trade-offs) → the four parts below. In `resume`/`run-cycle`
  the recommendation is recorded as the provisional decision; only its gated act, if any, waits.
- **Criterion request** (the decision will not settle because the *criterion* conflicts, is
  ambiguous, or contradicts common sense — [decision-lenses.md](./decision-lenses.md) causes (a)/(d))
  → the four parts, with the recommendation slot holding **the criterion at fault · the proposed
  revision · the decision under the revision**. What the owner confirms is the criterion, not an
  option.

### The self-run test — what is left for the owner to supply

"Is the resource still missing?" does not ask whether the agent can do the step itself, so a row can
stay the owner's although part of it, or all of it, is runnable. Before something goes up as the
owner's to supply — and again each time such an entry is carried forward — split what it asks into
steps and test each one: **can the agent run this step now, with the tools and access this session
already has?** Settle it by looking (the command, the API, the browser, the project's access notes),
not from the entry's wording.

| The step | Where it goes |
|---|---|
| The agent can run it, and no gate covers it | Not an entry: a `## Next` row, `[auto]` |
| The agent can run it, but it is an act the project leaves to a human (push, publish, issue registration, spend, a message leaving the organization, a write to production or to access and security settings) | **G** — the gate shape above: the owner says yes, the agent runs it |
| The agent cannot run it: a physical step, a screen only the account holder can open, two-factor authentication, a command only a user may invoke (a stage's `/iyu:drive` · `/iyu:charter`), a secret or a fact only the owner holds, an appointment only the owner can make | **H** — the entry keeps this step only, and its `Blocker` line says what stops the agent |

"Can" never means "could find a way". A step that needs credentials the project's access notes do not
point to, a way around a bot check or a login wall, or access granted for another purpose is one the
agent cannot run. A choice is not a step — it takes one of the decision shapes above — and a wait on
time or a third party is Watching. A mixed entry is split: the runnable steps leave it now, and only
work that depends on the owner's step is marked `[after Hn]`.

### Watching — what is not an entry here at all

An item that waits on **time or a third party's processing**, whose state the agent can read with a **command**, and that **no act of the owner** (a hand, a decision, an approval) would change is not a "Waiting on you" entry — it is a **Watching** entry. If the owner's hand, decision or approval is what unblocks it, it stays in Waiting on you (H / G / Q). No check command, or a nudge that would itself have to be the owner's act, means it is not a Watching item.

Watching entries live in `HANDOFF.md` `## Watching`, one per item: **Registered** · **Blocks** · **Check** (the read-only command that shows the state) · **Next check** (a date, or the event that makes checking worthwhile) · **Last seen** (date — state) · **Raise when** (the observed state that moves it to Waiting on you or to a decision, and what it becomes then). The owner never reads an unchanged Watching entry: the briefing carries one count line and only what changed. A Watching list that quietly goes stale is the failure this shape must not have — an entry whose Next check has passed and whose Check cannot be run (command gone, access lost) is promoted to Waiting on you, never left.

---

## 2. The four parts of a decision-class briefing

1. **The decision, in one line** — what is actually being chosen, stated so it can be answered.
2. **Options — at least two, usually one of them "do nothing / defer"** — each with its concrete
   consequence. **Options must be observed, not invented**: feasibility, cost, and blast radius come
   from what was actually read — the files, the dependents, the tests, the remaining backlog. Three
   plausible-sounding options nobody checked are worse than two real ones. An unknown cost stays
   "unknown", named with the command that would settle it. A "do nothing / defer" option is not the
   neutral baseline: state what it leaves standing — the debt, the workaround, the defect — as its
   근본 cost.
3. **The cross-lens read** — how the *leading* options differ across the five co-equal lenses in
   **[decision-lenses.md](./decision-lenses.md)** (근본/정석/표준/세련/철학). Only the lenses that
   actually separate the options; one that reads the same for all of them is noise. This is the
   multi-angle part: "elegant but breaks convention", "canonical but poor structural fit".
4. **The recommendation — one named option, its reason, and what it locks in.** One or two
   sentences. **What it locks in** is the part that is easy to omit and hardest to recover from: the
   migration, the published version, the API consumers will depend on. That irreversibility is what
   the human is actually being asked about. **This slot is filled in every briefing but one.** A
   recommendation that doesn't form on the first pass is a signal to go and get what's missing:
   [decision-lenses.md's "When a recommendation can't be formed"
   table](./decision-lenses.md#when-a-recommendation-cant-be-formed) says whether (b) external
   information or (c) an internal anchor is absent, and how to settle each — both bounded, both
   ending in a recommendation. Where
   (a) an irreducible value conflict or (d) a defective criterion remains once (b) and (c) are ruled
   out, the slot still does not go empty: it holds a proposed criterion and the pick under it (§1's
   criterion request). Never manufacture a preference without naming the criterion that produced it —
   and never report "cannot recommend" without saying what you did to try.

---

## 3. Guards

**Silence is not consent — for an act.** Never run a gated or irreversible *act* (push, publish,
issue registration, major bump) on "proceeding unless you object". The act waits for an explicit
yes. The *decision* behind it does not wait: in `resume`/`run-cycle` it is recorded `provisional`
with its to-correct line, so an unanswered entry blocks the act and nothing else. (`ship` step 0 is
the interactive case: the stage itself is the act — ask, then wait.)

**The owner is asked for resources and criteria, never for a pick** — *applies where the consumer
has an autonomy path.* A briefing that ends "A or B?" is the shape this file forbids. If the owner
then overrides a recommendation, that is a signal about the criteria, not only about the case: ask
whether the criterion behind the recommendation should be revised or this was a one-off, and record
the answer.

**A recommendation does not make an entry human-only** — *applies where the consumer has an autonomy
path* (`resume`, `run-cycle`). If you can recommend an option **and** the choice is reversible, that
is the signal to decide it and record it as a self-made reversible decision instead. A polished
escalation format is an incentive to escalate more; this guard is what keeps it from quietly
rewriting the autonomy contract. It does **not** apply to `ship` step 0, where the decision is
irreversible by definition and always the human's.

**An empty section is a valid outcome — often the best one.** If everything that remains can be
carried autonomously, the section is `None` and that is the report. A format with slots creates
pressure to fill them; manufacturing a decision to have something to brief is worse than a blank
section, because it trains the reader that this section wastes their time, and the entry that
genuinely needs them gets skimmed with the rest. Do not promote an L1 choice, a taste question, or a
"just so you know" into a decision to avoid an empty list. (`ship` step 0 is the same: the placement
test clearing means no question is asked at all.)

**Brief where decisions are reported, not where work is parked.** In `run-cycle`, the per-cycle
`BLOCKED-ITEM:` entry keeps its existing short form — those ledger entries govern termination, and
adding briefing work to the parking path slows the run. The briefing happens once, at the End-of-Run
Report, synthesizing ledgers that already exist. `handoff`/`resume` draw the identical split across two
skills instead of two steps: `handoff` only names a decision-class item (§1's short entry shape,
applied to a decision rather than a blocker); `resume` is where the full four-part briefing happens,
grounded fresh in whatever is true when someone is actually about to act on it.

**Write the briefing in the session's language**, per
**[continuity-docs.md §5](./continuity-docs.md#5-output-language)** — the four-part shape is the
contract, not the English wording of these examples. Decision IDs (`HD-01`) stay literal.
