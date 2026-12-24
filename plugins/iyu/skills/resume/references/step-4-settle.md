# resume step 4. Settle what needs deciding — decide it, don't hand it back

Read when the step starts. The rules it is held to are in [SKILL.md](../SKILL.md); step and rule numbers here are its own.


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
  ([decision-briefing.md §1](../../_shared/decision-briefing.md)), on every such entry,
  carried ones included: a step you can run now with no gate moves to `## Next` as `[auto]`, a runnable but
  gated one is a G, and only a step you cannot run stays as an H, saying what stops you.
- **Decision-class** — brief it per
  [decision-briefing.md §2](../../_shared/decision-briefing.md): the decision in one
  line, **at least two grounded options** (feasibility and cost from what you read in step 2 or the
  grounding pass below — never invented), the **cross-lens read**
  ([decision-lenses.md](../../_shared/decision-lenses.md), only the lenses that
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
  [philosophy-alignment-guide.md](../../mindset/references/philosophy-alignment-guide.md) and recommend it with the option it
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
