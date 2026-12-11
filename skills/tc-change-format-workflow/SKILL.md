---
name: tc-change-format-workflow
description: |-
  Copy each ticket's TCs from a Google Sheet tab into a new sheet from the release TC template in the chosen release folder; keep template styling, fill mapped columns only, owners as people tags.
  Use when given TC sheet links and asked to change TC format / move to the release template, or /tc-change-format, เปลี่ยนฟอร์แมต TC, ย้าย TC ลง template.
  Do NOT use for writing, reviewing or recording TCs.
---

# TC change format

Also triggers on: move tc to template.

Announce once: `Using **tc-change-format-workflow** to copy the TC tab into the release template.`

Talk to the user in their language and ask every question in that language. Never write to Drive or Sheets before step 6 is confirmed — the only exception is the update-mode scratch spreadsheet in the user's own My Drive, the one file this workflow may trash.

## Contents

- [Refusal-first (precondition gate)](#refusal-first-precondition-gate) · [Project config](#project-config) · [Tools required](#tools-required) · [Column mapping](#column-mapping-template--source)
- [Several tabs in one request](#several-tabs-in-one-request) · [File already made — update mode](#file-already-made--update-mode)
- Steps: [1 Intake](#1-intake) · [2 Resolve the tab](#2-resolve-the-tab) · [3 File name](#3-card-title--file-name) · [4 Read source](#4-read-the-source-tab) · [5 Release folder](#5-pick-the-release-folder) · [6 Confirm](#6-confirm-before-writing) · [7–10 Create, fill, tidy, verify](#710-create-fill-tidy-verify) · [11 Report](#11-report) · [12 Record in the tracking sheet](#12-record-in-the-tracking-sheet-final-confirm)
- [QA closing (mandatory before "done")](#qa-closing-mandatory-before-done)

## Refusal-first (precondition gate)

MUST NOT write anything without all of:

- every **TC sheet link** with a tab, readable this session;
- the **card** for each tab (Jira link, or the user's go-ahead to read the card whose key equals the tab name);
- the project config values below, and an e-mail for every owner name;
- the Google Sheets and Google Drive connectors, authenticated.

Missing any, stop in one message and ask for exactly what is missing.

## Project config

All project values come from the **user's** `references/*-guide.md` in the workspace (section "TC change format"), or are asked in the session and then saved there. Never read them from the Helix repo.

| Value | Meaning |
|---|---|
| `{TC_TEMPLATE_SHEET}` | The release TC template as a **Google Sheet** (one tab, header in row 1, row 2 a formatted sample row) |
| `{TC_RELEASE_ROOT_FOLDER}` | Drive folder whose sub-folders are the releases (default name pattern `Release <DD>_<Mon>`) |
| `{TC_OWNER_EMAIL_MAP}` | Owner name → Google account e-mail, for people tags — keep it outside any public repo |
| `{TC_TRACKING_SHEET}` | Optional. The sheet where each delivered TC file gets a row (step 12) |
| `{TC_TRACKING_BUG_TAB}` · `{TC_TRACKING_CR_TAB}` · `{TC_TRACKING_IMPROVEMENT_TAB}` | With the tracking sheet: the tab for each card kind (step 12.1) |
| `{TC_TRACKING_COLUMN_RULES}` | With the tracking sheet: header name → value rule, per tab (step 12.4) |
| Column mapping / value rules | Optional override of the defaults below |

If a value is missing, ask the user. Never guess an ID or an e-mail.

Use a Google Sheet template, not an `.xlsx` uploaded by base64: retyping base64 is not reliable (a 14 KB file came back 30 bytes longer in testing) and an xlsx loses dropdown colours.

## Tools required

- Google Sheets connector (`get_spreadsheet`, `get_values`, `copy_sheet_to_another_spreadsheet`, `update_spreadsheet`, `update_values`, `update_formulas`)
- Google Drive connector (`search_files`, `copy_file`, `create_file`)
- Jira connector, read only — for the card title

If a connector is missing or not authenticated, stop and tell the user to run `/mcp` and connect it.

## Column mapping (template ← source)

Default mapping (from the first project that used this workflow). Headers are compared after trimming, collapsing inner spaces and ignoring case. The project guide may override it.

| Template column | Source column | Rule |
|---|---|---|
| Test Case ID | Test Case ID | copy |
| Module / Feature | Services Impacted | copy |
| Test Title | Test Title | copy |
| Test Type | Acceptance Criteria | `AC_…` → `Core` · `EC_…` → `Edge` · anything else → stop and ask |
| Precondition | Precondition | copy |
| Test Data | Test Data | copy |
| Test Steps | Test Steps | copy |
| Expected Result | Expected Result | copy |
| Test Status | Test Status | `NOT STARTED` → `NO RUN` · a value already in the dropdown → copy · anything else → stop and ask |
| Test Result Link | Capture Screen Link | copy; keep the URL if the cell has one (step 4) |
| Linked Bug (if any) | Linked Bug | copy; keep the URL if the cell has one |
| Owner | QA Owner | people tag (step 8) |
| Comments/Notes | Remark | copy |

A template column with a strict dropdown cannot take a value outside its list — map it by a rule or ask.
Source columns not in the table are not copied — list them in the final report.
Keep every template column, even when it has no data.

## Several tabs in one request

The user may send several TC links at once (tabs of one spreadsheet or of different spreadsheets). Every file goes to the **same** release folder unless the user names a release per link.

1. **Read everything first.** Run steps 1–4 for every tab before any write. Collect every open question (missing card, unknown owner e-mail, a value no rule covers, a key that does not match its tab) and ask them **together in one message**. Do not start writing while a question is open.
2. **One release pick** (step 5) for the whole request.
3. **One confirmation** (step 6) as a table, one row per tab: tab · mode (new / update / no change) · file name and where · N · rule counts (e.g. Core/Edge) · owners · for update: cells changed, cases added, cases gone.
4. **One tab at a time.** For each confirmed tab, in order, run steps 7–10 completely (search for an existing file again in the same turn → create or update → fill → tidy → verify) before starting the next. Never run two tabs' writes at once — the counts and temporary tabs must not mix.
5. **A failure stays in its tab.** If a tab fails during steps 7–10, stop work on that tab, leave its file as it is (do not delete it without the user), record what failed, and continue with the next tab.
6. **One report** at the end (step 11) as a table, one row per tab: file link · rows N/N · cells X/Y · tags X/N · borders X/Y · status (created / updated / no change / skipped / failed + reason). Then ask the user to open the files and confirm what can only be seen.

## File already made — update mode

Before step 5, search **every** release folder for a file whose name starts with `<KEY> ` (the card name in Jira may have changed). Use `search_files` per release folder (`parentId = '<release id>' and title contains '<KEY> '`), following `next_page_token`.

- A search that failed, or whose folder you cannot tell → retry it once now; still unknown → mode `?` with the reason, never "not found". Confirm a `?` row as `new unless step 7 finds a file`.
- **Not found** → normal run (new file).
- **More than one found** → list them with their release and ask which one to update.
- **One found** → compare it with the source in a scratch spreadsheet in the user's own My Drive, never inside the release file, before the step 6 confirm. Read [references/sheet-operations.md](references/sheet-operations.md) at step 6 for the compare (renumbered IDs are matched by `Test Title`), the differences table, kept/deleted cases and the rewrite.
## Steps

### 1. Intake

Need, for every tab:
- **TC sheet link** with a tab (`…/spreadsheets/d/<id>/edit?gid=<gid>`)
- **Card** — a Jira link, or the user's go-ahead to read the card whose key equals the tab name

Ask for whichever is missing. If a sheet link has no `gid`, ask for the tab name.
More than one link → follow [Several tabs in one request](#several-tabs-in-one-request) around steps 1–11.

### 2. Resolve the tab

- `get_spreadsheet` with `fields: ["sheets.properties.sheetId","sheets.properties.title"]`.
- Find the sheet whose `sheetId` equals the `gid`. Not found → stop and show the user the tab list.
- The card key must equal the tab title. If they differ, stop and ask.

### 3. Card title → file name

- Read the card (read only) and take `summary` verbatim.
- File name = `<KEY> <summary>` with one space, e.g. `{ISSUE_KEY} [SIT][ABC] Some feature`.

### 4. Read the source tab

- `get_values` on `'<tab>'!A1:ZZ`. Row 1 is the header. Every source column in the mapping must be present; a missing one → note it.
- Data rows = rows below the header with a non-empty `Test Case ID`. Count them (N).
- Check every value that a rule maps; collect anything that needs a question.
- **Right tab for the card?** If no `Test Title` shares a word of 4+ letters (case ignored; for text with no spaces, any run of 4+ characters found in both) with the card summary minus its `[..]` tags, ask whether this is the right tab for this card.
- Every distinct owner name must be in `{TC_OWNER_EMAIL_MAP}`. A missing name → ask the user for that person's e-mail and save it in the map.
- **Links travel with the cell.** For the link columns read `get_spreadsheet` with
  `fields: ["sheets.data.rowData.values.hyperlink","sheets.data.rowData.values.textFormatRuns","sheets.data.rowData.values.chipRuns"]`.
  A URL found → it must arrive in the new file. A label with no URL behind it → copy the text as it is. This read failed → do not guess the links: mark the tab `skipped — links unread`, run no write for it, and continue with the next tab.

### 5. Pick the release folder

- `search_files` with `parentId = '{TC_RELEASE_ROOT_FOLDER}'`; follow `next_page_token` until the response is empty. Keep folders only.
- Ask which release (a choice list when 4 or fewer, otherwise a numbered list).
- If the wanted release is not there, ask for the day and month, build the name with the project pattern
  (default `Release <DD>_<Mon>`, e.g. `Release 18_Nov`), confirm the exact name, and create it in step 7.
- Refuse any folder the project guide marks as frozen or read-only.
- **No folder per ticket** — the file goes directly into the release folder.

### 6. Confirm before writing

Show the user, then wait for an explicit yes:
- Release folder name, and the file name — a file for this card that already exists anywhere goes through [update mode](#file-already-made--update-mode) instead
- N, and the counts per rule value (e.g. Core/Edge, statuses)
- Owners and the e-mail each will be tagged with
- Source columns not copied

### 7–10. Create, fill, tidy, verify

One tab at a time. Read [references/sheet-operations.md](references/sheet-operations.md) at step 7 and run its steps 7–10 in order: search again for `<KEY> ` right before `copy_file` (found → update mode) → copy the template into the release folder → fill by `copyPaste` only → tidy (rows, columns, borders, no wrap, row heights) → verify in a `chk` tab with a negative control.

Report as numbers: `rows N/N`, `cells X/Y`, `tags X/N`, `borders X/Y` — and say what each was measured from.
See also: [qa-evidence-gates.md — Gate function](../../references/qa-evidence-gates.md#gate-function) for the evidence-before-claim rule behind these numbers and the "done" claim.
### 11. Report

- Link to the new file
- The numbers from step 10
- Source columns not copied, and any value that needed a rule

### 12. Record in the tracking sheet (final confirm)

Only when the project config names `{TC_TRACKING_SHEET}`, once for the whole request after step 11. Read [references/tracking-sheet.md](references/tracking-sheet.md) at step 12: results-link gate (every `Test Result Link` row carries a real link, else no row) → tab per card → build every column from the guide's rules → final confirm → append → read back.
## QA closing (mandatory before "done")

- [ ] The user confirmed the release folder, file name, counts and owner e-mails before anything was written.
- [ ] Every release folder was searched for `<KEY> ` in the same turn as `copy_file`; an existing file went through update mode.
- [ ] Update mode: differences were shown and confirmed before writing; nothing was written when nothing differed; no case gone from the source was deleted without a yes.
- [ ] Update mode compared in a scratch spreadsheet in My Drive, never in the release file; the scratch file was trashed (or its link given to the user). A search that could not run showed mode `?`, never "new".
- [ ] No source text was retyped — every copied column came through `copyPaste` `PASTE_VALUES`.
- [ ] `chk` shows every column = N and the negative control = 0; `chk` and copied tabs are deleted.
- [ ] Only header + N rows and the template columns remain; every table cell has four solid borders.
- [ ] Every owner cell is a people chip with the mapped e-mail.
- [ ] The user opened the file and confirmed no line wraps and no missing borders.
- [ ] Tracking sheet: a row was added only for files whose every `Test Result Link` has a real link (missing IDs reported otherwise); every column came from a rule or the user; the user confirmed the exact rows; nothing was added without that confirm; the rows were read back.
- [ ] Several tabs: all questions were asked in one message before any write; tabs were written one at a time; the final table has one row per tab with its own counts and status.
