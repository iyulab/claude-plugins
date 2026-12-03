<!-- Section 2 of the shared continuity contract. Index of all sections: ../continuity-docs.md -->

## 2. What belongs in each document

**The invariant: completed work does not live in a continuity doc.** `ROADMAP.md` and `HANDOFF.md`
are what a human — or a fresh session — reads to find *remaining* work fast. Without this rule both
grow monotonically until "what's left?" is buried under "what's done".

| Document | Holds | Never holds |
|---|---|---|
| `ROADMAP.md` | Phase-level directions, remaining only. Known unknowns and investigation needs. Standing tracks (§4) | Completed phases. **Cycle numbers** — it is a backlog, not an itinerary |
| `HANDOFF.md` | What is in flight and what comes next, anchored to backlog phases | Past-session narrative. Anything already done |
| `HISTORY.md` | A pure index, newest first, one compressed entry per completed phase | Detail — cycle logs and git history are the record |
| `STRANDS.md` | Which dominant strand each cycle or session served, and interruption/resume transitions | Task detail (cycle logs own that), issues (issues/ owns that), completed-work narrative (HISTORY.md owns that), a session's current-vs-next snapshot (HANDOFF.md owns that — STRANDS.md is the cumulative cross-session record HANDOFF.md deliberately does not keep) |

**Not in this table: `<root>/stages/` and `<root>/missions/`.** The stage contract keeps passed scenarios on purpose — that is what "done" is made of — and the missions file keeps achieved missions on purpose — walking them again is how a regression shows — so the completed-work invariant above does not apply to either, and `docs-lint` reads neither. Definitions: [stages.md](../stages.md), [missions.md](../missions.md).

**Every fact has one home.** The documents above overlap in subject, so each kind of fact is
written in exactly one place; every other document cites its ID or links to it and never restates
it. A restated copy is accurate the day it is written and drifts from then on — the reader then has
two answers and no way to tell which is current.

| Fact | Its one home | Elsewhere |
|---|---|---|
| Remaining work and its phase order | `ROADMAP.md` | `HANDOFF.md` `## Next` holds the next session's slice of it, by reference |
| What waits on a human — owner-gated acts, resource blocks, criterion requests | `HANDOFF.md` `## Waiting on you` | cited by ID (`HD-03`) |
| What waits on time or a third party and the agent can check by command, with no owner act — the test is who unblocks it ([decision-briefing.md §1](../decision-briefing.md)) | `HANDOFF.md` `## Watching` | cited by ID (`W-03`); the briefing carries a count and what changed, not the entries |
| Decisions and their review state | the project's decision ledger, when its instructions define one; otherwise `HANDOFF.md` `## Decided this session` | with a ledger, `HANDOFF.md` carries the entry IDs, a count and the link — not the entries |
| Open and interrupted strands | `STRANDS.md` | — |
| Completed work, released versions | `HISTORY.md` — or, for versions, the project's own release record (`CHANGELOG.md`, tags) when it keeps one | linked, never re-listed |

**A project without a roadmap file.** Some repositories take their work from outside — an issue
tracker, a shared queue, the owner's instructions — and keep no `ROADMAP.md`. Such a project says so
with one line at the head of `HANDOFF.md`: `Backlog source: <where work comes from, and how to read it>`.
While that line is there and `ROADMAP.md` is not, no skill of this plugin creates the file or reports
it as missing; wherever one says to read or scan `ROADMAP.md`, it reads the declared source instead,
read-only and in the way the line describes, and takes phase order from whatever that source records.
`## Next`, `HISTORY.md` and the goal-gap review work as before. A source that cannot be read in this
session is reported as unread — it is never treated as empty, so it never supports a claim that the
work has run out. A `run-cycle` that claims exhaustion
records the read on its token line as `backlog-source: read — <what it returned>`.

**`STRANDS.md` and `HISTORY.md` are the two continuity docs with no other structural size ceiling.**
`HANDOFF.md` is rewritten current+next every time and `ROADMAP.md` only holds what remains — both
self-bound. `STRANDS.md`'s `## 중단됨` entries persist until a human retires them, and `HISTORY.md`
is by design a never-pruned index. Both keep a **live window** and roll overflow into numbered
archive files instead — see §3 step 2 (`HISTORY.md`) and step 4 (`STRANDS.md`). Nothing already
written to either is ever deleted, only relocated.

A **strand** is identified by the concern it serves (a `ROADMAP.md` phase title, or a short ad-hoc
label for off-roadmap work like `"사용자 요청: 로그인 버그 긴급 수정"`), not by the *kind* of work a
cycle did — the same strand can be advanced by a bugfix, a phase push, a discussion/decision, or a
docs cycle. `STRANDS.md` format:

```markdown
# STRANDS
> History: [HISTORY.md](HISTORY.md)
> Archive: [STRANDS-ARCHIVE-01.md](STRANDS-ARCHIVE-01.md)  <!-- omit this line until an archive exists -->

## 진행 중
- {strand} — 시작: {date} ({unit}), 최근: {date} ({unit}) (누적 {k}회) — 확인: {date} — {한 줄 사유}  <!-- 확인 part only on a strand kept by step 4 f -->

## 중단됨 (복귀 검토 후보)
- {strand} — 마지막: {date} ({unit}) — 전환 사유: "{한 줄: 무엇으로 전환했는지}" — 재개 조건: "{한 줄}"

## 완료·졸업 (최근 10건 — 이전 이력은 archive 참조)
- {strand} — {date range}
```

`{unit}` is written literally as `cycle-{NN}` (when `run-cycle` writes it) or `session-{YYYY-MM-DD}`
(when `handoff` writes it) — never a bare number, so provenance survives the merge.

**An entry is its one line.** Nothing is written beneath it — no per-cycle progress, no running
tally of what each run did. That is a chronology, and its home is the cycle logs and `HISTORY.md`;
appended under a strand, it is how a ledger grows to tens of kilobytes while still holding only a
handful of strands. The entry's own fields (`시작`, `최근`, `누적`) are the whole record a strand
needs here. The one optional addition is `확인` (step 4 f): a dated one-line reason a strand is kept,
written only after someone actually looked at it. STRANDS takes no "current" or "next" field either — that is `HANDOFF.md`'s snapshot.

Every other reference to these sections, in any file, uses the short prefix shown above without
the parenthetical (`## 진행 중` / `## 중단됨` / `## 완료·졸업`) — this is the established
convention, not an inconsistency; only this canonical template carries the full descriptive text.

`HISTORY.md` entry format:

```
- **{YYYY-MM-DD}** {phase} — {one-line outcome} (cycle-NN)
```
