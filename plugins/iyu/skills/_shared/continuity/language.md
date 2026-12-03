<!-- Section 5 of the shared continuity contract. Index of all sections: ../continuity-docs.md -->

## 5. Output language

Every template in this plugin's skills (`## In flight`, `## Waiting on you`, `### {HD-01} …`, and
similar) is shown in English because these files are themselves written in English — it is not an
instruction to write the output in English. **Write the prose — chat responses and document
content alike — in the language the current session is actually conducted in.** A Korean-language
session produces a Korean `HANDOFF.md` and a Korean chat report; an English one produces English.
If a continuity doc being edited already has an established language (existing headings, existing
prose), match it in place rather than switching mid-document, even if it differs from the session's
language — a document should not fragment into two languages across one hygiene pass.

**Exception — literal machine-matched tokens stay in English, unmodified, regardless of session
language:** `HUMAN-NEEDED:`, `BLOCKED-ITEM:`, `FRONTIER-OPEN:`, `FRONTIER-EXHAUSTED:`, `Backlog source:`,
`backlog-source: read` and `backlog-source: unread` (the word after the colon is part of the token),
and decision IDs (`HD-01`, `D-03`). The Stop hook and cross-run references match these as literal strings; the
label after the colon, and the rest of the entry, still follows the sentence above. The same holds
for what the structural-check script matches (§7): `HANDOFF.md`'s `## In flight`, `## Next` and
`## Waiting on you` headings (a translation may follow in parentheses or after them) and the
`Registered`, `Blocks`, `Blocker`, `Tried` and `Unblocks` field labels. The session start digest
reads the `## Watching` heading and its `Check` and `Next check` labels the same way.
