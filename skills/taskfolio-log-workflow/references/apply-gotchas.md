# Taskfolio log — apply gotchas and failures (step 5)

Read from [SKILL.md](../SKILL.md) at step 5, before the first save.

Gotchas:
- Subcategory values: Testing → `test-design`, `test-exec`, `regression`, plus generated ids for Smoke testing, Review test case, Prepare test data, Review test result — pick by option text. Meeting → `sprint-ceremony`, Internal, External. Support → `prod-support`, `release-deploy`, `it-support`.
- Start and end are required — without them **Add entry** silently keeps the dialog open.
- `+ Add` for a Jira card: type the key into `#j` (no suggestion list), then set Project yourself — it does not fill from the key.
- The list does **not** refresh after a `+ Add` save — reload before checking, and never re-submit because it "looks missing" (that creates duplicates).
- Logged-time `+`/`−`: one click per `execute` call. Preset buttons (`15m 30m 1h …`) **set** the value, they do not add.
- A reload drops injected helpers — re-inject after every reload. A reload may pull new Jira drafts; include them in the next validation.
- Find a draft by the exact first line of its text: `includes` on `PROJ-10` also matches `PROJ-1049`.
- Check that a value exists in the select's options before setting it.

| Failure | Do |
|---|---|
| Dialog stays open after Add entry | Start/End missing — set them; never click twice blindly |
| Option value not in the select | Stop that entry, report it, continue with the next |
| Draft to Edit/Delete not found by exact first line | Reload once; still missing → report it, continue with the next |
| `tf.sh` prints `NO TASKFOLIO TAB` or an error mid-run | Stop, fix the tab as in Refusal-first, resume from the first unsaved entry |
