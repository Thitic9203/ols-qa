# TC change format — tracking sheet (step 12)

Read from [SKILL.md](../SKILL.md) only at step 12, when the project config names `{TC_TRACKING_SHEET}`.

Only when the project config names `{TC_TRACKING_SHEET}`. Run it after step 11, once for the whole request — also when update mode found nothing to change, so a file whose results are now complete still gets its row.

**Gate — results must be attached (work-owner rule, 2026-10-18).** Read the release TC file fresh and check its `Test Result Link` column: **every** data row must carry a real link (a `hyperlink`, a link in `textFormatRuns`, or a `HYPERLINK` formula). Text such as `Link` with no URL does not count. If any row lacks one, add **no** tracking row for that file: tell the user which Test Case IDs still need a result link and that the row will be added when the TC is sent again with every link in place.

1. **Pick the tab per card** (tab names come from the project guide: `{TC_TRACKING_BUG_TAB}`, `{TC_TRACKING_CR_TAB}`, `{TC_TRACKING_IMPROVEMENT_TAB}`), checked in this order:
   1. Jira issue type is **Bug** → `{TC_TRACKING_BUG_TAB}`.
   2. Card summary contains **`CR` as a separate upper-case word** (regex `(?<![A-Za-z])CR(?![A-Za-z])` — matches `[CR] …`, `CR-2508-005 …`, `[HOTFIX][CR] …`; not `CREATE`, `Screen`) → `{TC_TRACKING_CR_TAB}`.
   3. Otherwise → `{TC_TRACKING_IMPROVEMENT_TAB}`.
   Read the issue type from Jira; never infer it from the title. A tab name missing from the guide → ask, then save it there.
2. **Read the target tab** (header row + every data row) and its formats: dropdown lists, people chips, date formats, which cells carry links. Treat the sheet as shared with others (it may be customer-facing) — never edit existing rows unless the user asks.
3. **One row per file** from this run. If the tab already has a row for the card (match the key column), do not add a second one — show that row and ask whether to update it.
4. **Build every column** from the project's column rules (`{TC_TRACKING_COLUMN_RULES}` in the project guide: header name → value rule, per tab). Columns are found by header name, never by letter. Header names, fixed status values and dropdown values are project-specific — take them from the guide only. Rule kinds the guide may use:

| Rule kind | Value written |
|---|---|
| card summary | Jira `summary`, verbatim |
| card key | the key, linked to the Jira issue |
| owner | people chip of the TC owner |
| TC file link | the guide's link label, linked to the new TC file |
| fixed value | the exact value the guide names (must be in the column's dropdown, if any) |
| same release | copied from rows whose TC link points to a file in the **same release folder**; none → ask |
| release date | the date in the release folder name — the next such date on or after today (e.g. `Release 04_Nov` → 4 Nov; a December run for `Release 05_Jan` → 5 Jan of next year), written as a real date |
| next number | highest whole number in the column + 1 |
| empty | left blank |
| ask | no rule yet → ask |

   A header with no rule in the guide → ask, then save the rule there. Every value for a dropdown column must be in its list. A value the rules cannot fill, or any doubt (no matching release rows, a date that reads two ways, a header the rules do not know) → **ask before adding**, all questions in one message.
5. **Final confirm.** Show the target tab per card and the rows exactly as they will be written (one table, every column) and wait for the user to say confirm. Without it, write nothing.
6. **Append.** Insert the rows after the last data row, copy the format of the last data row onto them (`copyPaste` `PASTE_FORMAT`, so dropdowns and chips match), then write the values with `updateCells` — links as `textFormatRuns` with `format.link.uri`, owners as people chips, dates as numbers with a day/month/year format.
7. **Verify.** Read the new rows back: every value equals the confirmed table, dropdown values are in their lists, links and chips are present. Report the row numbers written.

Never invent a status, date or link. If the sheet shows an existing error (for example a date whose stored value differs from what it displays), tell the user — do not fix it unasked.
