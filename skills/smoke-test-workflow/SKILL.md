---
name: smoke-test-workflow
description: |-
  Post-deploy smoke test of OLS core features on a named environment: triage failures to a verified root cause, one-page PDF + Playwright report, post to the QA release channel.
  Use when asked to smoke test a build, confirm a deploy is healthy, or decide on promotion.
  Do NOT use for single-ticket tests (testing-ticket-workflow), bug retest (retest-bug-workflow), test data (test-data-prep-workflow), or full regression.
---

# Smoke Test Workflow (OLS)

Confirms that the version currently deployed to an environment still works, and produces the two
artefacts a team acts on: a one-page summary and a clickable per-case report.

**This is a release-gate workflow, not a per-ticket test.** It grades main features. Never expand it
into ticket-by-ticket verification — that is `testing-ticket-workflow`.

Resolve every `<PLACEHOLDER>` from `<SECRETS_DIR>/ols-secrets.md` at runtime; `<SECRETS_DIR>`, `<E2E_REPO>`, `<MONOREPO>` and `<QA_TOOLS_ROOT>` (local clone roots) come from the workspace project guide, else ask once. This repo is
public: never write a resolved host, id, account or channel into any file here.

---

## Contents

- [Contents (1 hop)](#contents-1-hop)
- [Progress checklist](#progress-checklist)
- [Round-time contract](#round-time-contract)
- [Stage 0 — Intake (blocking) \[medium freedom\]](#stage-0--intake-blocking-medium-freedom)
- [Stage 1 — Preflight \[low freedom\]](#stage-1--preflight-low-freedom)
- [Stage 2 — Identify the deployed version \[high freedom\]](#stage-2--identify-the-deployed-version-high-freedom)
- [Stage 2.5 — The one-shot rule (read this before running anything) \[low freedom\]](#stage-25--the-one-shot-rule-read-this-before-running-anything-low-freedom)
- [Stage 3 — Run \[low freedom\]](#stage-3--run-low-freedom)
- [Stage 3.5 — Unreleased-work check (production / training only)](#stage-35--unreleased-work-check-production--training-only)
- [Stage 4 — Triage every non-passing case \[high freedom\]](#stage-4--triage-every-non-passing-case-high-freedom)
- [Stage 5 — Fix what is ours, then re-verify \[medium freedom\]](#stage-5--fix-what-is-ours-then-re-verify-medium-freedom)
- [Result quality gate (mandatory before the summary is built) \[low freedom\]](#result-quality-gate-mandatory-before-the-summary-is-built-low-freedom)
- [Stage 6 — The one-page summary \[medium freedom\]](#stage-6--the-one-page-summary-medium-freedom)
- [Stage 7 — Deliverables \[medium freedom\]](#stage-7--deliverables-medium-freedom)
- [Stage 8 — Notify \[low freedom\]](#stage-8--notify-low-freedom)
- [Stage 7.5 — The numbers gate (the trap that cost a round) \[low freedom\]](#stage-75--the-numbers-gate-the-trap-that-cost-a-round-low-freedom)
- [MUST / NEVER](#must--never)
- [Dependencies](#dependencies)

## Contents (1 hop)

Every must-read file this workflow reaches, linked directly from here.

- [user-communication.md](../../references/user-communication.md) — read before any message to the owner.
- [skill-invocation-discipline.md](../../references/skill-invocation-discipline.md) — read before invoking or switching skills.
- [skill-routing.md](../../references/skill-routing.md) — read when a request might belong to another skill (single ticket, retest, regression).
- [long-workflow-todos.md](../../references/long-workflow-todos.md) — read at Stage 0; keep the progress checklist as a todo list.
- [round-time-contract.md](../../references/round-time-contract.md) — read before logging in or reusing a session for the round.
- [playwright-preflight.md](../../references/playwright-preflight.md) — read at Stage 1, before any Playwright run.
- [resilient-selectors.md](../../references/resilient-selectors.md) — read when writing or fixing a Playwright selector in Stage 5.
- [test-through-real-steps.md](../../references/test-through-real-steps.md) — read before running a case — drive the real screen, never a backend shortcut.
- [figma-design-comparison.md](../../references/figma-design-comparison.md) — read when a smoke case judges a UI screen.
- [root-cause-investigation.md](../../references/root-cause-investigation.md) — read at Stage 4, before calling any case FAILED or BLOCKED.
- [non-pass-challenge-gate.md](../../references/non-pass-challenge-gate.md) — read at Stage 4, before recording any non-PASS.
- [qa-debug-discipline.md](../../references/qa-debug-discipline.md) — read when a result is flaky or conflicts with expectations.
- [bug-priority-matrix.md](../../references/bug-priority-matrix.md) — read before assigning a priority or verdict to a defect.
- [defect-report-completeness.md](../../references/defect-report-completeness.md) — read before writing up a verified defect candidate.
- [customer-escape-prevention.md](../../references/customer-escape-prevention.md) — read before grading a feature PASSED at the result quality gate.
- [qa-evidence-gates.md](../../references/qa-evidence-gates.md) — read before any completion claim or evidence verdict.
- [agent-rationalizations.md](../../references/agent-rationalizations.md) — read when tempted to skip a step; each excuse has its correct action.
- [verify-closing-checklist.md](../../references/verify-closing-checklist.md) — read before reporting the round done.
- [proactive-qa-triggers.md](../../references/proactive-qa-triggers.md) — read at the end, when a QA follow-up could be suggested.
- [session-closing.md](../../references/session-closing.md) — read at session end.

## Progress checklist

Copy this block into your response when the run starts and tick each line as it completes. A
failed gate sends you back to the step its **Go back:** line names — untick from there.

```text
Smoke test progress:
- [ ] Stage 0 — Intake (blocking)
- [ ] Stage 1 — Preflight
- [ ] Stage 2 — Identify the deployed version
- [ ] Stage 2.5 — The one-shot rule (read this before running anything)
- [ ] Stage 3 — Run
- [ ] Stage 3.5 — Unreleased-work check (production / training only)
- [ ] Stage 4 — Triage every non-passing case
- [ ] Stage 5 — Fix what is ours, then re-verify
- [ ] Result quality gate (mandatory before the summary is built)
- [ ] Stage 6 — The one-page summary
- [ ] Stage 7 — Deliverables
- [ ] Stage 7.5 — The numbers gate (the trap that cost a round)
- [ ] Stage 8 — Notify
```

## Round-time contract

This workflow follows the Helix round-time contract (Helix `references/round-time-contract.md`). The cap is **15 minutes of AGENT + EXEC time** per round. Human wait is not counted, and is reported on its own line.

- **Soft cap:** at about 12 minutes, print `Round time: ~12 min of 15 used — finishing.`, then finish the round. Never drop cases to stay under the cap.
- **The chat report ends with:** `Round time: AGENT+EXEC {n} min · human wait {h} min · overrun {max(0, n-15)} min`. Measure it from the session's timestamps.
- **No mid-run waits.** Ask only at intake (Stage 0) and at the end-of-round bundle (Stage 8).

## Stage 0 — Intake (blocking) [medium freedom]


1. **Confirm the environment with the owner and wait.** Never default, never pick the one that is
   easier to reach. If the owner already named it this session, state what you will use and carry
   on — do not ask twice.
2. **Read `docs/post-mortem/PENDING.md`.** An `OPEN` row blocks every commit later in this
   workflow; know that before you start, not at the end.
3. `git pull origin main` in `ols-qa`, and check `<E2E_REPO>` is on a clean tree.

## Stage 1 — Preflight [low freedom]

| Check | How | Refuse if |
|---|---|---|
| VPN | `scutil --nc list` — the tunnel for dev/pre-prod must read `Connected` | not connected |
| Host reachable | `command curl -s -o /dev/null -w '%{http_code}' --cacert <SECRETS_DIR>/ca-bundle-with-bitdefender.pem https://<ENV_HOST>/` | not `200` |
| Secrets store | `<SECRETS_DIR>/ols-secrets.md` present | missing |

`global-setup` re-checks all three and fails loudly. A preflight failure is a **harness** failure —
never report it as a product verdict.

**Go back:** If any preflight check fails, fix the harness (VPN, host, secrets store) and return to the top of Stage 1. Stage 3 does not start, and the failure is never a product verdict.

## Stage 2 — Identify the deployed version [high freedom]

The app exposes **no version endpoint**. Pin it by evidence, not by assumption:

1. Fetch the environment's home page and keep the `_next/static/**` asset list as a build
   fingerprint (`shasum -a 256`).
2. Find a **UI marker unique to one release** — a label a known commit introduced. Read the live DOM
   or a Playwright failure snapshot for it.
3. `cd <MONOREPO> && git fetch -q origin && git tag --contains <commit> --sort=-creatordate`
   — the earliest tag containing that commit is the deployed release, and the previous tag must
   **not** contain it. State both facts in the report.

If no marker separates two candidate tags, say the version is a range. Do not name one.

## Stage 2.5 — The one-shot rule (read this before running anything) [low freedom]

**A round must finish in ONE run invocation.** On 2026-09-09 it took eleven, and every extra one was
avoidable. What makes it one:

**Start from the exclusion registry, not from the full set.**
`<QA_TOOLS_ROOT>/smoke/excluded-cases.json` holds the cases that cannot produce a clean pass on
this environment, grouped by *why* — external identity, live broadcast, irreversible fixture, fixture
not yet built, awaiting design, spec gap, unstable. Build `--grep-invert` from it:

```bash
EXCL=$(python3 -c "import json;d=json.load(open('<QA_TOOLS_ROOT>/smoke/excluded-cases.json'));print('|'.join(sorted(c for g in d['groups'].values() for c in g['cases'])))")
```

Verified 2026-09-09 on dev: excluding those 22 leaves **111 cases that pass clean, exit 0, zero flaky,
zero skipped, in 4.9 minutes.** Re-derive the list when the environment changes; do not treat it as
permanent, and never let it grow just to make a run look green.

**Decide the pass-only policy with the owner BEFORE the first run**, not after seeing the numbers.
Ask once: *report every case and its verdict, or only the cases that pass clean?* Save the answer
to the workspace guide straight away, without a second "save this?" question. Later rounds read it
from the guide and do not ask again. Chasing a green
report by excluding whatever went yellow this round does not converge — measured four rounds in a
row, a different one or two cases went flaky or skipped each time, never the same ones. Excluding
them one round at a time only shrinks the suite.

**Watch the VPN for the whole run, not just at the start.** It dropped twice on 2026-09-09; the second
drop was not noticed for 40 minutes and produced 41 failures that were all the tunnel, not the
product. Every case waits out its own timeout, so a dropped tunnel costs ~20s × the remaining cases.

```bash
( while :; do sleep 60
    scutil --nc list | grep -q '(Connected)' || { echo "VPN DROPPED $(date +%H:%M:%S)"; pkill -f 'playwright test'; break; }
  done ) &
```

**A run whose failures are the tunnel is not a result.** Throw the whole round away and re-run —
never report it, never triage it, never let it reach a deliverable.

## Stage 3 — Run [low freedom]

```bash
cd <E2E_REPO>
E2E_JSON_OUT=<WORKDIR>/run.json TARGET_ENV=<env> rtk proxy npx playwright test \
  --grep @safe \
  --project=guest --project=learner --project=creator --project=admin-content --project=admin-user \
  --output=<WORKDIR>/artifacts \
  tests/e2e/specs/navigation.spec.ts tests/e2e/specs/authentication.spec.ts \
  tests/e2e/specs/media-list-view.spec.ts tests/e2e/specs/course-management.spec.ts \
  tests/e2e/specs/learning-path-management.spec.ts tests/e2e/specs/profile-page.spec.ts \
  tests/e2e/specs/trending-feed.spec.ts
```

- **`rtk proxy` is mandatory.** Without it the rtk hook rewrites the command and collapses Playwright's
  output to `PASS (0) FAIL (0)` — a run that looks empty rather than one that ran.
- **Do not pass `--reporter=` on the full run.** The config's own reporter list includes the HTML
  reporter, and that report is a deliverable. Overriding it silently loses the artefact. (Partial runs
  are the opposite — see below.)
- `@safe` is read-only. Anything that writes is out of scope for this workflow.
- `<WORKDIR>` is a **permanent** folder — `<QA_TOOLS_ROOT>/out/<env>-smoke-<YYYY-MM-DD>/`.
  Never `/tmp`: it is wiped and takes the round's evidence with it.
- **Copy the HTML report into `<WORKDIR>` the moment the full run ends**
  (`cp playwright-report/index.html <WORKDIR>/playwright-report-full.html`). The config pins the HTML
  reporter to `playwright-report/`, so the next run of any size overwrites it.

**Then rerun every flagged case alone**, `--workers=1 --retries=0 --reporter=list`, into a separate
`--output` dir so the first run's artefacts survive. `--reporter=list` is mandatory on every partial
run (reruns, targeted checks, triage): without it the partial run rewrites `playwright-report/` and
the full round's report — a deliverable — is gone (2026-10-08: a 15-case rerun overwrote the full
round's report and forced a whole new run before the notify). A case that passes on the rerun is
unstable, not a defect.

## Stage 3.5 — Unreleased-work check (production / training only)

Runs when the round's environment is production or a training environment the owner named for this
round. On dev and pre-prod this stage is skipped — write `Stage 3.5: n/a (<env>)` and move on.

Work that has not been released as of the test day must be switched off by its flag and must not show
on the web. The fix version on the Jira ticket says when work releases.

1. **Measure the test date** with `date` (Asia/Bangkok) at the start of this stage. Never assume it.
2. **List the future releases.** Read the project's versions read-only:
   `GET https://<JIRA_DOMAIN>/rest/api/2/project/<PROJECT>/versions` (same token and CA as Stage 4).
   A version is a future release only when its `releaseDate` is after the test date. A version
   releasing on the test day counts as released. A version with no `releaseDate` is not counted —
   name it once in the round record as `no release date — not checked`.
3. **List every ticket in those versions** —
   `GET /rest/api/3/search/jql?jql=project=<PROJECT> AND fixVersion in ("<v1>","<v2>")&fields=summary,status,issuetype,fixVersions&maxResults=100`,
   all statuses and issue types. Page by passing the response's `nextPageToken` back until `isLast`
   is true — that is the complete list. Then `POST /rest/api/3/search/approximate-count` with
   `{"jql": "<same JQL>"}` as a cross-check (the endpoint is named approximate). Record both numbers;
   if they differ, page the search once more and report both counts rather than pick one. Never use `/rest/api/2/search`: Jira returns
   HTTP 410 (removed).
4. **Pin what each ticket would put on screen** — the route, label, button or section. Read the
   ticket's description and AC fields (OLS bugs often leave `description` empty and keep content in custom fields), then
   `git log --all --grep=<KEY>` in `<MONOREPO>` (add `-i`: commit messages may write the key in lower case)
   for the strings and routes the commits added, and the
   flag that guards them when the code has one. A ticket that changes no screen is `no UI surface`
   (cite the commit or field that shows it). A ticket whose surface cannot be pinned is `unverifiable`
   with the reason. Both are never counted as `hidden`.
   **Read the environment's live flags** before step 5 (read-only, the endpoint is in the workspace
   guide). A surface whose guarding flag reads off is expected hidden; step 5 still confirms it on
   screen. Flags the workspace
   guide lists as expected-off for this environment (for example, integrations the environment does
   not have) are correct when off: never report them as a finding.
5. **Look through the real UI** of the environment, read-only, as every role that could reach the
   surface (guest, learner, creator, admin). Evidence is a front-end screenshot in `<WORKDIR>`.
   Write nothing to the environment and nothing to Jira.
6. **One outcome per ticket:** `hidden` · `visible` · `no UI surface` · `unverifiable`. Write one line
   per ticket to `<WORKDIR>/unreleased-check.md` with the outcome, the evidence path and the role.
7. **Report every `visible` ticket as one bullet**, in the chat report and the round record:

   ```text
   - พบงานของ ticket <KEY> (<summary>) · fix version <version> · แสดงบน <env> (<role>, <page>)
   ```

   List the `unverifiable` tickets in their own bullets with the reason.

A `visible` ticket is a release-gate finding, not a filed bug: never open a ticket or issue for it
without the owner's live order (CLAUDE.md §7). While any `visible` finding is open the round is
not reported clean, and the findings go to the end-of-round decisions popup.

**Go back:** If the count read in step 3 is below the reported total, page again before step 4. If
the session for a role is gone, renew it per [session-renewal-resilience.md](../../references/session-renewal-resilience.md) and repeat step 5 for that role.

## Stage 4 — Triage every non-passing case [high freedom]

**Fan out at 2 or more flagged cases.** Each subagent owns one case end to end: the rerun, the error
context, the spec lookup, and the verdict with its evidence. The main thread only merges the verdicts.
A question about any verdict (for example, a spec that needs the PO) goes into the end-of-round
decisions popup, and the case stays BLOCKED until then. Never wait mid-run.

No case may be left as "a limitation". Each one ends in exactly one of these, with evidence:

| Verdict | What proves it |
|---|---|
| **App defect** | the app contradicts a spec you opened this round (Jira description / AC field / Figma), quoted char-exact |
| **Stale test** | a Done ticket changed the product deliberately and the suite still asserts the old behaviour — cite ticket + the commit + the source line |
| **Test-code defect** | the suite mis-reads a correct app — cite the line and what it should read instead |
| **Missing fixture** | the environment lacks the state; say what state, and whether creating it is reversible |
| **Unstable** | passed on the single-worker rerun |

**Never open a bug from an assumed spec** (PM-006). "The app differs from what I think the spec
says" is a question, not a defect.

Useful moves, all cheap:
- `git log -S "<the exact string the test expects>"` in `ols-monorepo` — finds the commit that
  removed a label and names the ticket that ordered it.
- Read the Jira description via REST (read-only is fine):
  `command curl -s --cacert <CA> -u "$(head -1 <QA_TOOLS_ROOT>/.jira_token)" "https://<JIRA_DOMAIN>/rest/api/2/issue/<KEY>?fields=summary,status,description"`
  OLS bugs keep their content in **custom fields**, not `description`.
- Open the failure's `error-context.md` — it holds the full accessibility snapshot at the moment of
  failure, which usually answers the question without re-running anything.

## Stage 5 — Fix what is ours, then re-verify [medium freedom]

Fix stale expectations and test-code defects in `ols-qa-e2e` on a branch. Then:

1. `npx tsc --noEmit` and `npx eslint <changed files>` — both clean.
2. **Close the class, not the instance.** If one reader paged only the first page, grep every sibling
   reader and fix them all; report the count you scanned and the count you changed.
3. Re-run the **whole** suite, not just the cases you touched. A fix that repairs 11 cases and breaks
   8 others is a net loss, and only a full run shows it.
4. Commit with a message that names the ticket and the source line behind each change.

**Go back:** If `tsc` or `eslint` is not clean, fix and return to item 1. If the full re-run shows any new failure, return to Stage 4 — Triage every non-passing case for it.

**Known trap:** when adding paging to a list reader, honour a `page=` the caller already pinned.
Appending a second one yields `page=1&page=1`, which the API parses as `NaN` and rejects with 400.

## Result quality gate (mandatory before the summary is built) [low freedom]

Run [result-quality-gate.md](../../references/result-quality-gate.md) — all 20 layers, every case, PASSED
ones included — **before the Stage 6 summary, Stage 7 deliverables, or Stage 8 notify**. Write one final result line per case (older lines marked
`superseded`), run the mechanical layers with the workspace's checker when it has one, walk the
judgement layers, and paste the checker's last output line (or the counted hand check) into the
round's record. A red layer blocks that case's verdict: report the case as what it really is
(usually BLOCKED with the reason), never drop it and never soften the layer. A lane's "gate green"
is a claim — the main thread re-runs the gate itself (layer 20).

**Go back:** A red layer returns that case to Stage 4 — Triage every non-passing case for a verdict with evidence; if it cannot be fixed, report the case as BLOCKED with the reason.

## Stage 6 — The one-page summary [medium freedom]

Template and renderer live off-repo at `<QA_TOOLS_ROOT>/smoke/`
(`report-template.html`, `render-landscape.js`, `measure.js`).

Fixed design decisions — do not redesign them each round:

- **A4 landscape, exactly one page.** Verify with `pypdf`, never by eye.
- Apple-style clean: `-apple-system`, `"SF Pro Display"`, **`"Sukhumvit Set"`** for Thai, near-black
  `#1d1d1f` on white, `#f5f5f7` cards, 4mm radius, one green `#1d8a3f`.
- Header carries **environment · version · completion time**. Every round.
- Left card: totals and the split by user role. Middle card: one bar per feature module with
  **bullets underneath naming what that module's cases cover**. Bottom strip: equal columns, bullets
  only, no prose paragraphs.
- Thai body copy, non-technical. No file names, no case ids, no error codes on the page.

**Fitting to one page — measure, do not guess.** `measure.js` reports `avail` vs `body` and each
block's height. If it overflows, cut content or spacing and re-measure. Two traps seen for real:
a missing `</div>` turns the bottom strip into a grid item and wrecks the layout, and content that
measures *exactly* `avail` still spills — leave a few px of slack.

**Always rasterise the finished PDF and look at it** before sending. A page-count check does not
catch a broken layout.

**Go back:** If `measure.js` reports an overflow or the rasterised page shows a broken layout, fix it and measure again within this stage. Stage 7 waits for one clean page.

## Stage 7 — Deliverables [medium freedom]

| File | What |
|---|---|
| `YYYYMMDD-Smoke-Test-Summary.pdf` | the one-page summary |
| `YYYYMMDD-Playwright-Test-Report.html` | `playwright-report/index.html` from the run |

The Playwright report is a **folder** (`index.html` plus `data/` holding the screenshots). The single
`index.html` opens standalone and shows every case, its steps and its timing; only the attached
screenshots break. Say so plainly rather than implying the file is complete.

**A no-login public link is a security decision, not a technical one** — the report carries internal
hostnames, test-account names and screenshots. Never publish it publicly on your own initiative.

### Scoping the report to passing cases

If the owner asks for a pass-only report, produce it by **re-running with the non-passing cases
excluded** (`--grep-invert`), never by editing report data. Two things to know before promising it:

- Skips are data-dependent, so each run can skip a different case. Excluding them one round at a time
  does not converge — the case set just shrinks.
- One or two cases usually pass only on the second attempt and are badged **flaky**, and it is rarely
  the same ones. **Say this out loud instead of re-running until it looks clean.**

## Stage 8 — Notify [low freedom]

Post to the QA release channel `<QA_RELEASE_CHANNEL_ID>` as bot `<QA_BOT_ID>` (token at
`<QA_TOOLS_ROOT>/.discord_bot_token`).

1. **Verify the bot first** — `GET /users/@me` must return the expected id. Never send as a different
   bot because the expected one did not resolve.
2. **Send without asking for approval** (owner order, 24 Dec 2026: dev, training and production post by themselves).
   Send only through the bot's own command, never by a direct Discord call:

   ```bash
   # one round (dev, training or prod)
   python3 <QA_TOOLS_ROOT>/smoke/passed_report.py <round dir> --version <tag> --env <env> --auto
   # a training round and a production round in one post
   python3 <QA_TOOLS_ROOT>/smoke/passed_report.py --combined <training round> <prod round> --version <tag> --auto
   ```

   1. **Before it.** Keep the results with the cases that did not pass as `run.full.json` in each round folder. The
      command refuses a training or production round without it.
   2. **What it does.** It checks the text, files and numbers, posts, reads the post back, and tells the owner by DM
      which cases did not pass. The channel shows only what passed. When a case did not pass, the text has no "All".
   3. **When it refuses.** Fix the cause it names, then run it again. Never post around it.
   4. **Questions for the owner**, such as a BLOCKED verdict, still go to one decisions popup. The post does not wait.
3. English, concise. One fact per line. Times as `9 Sep 2026, 3:14 PM`.
4. To make a mention ping, use `<@id>` **and** `allowed_mentions.users`. Look an id up with
   `GET /guilds/<GUILD_ID>/members/search?query=<name>`.
5. Attach both files in the same request (`files[0]`, `files[1]` + `payload_json`).
6. **A correction is a `PATCH` to the same message id.** Never delete and repost. To swap the files
   in place, PATCH as multipart with the new `files[0]`/`files[1]` **and** an `attachments` array in
   `payload_json` listing only the new ids — anything left out of that array is dropped:

   ```json
   "attachments": [{"id":0,"filename":"YYYYMMDD-Smoke-Test-Summary.pdf"},
                   {"id":1,"filename":"YYYYMMDD-Playwright-Test-Report.html"}]
   ```

   Re-send `allowed_mentions` on every PATCH or the ping is lost. Read the response back and confirm
   `edited_timestamp`, the attachment list and the mention list before saying it is done.
7. Times in the notify are `9 Sep 2026, 4:55 PM`. The Thai PDF keeps `16.55 น.` — two audiences, two
   conventions, both correct.

**Go back:** If `GET /users/@me` returns a different id or a step-2 pre-check fails, stop the send, fix it, and return to step 2.1 — Pre-checks. If the counts disagree, return to Stage 7.5 — The numbers gate.

Message shape:

```
**OLS Smoke Test — <env> · `<version>`**

Smoke test of the OLS core features on **<env>** is complete. **All N cases passed** — no product defects found.

• **Environment:** <env>
• **Version:** `<tag>` (`<short sha>`)
• **Completed:** 9 Sep 2026, 3:14 PM

See the attached files for details:
• **YYYYMMDD-Smoke-Test-Summary.pdf** — one-page overview of the result and feature coverage
• **YYYYMMDD-Playwright-Test-Report.html** — per-case results, opens in any browser

**This build is cleared to deploy to pre-production.** <@id>
```

On production or training with any Stage 3.5 `visible` finding, replace the "cleared" line with an
**Unreleased work visible:** block — the Stage 3.5 bullets, one per ticket — and never claim the
build is clear.

## Stage 7.5 — The numbers gate (the trap that cost a round) [low freedom]

The PDF, the Discord text and the Playwright report are three surfaces showing the same run. **They
must agree, and the report is the one nobody can edit.** On 2026-09-09 the text said "All 115 cases
passed" while the attached report showed `113 passed · 2 flaky` — anyone opening the file saw the
mismatch.

Before sending, read all three and check the same number appears in each:

```bash
grep -E '^\s+[0-9]+ (passed|failed|flaky|skipped)' <WORKDIR>/run.log   # what the report will show
```

- Playwright counts a **flaky** case as passed and exits 0. "All N passed" is only safe when the log
  shows a bare `N passed` line and no `flaky` or `skipped` line at all.
- If the log has a flaky or skipped line, either re-run from the exclusion registry so it does not,
  or word it as `N cases · 0 failed`. Never let the wording outrun the file.
- Confirm the report you are attaching came from the run you are quoting: `playwright-report/index.html`
  is overwritten by every run, so compare its mtime against the run's own log.

**Go back:** If the three surfaces disagree, re-run from the exclusion registry (Stage 2.5) or reword as the second bullet says. If the report's mtime does not match the run log, return to Stage 7 — Deliverables and attach the report from the quoted run.

## MUST / NEVER

- **MUST** confirm the environment with the owner before touching anything.
- **MUST** end every non-passing case at a verified root cause. "Test-suite limitation" written into
  a deliverable without a `path:line` behind it is unfinished work, not a finding.
- **MUST** re-run the whole suite after any fix.
- **MUST** run Stage 3.5 on production and training, and list every unreleased ticket that shows
  on the web as `ticket · fix version · env`.
- **MUST** look at the rendered PDF before sending it.
- **NEVER** report a harness or VPN failure as a product verdict.
- **MUST** end the chat report with the measured `Round time:` line.
- **NEVER** wait for the owner mid-run. Queue the question for the end decisions popup; the post does not wait for it.
- **NEVER** run this against training unless the owner named it for this round — real people work there.
- **NEVER** touch anything whose title or description contains `RGS`; that is the customer's data.
- **NEVER** publish the Playwright report publicly without the owner's explicit decision.
- **NEVER** claim a version without the tag evidence from Stage 2.

## Dependencies

Run the check for each of these before Stage 1 — check commands and install hints are in [dependencies.md](../../references/dependencies.md):

- Node.js and Playwright (in the e2e repo `<E2E_REPO>`)
- Python 3 + `pypdf` (PDF summary check)
- git and GitHub CLI `gh` (deployed-version tag evidence)
- curl
- Clones of the product repo and the e2e repo (`<MONOREPO>`, `<E2E_REPO>`)
- QA capture and verify tools and the smoke templates (`<QA_TOOLS_ROOT>`)
- Secrets folder and token files (`<SECRETS_DIR>`)
- `superpowers:systematic-debugging` (Stage 4 triage)
- Notify channel webhook / bot (Stage 8)
