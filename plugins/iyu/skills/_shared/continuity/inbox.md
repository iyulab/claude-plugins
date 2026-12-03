<!-- Section 6 of the shared continuity contract. Index of all sections: ../continuity-docs.md -->

## 6. Session-boundary inbox check

Work also arrives from outside the repo — an issue tracker, a shared work queue. The continuity docs
know only what a session wrote into them, so a session that never looks outside hands over a
`HANDOFF.md` that silently misses whatever came in, however carefully it was written.

**The project defines the inbox; the skills only run it.** If the project's instructions
(`CLAUDE.md`/`AGENTS.md`, or a user- or org-level instructions file already in context) define how to
query an external inbox, run that query at every session boundary:

| Boundary | Where |
|---|---|
| Session opens | `resume` step 2 |
| Run starts | `run-cycle` Preparation step 1 |
| Session closes | `handoff` step 2 |
| Discovery run | `backlog-discover` `issue-community`, alongside `gh issue list` |

What it returns is known work, not new discovery: a new item becomes a `## Next` candidate (or a
`## Waiting on you` entry when only the owner can act on it), a state change on a tracked item is
reflected where that item is tracked. **Record the check even when it finds nothing** — one line in
`HANDOFF.md`'s State of play (or the cycle log's Re-plan) with the date — so a later reader can tell
"checked, empty" from "never checked". A query that fails (auth, network) is reported the same way,
not treated as empty and not a blocker.

No such definition → skip without comment. This plugin names no tracker and assumes none.
