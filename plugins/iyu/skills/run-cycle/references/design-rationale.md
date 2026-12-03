# Development Cycle Runner — design rationale

**Contents** — Why cycles at all · The failure mode the roadmap rule prevents · Why STEP 5 derives scope instead of only inheriting it · Why decisions are leveled L0–L3 · Why `allowed-tools` includes unscoped Bash · Why the logs are the memory · Why `Agent` is pre-approved rather than gated behind a prompt

Why `/iyu:run-cycle` has the shape it does. Read this when changing the skill's structure; the skill
body itself carries only the rule that follows from each point.

## Why cycles at all

A single upfront N-cycle plan followed by sequential execution is indistinguishable from one large
implementation — the "cycle" structure adds no discovery value. Real iterative work requires each
cycle to:

1. Re-check assumptions made at the start
2. Absorb what previous cycles learned
3. Be able to **change the plan** when reality diverges
4. **Derive the follow-on its own output now implies** — work that could not have been specified
   before the cycle existed

The per-cycle structure exists to keep that overhead bounded while leaving room for mid-flight
re-planning.

## The failure mode the roadmap rule prevents

The seductive trap — observed in real runs — is to label a plan "directional" while filling it with
a **cycle-numbered scope table** (Cycle 1 = X, Cycle 2 = Y, … Cycle N = Z). That is not a directional
roadmap; it is a binding N-cycle plan wearing a directional label, and it collapses the multi-turn
structure back into a single turn.

Hence: the roadmap must not know cycle numbers. Concrete scope exists for exactly one cycle — the one
you are in. The scope of cycle K+1 is *not yours to decide now*; it is decided by cycle K's STEP 5,
because only then do you know what cycle K revealed. This is **just-in-time scoping**: plan one
cycle, run it, let it tell you the next.

## Why STEP 5 derives scope instead of only inheriting it

Just-in-time scoping has a second half that is easy to miss: a cycle's *own output is a source of
the next cycle's scope*. A capability, once built, implies follow-on work that could not have been
named before it existed — you build single-file upload, and only then do "validate the upload",
"accept multiple files", "handle the empty/oversized case" become concrete.

**Failing to derive this emergent scope is the early-termination failure the user feels as "it only
did the initial plan and quit"**: a cycle finds no defects, sees a stable roadmap, writes
"Next-Cycle Scope: none", and stops — even though the capability it just built is visibly incomplete
to any user, developer, or operator of it.

Deriving it is not scope creep, because the autonomy bound is strict (the derivation gate in
STEP 5): only pattern-following completion inside the project's **declared role** is taken
autonomously. Anything opening a new product direction, dependency, paradigm, or a trade-off only the owner can
weigh is routed to proposals; a reversible trade-off inside the declared role is decided and ledgered. "Frontier exhausted" stays a legitimate terminal state — it just has to be a
*stated judgment* carried by the `FRONTIER-EXHAUSTED:` token, not an empty blank.

### Worked examples of the derivation gate

- **Autonomous-eligible** — the codebase already has a drag-drop pattern elsewhere, so extending it
  to the new surface is pattern-following; adding validation to a new upload path.
- **Discussion / proposal-only** — introducing drag-drop where no such pattern exists yet;
  "multi-file" when it would change the product's data model.

The distinction is not size. It is whether the project has already committed to the pattern.

## Why order is not a gate

Defined in [continuity-docs.md §4](../../_shared/continuity/next-scope.md). The failure it closes takes
four small steps, each locally reasonable. The owner says «proceed in order». The first phases then
all wait on people or outside parties. A later, independent phase is read as unable to start
«because it comes later», so it is filed as a pending decision — which satisfies «done or parked»,
lets `FRONTIER-EXHAUSTED:` through the audit, and ends the run with budget left. `handoff` then
copies only the front of the roadmap into `## Next`; a run's Preparation and `resume` read `## Next`
first, so the startable phases disappear from every ledger and the next session concludes there is
no work and sends the user to discover new phases.

The roots, and the rule that answers each:

- **Order read as blocking.** «A then B» fixes which goes first when both can start; it says nothing
  about B being able to start while A waits on someone else. A dependency has to be named, so the
  four-way classification has no «later in the order» class.
- **`## Next` as a prefix of the roadmap.** When the prefix is all blocked, the slice a session
  reads holds no startable work. Next is derived by descending the order past blocked items.
- **Parking without a named dependency.** A label (`discussion`, pending) costs nothing to write, so
  the auditor checks the reason behind it, and a reclassification made to answer an audit finding is
  judged the same way — a cycle that only relabels cannot pass.
- **A direction mistaken for an empty backlog.** A phase that is only a direction is under-decomposed;
  its next step is decomposition (with whatever technical survey it needs), not new-phase discovery.

## Why decisions are leveled L0–L3

The levels key on **two axes — stakes × reversibility (two-way vs. one-way door)**. A capable
delegate does not escalate by *importance* alone; they escalate what is **irreversible or
theirs-alone**, and self-decide what is reversible. Asking about every consequential-sounding choice
is the "asks the boss about every little thing" failure; deciding irreversible things alone is the
opposite failure. Reversibility is what separates them.

The levels are an **explanatory overlay**, not new machinery: they map onto constructs that already
existed, and the operational markers are unchanged (L2 keeps `BLOCKED-ITEM:`, L3 keeps
`HUMAN-NEEDED:`). The **in-dubio-pro-autonomy** bias — L1 when ambiguous — is safe precisely because
the Decisions Ledger makes nothing self-decided hidden or unrecoverable, and because the ledger
never gates termination.

**Why a structural improvement is L1, however large.** A refactor inside the repository is a
two-way door until it is published — version control undoes it, and the Decisions Ledger names how.
Routing such findings to the human as proposals made escalation the default for the most common
thing a reflective cycle finds, which is the inversion in-dubio-pro-autonomy exists to prevent; it
also left the run working on top of defects it had already seen. Size changes how the work is
staged (this cycle, the next, or a roadmap phase), not who decides it. What stays with the human is
what is actually one-way: an act outside the repo, a change to a contract published at 1.0+, or a
direction the project has not committed to.

## Why `allowed-tools` includes unscoped Bash

Development execution requires arbitrary build/test/lint/git commands across unknown projects;
scoping would require per-project edits. Accepted deliberately. A narrow-surface skill scopes it
instead (`telemetry-az`: `Bash(az *)`).

## Why the logs are the memory

The skill runs on the **host agent's native loop and context management** — it does not wrap itself
in an external reset loop. But native context can be compacted or summarized mid-run, so a cycle
must never depend on remembering earlier cycles from conversation alone. Reconstructing state from
on-disk artifacts makes the run survive compaction transparently. This is the thin-layer
stance: do not rebuild context machinery the harness already owns — just keep durable state complete
enough to survive it.

## Why `Agent` is pre-approved rather than gated behind a prompt

`mindset`'s Rule 1 (Thin Layer) is explicit: use the harness's native subagents, don't
fence them off — a custom layer that blocks a native feature accrues debt every release the harness
adds to that feature and this skill does not. Leaving `Agent` out of `allowed-tools` would do exactly
that in practice: not by making delegation impossible, but by making every attempt stall on a mid-cycle
permission prompt, which is itself a rule-1 (Execution Rules) violation — "no interruptions within a
cycle." So `Agent` sits alongside the other execution tools, pre-approved on the same terms.

`allowed-tools` lists both `Agent` and `Task` for the same tool: Claude Code renamed the subagent
tool `Task` → `Agent` in v2.1.63 (2026-02-28), and while the old name still resolves as a
backward-compat alias on current versions, a pre-rename install only recognizes `Task`. Listing both
costs nothing (an unmatched name is simply inert) and keeps the pre-approval effective across
versions this marketplace-distributed skill actually runs on, instead of silently losing it on
whichever name that install does not recognize.

Delegation itself stays optional, not mandatory, because it trades one cost for another: a subagent
needs its own context primed with the scope before it can act, so it only pays off when its own raw
output — a wide codebase read, a verbose test run, an external research pass — would otherwise sit in
this run's context without ever needing to survive there. That is precisely the condition "the logs
are the memory" already established above: this context was never the durable record, so shrinking it
by delegating the disposable parts costs nothing the design did not already assume. STEP 0 and STEP 5
are excluded because they are the opposite case — re-planning and derivation reason over the judgment
this run has accumulated so far, which a freshly spawned subagent does not have and would have to be
re-taught, defeating the point.
