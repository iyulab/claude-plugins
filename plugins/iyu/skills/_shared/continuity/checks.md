<!-- Section 7 of the shared continuity contract. Index of all sections: ../continuity-docs.md -->

## 7. Structural checks

The rules above already set ceilings — a 30-entry `HISTORY.md`, a 10-entry `## 완료·졸업`, a
`ROADMAP.md` free of completed work. Stated as advice, they erode: a cap that nothing checks is
passed one entry at a time, and a "remaining work" roadmap ends up holding more completed checkboxes
than open ones. So the hygiene pass ends by **checking** the docs it leaves, not by trusting that it
followed itself. The codes are stable.

**The checks are a script: `../scripts/docs-lint.sh <root>`**. It takes the root
already resolved (§1), only reads, and prints one verdict per code in the order below — `PASS`,
`FAIL` (error class), `WARN` (warn class) or `UNCHECKED` — each followed by its findings with file
and line, then a `Result:` line. It exits 1 only when an error-class check found a violation. Read
its report rather than re-checking by eye; a report without a `Result:` line means the script did
not finish, so every code counts as unchecked. Only where `sh` cannot run at all are the checks
applied by reading.

**Error class** — fix before the hygiene pass is done. `handoff` does not commit or report while
one fails.

| Code | Check | The fix |
|---|---|---|
| `L04` | No completed item remains in `ROADMAP.md` or in `HANDOFF.md`'s `## In flight` / `## Next` — no `[x]`, no item marked done | a finished item migrates (§3 step 1). A finished sub-piece of an item still open is **removed** — its record is the cycle log and git, and `HISTORY.md` receives it when the item itself closes; the item's line then speaks only of what remains |
| `L05` | Every `## Waiting on you` entry carries `Registered` and `Blocks`; a resource-blocked entry also `Blocker` · `Tried` · `Unblocks` | add the missing field from the evidence. A missing `Registered` is the date of the commit that first added the entry (`git log -S'<entry heading>'`); only when that finds nothing is it today's, marked `(recovered)` |
| `L07` | Every relative link in a continuity doc, in the cold-storage archives, and in any file the pass named as an argument (§3 step 7) resolves | correct the path (for a moved section, rewrite it for the new directory), or drop the link if its target is gone |
| `L10` | `HISTORY.md` ≤ 30 live entries · `## 완료·졸업` ≤ 10 entries · each of the three `STRANDS.md` heading lines occurs exactly once · no `STRANDS.md` entry has lines beneath it | archive the overflow (§3 steps 2, 4). Lines under a strand entry are relocated to the current `STRANDS-ARCHIVE-{NN}.md` under a heading `## {strand} — relocated progress ({date})`, so the archive keeps graduated entries and relocated detail apart — relocated, never deleted. A missing or duplicated heading is the one failure not to repair (§3 step 4): report it |

**Warn class** — report, never block.

| Code | Check |
|---|---|
| `L01` | Character budgets: an item or entry 1,200 · a `STRANDS.md` entry 800 · the `Updated` line 300 · `ROADMAP.md` 60,000 · `HANDOFF.md` 20,000 · `STRANDS.md` 12,000 |
| `L06` | A document restates a fact whose home (§2) is another document, and the two differ. Telling a restatement from a citation takes reading, so the script always reports this one `UNCHECKED` and the pass judges it |
| `L08` | A `## Waiting on you` entry registered more than 14 days ago — the gate is going stale; say so where the owner reads it first |
| `L11` | A `## 진행 중` entry whose newer of `최근` and `확인` is more than 14 days before today — a strand nothing advanced and nobody confirmed; step 4 f settles it. A `handoff` that ran step 4 f leaves none |

**What a failure means where:**

- **`handoff`** — fix every error-class failure before its commit. One the rules forbid fixing
  (a duplicated `STRANDS.md` heading) is reported as the first line of `## State of play`, not
  silently passed. Warnings go in `## State of play` too.
- **`run-cycle`** — fix what the pass can fix in the same STEP 5. Anything left is carried as a
  Carry-Forward item; the run is never stopped by it.
- **A check that cannot be evaluated** — a format this section does not recognize, an unreadable
  file — counts as passed and is reported as unchecked. Every failure to reach a verdict fails toward
  finishing: a missed check is caught by the next pass, a handoff that cannot finish strands the
  session.

`L04` reads what the document marks as done — checkboxes, a done status, a completion mark in a
table row. A `ROADMAP.md` written as prose that marks nothing is not guessed at: report it once as
unchecked under `L04`, and let the next migration that touches it bring it into a checkable shape.
The script counts a checked box, a done mark (✅ ✔ ☑) that opens an item or heading, and a table
cell holding nothing but a done mark or word. A mark mid-line usually records a finished sub-piece;
the script leaves it to the pass, which removes it under the `L04` fix above.

The script matches the handoff's section headings (`## In flight`, `## Next`, `## Waiting on you`)
and entry fields (`Registered`, `Blocks`, `Blocker`, `Tried`, `Unblocks`) as literal English
tokens (§5), `STRANDS.md`'s three headings by their exact text (§2), and `HISTORY.md` entries in
the §2 `- **{YYYY-MM-DD}**` form; a `HISTORY.md` with no entry in that form is reported unchecked.
