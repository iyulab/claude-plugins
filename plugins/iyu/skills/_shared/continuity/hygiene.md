<!-- Section 3 of the shared continuity contract. Index of all sections: ../continuity-docs.md -->

## 3. Hygiene pass

Apply whenever continuity docs are written — every `run-cycle` STEP 5, every `handoff` run:

1. **Migrate every completed phase/item out of `ROADMAP.md`** — not only ones completed just now.
   Any already-completed leftover found is migrated too. This is invariant *enforcement*, not an
   event handler, and it is what makes pre-existing bloat converge without a special cleanup pass.
2. **Append to `HISTORY.md`** in the format above, beside `ROADMAP.md`. Never duplicate detail into
   it; deep dives start at the index and follow the reference. **Live-window cap**: `HISTORY.md`
   keeps only its most recent 30 entries live (newest first, per the existing format). Whenever the
   file holds more than 30 entries, move the oldest entries — enough to bring the live file back to
   30 — into `<root>/HISTORY-ARCHIVE-{NN}.md`, appending them there oldest-first (so the archive
   itself still reads chronologically). Start `{NN}` at `01`; once `HISTORY-ARCHIVE-{NN}.md` is at
   or past ~150 lines, the next overflow starts `{NN+1}` instead of appending further. Nothing is
   deleted — only relocated. Add `> Archive: [HISTORY-ARCHIVE-01.md](HISTORY-ARCHIVE-01.md)` under
   `HISTORY.md`'s own top-of-file link the first time an archive is created (update the number if it
   has since rolled past 01).
3. **Rewrite `HANDOFF.md` to current + next only** (if the project keeps one). Past-session
   narrative is dropped, not accumulated.
4. **`STRANDS.md` — update, then compress.** This is the one step both `run-cycle` (per completed
   cycle) and `handoff` (per closing session) apply identically — "this unit" below means whichever
   produced the update, recorded literally as `cycle-{NN}` or `session-{YYYY-MM-DD}`.

   **Find the sections by their heading lines only.** A section is the line that *is* its heading —
   `## 진행 중`, `## 중단됨 …`, `## 완료·졸업 …` at the start of a line — never the same words quoted in
   a header note, a comment, or prose (§2 has every other reference use the short form, so the words
   do appear elsewhere). Before editing, confirm each of the three heading lines occurs exactly once.
   If one is missing or duplicated, do not repair it and do not guess which is real — report it and
   leave the ledger as is; an edit anchored on the wrong occurrence is how entries end up inside a
   quote.

   **Count each unit once.** If the matching entry's `최근` already names this unit, it is current —
   change nothing. That covers a second `handoff` on the same day (`session-{date}` again) and a
   `handoff` that closes a `run-cycle` run: that run's cycles already recorded themselves as
   `cycle-{NN}` units, so the closing handoff records no unit of its own.

   **Update (transition procedure):**

   a. Identify the strand this unit predominantly served — the `ROADMAP.md` phase advanced, or a
      short ad-hoc label (e.g. `"사용자 요청: 로그인 버그 긴급 수정"`). If a session genuinely
      advanced more than one distinct strand substantially, apply steps b–e once per strand rather
      than picking one.
   b. If it matches the current `## 진행 중` entry: increment its cumulative count and update
      `최근` to this unit.
   c. If it differs from the current `## 진행 중` entry: move that entry to `## 중단됨`, recording
      this unit's strand name as the one-line transition reason; start a new `## 진행 중` entry for
      this unit's strand (시작 = this unit).
   d. If this unit resumes a strand currently listed under `## 중단됨`: move it back to
      `## 진행 중`, keeping its original 시작 date and adding this unit to its cumulative count.
   e. If this unit's `## 진행 중` strand reaches completion (its `ROADMAP.md` phase migrates to
      `HISTORY.md` in this same hygiene pass): move its `STRANDS.md` entry to `## 완료·졸업` as one
      line with the date range — the same migration `HISTORY.md` just received, recorded in both
      places. This is what closes the gap a `handoff`-only session used to leave open: a phase
      finished without ever running `run-cycle` now graduates its strand in the same pass that
      migrates it to `HISTORY.md`, not never.
   f. **Settle the stale** (`handoff` only, once per closing session, after a–e). Steps b–e move an
      entry only when a unit names it, so a strand that ran once and was never named again would
      stay under `## 진행 중` forever. For every `## 진행 중` entry this unit did not advance, take
      the newer of its `최근` and `확인` dates; when that is more than **14 days** before today (the
      figure `L11` warns at; a project's own instructions may set another), settle the entry — one of
      three ways, chosen from evidence and never put to the owner: **graduate** it when its work is
      done (its phase already sits in `HISTORY.md`) as in step e; **stop** it — move it to
      `## 중단됨` with the one-line transition reason and a `재개 조건` — when nothing is working on
      it; **keep** it only when the strand was looked at this session and is still the intended next
      work (its phase is open in `ROADMAP.md`, or `HANDOFF.md` `## Next` names it), by appending
      `확인: {today} — {one line: why it stands}`. In doubt, stop: `## 중단됨` is never archived or
      dropped, so nothing is forgotten, and `dormant-strand-review` judges it later. The age counts
      from that act of looking and from nothing else, so a mechanical rewrite or bulk move of the file
      does not restart the clock. Report which entries were settled and how in `## State of play`.

   Create `STRANDS.md` with just the `# STRANDS` header and empty sections if it does not exist yet.

   **Compress (archives instead of dropping):** `## 진행 중` and `## 중단됨` are **never archived or
   dropped** — they are active state, and this document exists specifically so a thread in either
   section is never silently forgotten. `## 완료·졸업` keeps only its most recent 10 entries live;
   older ones move to `<root>/STRANDS-ARCHIVE-{NN}.md` (same `01` / ~150-line rollover rule as
   `HISTORY-ARCHIVE-{NN}.md` above), appended oldest-first. `## 중단됨` entries stay in place until
   either resumed (step d, above) or removed by hand once a human has accepted a `backlog-discover`
   `dormant-strand-review` `폐기` verdict (`backlog-discover`'s P9) — hygiene itself never reads
   `backlog-discovery/` proposals and never infers a retirement from an unreviewed one.
5. **Link line** — keep `> History: [HISTORY.md](HISTORY.md)` at the top of each continuity doc
   (create on first migration) so history stays one hop away.
6. **Size signal** — a continuity doc or entry over its §7 `L01` budget *after* migration means
   detail is living at the wrong layer: split phase detail into `<root>/plans/` and leave links.
   Budgets are in characters, not lines — a single line can carry thousands of characters.
   **`HANDOFF.md` over its document budget is rolled in this pass, not only reported** — every session
   opens by reading it whole. Move the longest explanations out, largest first, to a file under
   `<root>/plans/` (or the ledger or `HISTORY.md`, when that is their home), leaving each entry its
   line, the fields §7 requires of it and a link, until the file is within budget or only that is left.
7. **Run the structural checks** (§7) on the docs as this pass leaves them — run the script,
   `sh <this directory>/../scripts/docs-lint.sh <root> [file...]` — and fix what fails. Moving content
   between files is what breaks relative links (a section moved to `plans/` keeps links written for
   its old directory), so name every file this pass wrote or moved content into outside the four
   continuity docs as a `[file]` argument (a path relative to `<root>`): it gets the `L07` link
   check, resolved from its own directory. The archives (`HISTORY-ARCHIVE-*.md`,
   `STRANDS-ARCHIVE-*.md`) are checked without being named.

Hygiene is doc upkeep. It never gates a run's termination: inside `run-cycle` a failed check is
fixed in the same pass or carried into the next one, and the run goes on. Only `handoff` — the step
that hands the docs to a reader who was not there — refuses to finish on an error-class failure
(§7).
