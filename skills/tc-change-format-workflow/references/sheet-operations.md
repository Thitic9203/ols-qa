# TC change format — sheet operations (steps 6–10)

Read from [SKILL.md](../SKILL.md) at step 6 (update mode) and at steps 7–10. `T` = the template tab of the new file; N = data rows.

## Update mode — compare and rewrite

Runs at step 6, **before** the confirm, so nothing touches the release file or the source yet.

1. `create_file` a **scratch spreadsheet in the user's own My Drive** (no `parentId`, never a release folder). `copy_sheet_to_another_spreadsheet` the source tab and the existing file's template tab into it, and build the expected table there (rule columns, owner names). The scratch spreadsheet is the only file this workflow may `trash_file`.
2. Match rows by `Test Case ID` — but first check that the IDs still mean the same case: the source row count differs from the existing file, or a matched pair's `Test Title` differs → the source was renumbered: match by `Test Title` instead, and show in the step 6 table how many cases matched by title, were added and are gone. In a temporary `chk` tab, flag per row: case added (in source, not in file) · case gone (in file, not in source) · cells that differ, per column. Compare **all 13 columns** — the source wins on every column, including results such as `Test Status`, links and comments. Owner: compare the chip e-mail with the mapped e-mail. Also compare the file name with `<KEY> <current card summary>`.
3. Read the flags (numbers only, no retyping), then `trash_file` the scratch spreadsheet; refused → give the user its link to delete by hand and carry on.
   - **Nothing differs** → write nothing. Tell the user the file already exists, with its release folder and link, and that it is up to date.
   - **Something differs** → show the differences as a table (case · column · now in file → from source; cases added; cases gone; new file name if the card was renamed) and wait for a yes.
     - Cases gone from the source are **never deleted without asking** — list them and ask: delete or keep. Kept cases stay after the source rows.
4. After the yes, in the existing file: save kept rows (if any) to a temporary tab with `copyPaste`; rewrite rows 2…N+1 from the source exactly as step 8 does (insert rows by copying the format of row 2, or delete surplus rows); put kept rows back after them; rename the file if asked; then run step 9 (tidy) and step 10 (verify) on the whole table.
5. Report **"updated"** with the file link and what changed (cells changed X, cases added Y, cases deleted Z / kept W) plus the step 10 numbers.

## 7. Create

Immediately before creating, search the release folders again for a file starting with `<KEY> ` — the check from step 6 is not enough. Found now → stop and switch to update mode.

1. Create the release folder only if the user asked for a new one (`create_file`, `contentMimeType: application/vnd.google-apps.folder`).
2. `copy_file` on `{TC_TEMPLATE_SHEET}` with `parentId` = release folder and `title` = file name. The copy keeps the coloured dropdowns, borders and header exactly.
3. `get_spreadsheet` on the copy: one tab; note its `sheetId`.

## 8. Fill — copy, never retype

Retyping non-ASCII text risks changing it. Copy inside Google Sheets instead. In one `update_spreadsheet` request where possible:

1. `copyPaste` (`PASTE_NORMAL`) template row 2 onto rows 3…N+1, so every data row has the sample row's format and dropdowns.
2. `copy_sheet_to_another_spreadsheet` — the source tab into the new file (arrives as `Copy of <tab>`).
3. One `copyPaste` (`PASTE_VALUES`) per mapped `copy` column, rows 2…N+1, from the copied tab into the template tab.
4. `update_values` for the rule columns with the rule values.
5. **Owner → people tag:** `updateCells` on the owner cells with
   `{"userEnteredValue":{"stringValue":"@"},"chipRuns":[{"startIndex":0,"chip":{"personProperties":{"email":"<e-mail>","displayFormat":"DEFAULT"}}}]}`
   (fields `userEnteredValue,chipRuns`). The chip then shows the person's name.
6. A URL (if any) → `=HYPERLINK("<url>","<visible text>")` with `update_formulas`.

## 9. Tidy the sheet

1. `deleteDimension` ROWS from N+1 to the end (keep header + N rows only).
2. `deleteDimension` COLUMNS after the last template column.
3. `updateBorders` on the whole table — `top`, `bottom`, `left`, `right`, `innerHorizontal`, `innerVertical` all `SOLID` width 1 — so every line is visible. Do not rely on the template's borders: a template can mix black and light-grey lines.
4. **No line may wrap:**
   - `repeatCell` `wrapStrategy: OVERFLOW_CELL` on the table, then `autoResizeDimensions` COLUMNS. Add 16 px to each resulting width.
   - Dropdown (chip) columns are wider than their text; auto-size leaves them too narrow. Set them by hand (measured: a `Core`/`Edge` column 110 px, a status column 140 px).
   - `repeatCell` `wrapStrategy: WRAP` back on the table.
5. **Row heights:** `autoResizeDimensions` on ROWS does not size multi-line cells (it set every row to 20 px in testing). Instead, in a temporary tab, put
   `=MAX(ARRAYFORMULA(LEN(T!A2:<L>2)-LEN(SUBSTITUTE(T!A2:<L>2,CHAR(10),""))+1))` (T = the template tab, `<L>` = its last column letter — `M` for the 13-column default mapping) and fill it down N rows (`copyPaste` `PASTE_FORMULA`);
   set each data row to `lines × 18 + 8` px and the header row to its template height. Check one known row first: the data row with the most numbered steps (N numbered lines must give N). Not equal → set no heights, keep the template heights and report `row heights not set`.

## 10. Verify — in the sheet, with a control

1. Add a temporary tab `chk` with one formula per column comparing the template tab with the copied source tab,
   e.g. `=SUMPRODUCT(EXACT(T!A2:A16,'Copy of {ISSUE_KEY}'!C2:C16)*1)`. A rule column compares with a helper column in `chk` that applies the rule to the copied source, e.g. `=IF(LEFT('Copy of {ISSUE_KEY}'!<col>2,3)="AC_","Core",IF(LEFT('Copy of {ISSUE_KEY}'!<col>2,3)="EC_","Edge","<answer>"))`. Each must equal N. A column ≠ N → re-run step 8 for that column once; still ≠ N → keep the copied tab, stop this tab as failed and report the column and its count.
2. `=ROWS(T!A:A)` must be N+1; `=COUNTA(T!A2:A)` must be N.
3. A **negative control** that must be 0 (compare a column with a different column). Not 0 → the check is broken; do not trust it.
4. Read `chk`, then delete `chk` and every copied tab. The file must end with the single template tab.
5. Read back with `get_spreadsheet`: every table cell has `SOLID` on all four sides; every owner cell has a `personProperties` chip with the expected e-mail; the dropdown cells keep `customUiMode: CHIP`.

Report as numbers: `rows N/N`, `cells X/Y`, `tags X/N`, `borders X/Y` — and say what each was measured from.
Borders and wrapping are what people **see**; API values are not proof of that. Ask the user to open the file and confirm before calling the job done.
