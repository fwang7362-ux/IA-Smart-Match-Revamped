# SmartMatch Oct 2 stakeholder review — audit, board plan, and Opus prompt

**Prepared:** 2026-10-04  
**Repository:** [IA-Smart-Match/IA-Smart-Match-Revamped](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped)  
**Audited ref:** `main` at `ec471ba222bbad91c16b6875e41d250592041e37` (merged 2026-10-01)  
**Stakeholder sources:** *SmartMatch_Progress_and_Revisions_10022026.docx* and *SmartMatch_User_Test_Checklist_10022026.docx*, prepared by Ann Wang on 2026-10-02; supporting workbook *SmartMatch_Student_Body_300_10022026.xlsx*.

## Executive summary

The Oct 2 review is newer than the code snapshot and the Sept 25 exercise decision record. On the audited `main`, the major unresolved product changes are: carry `Events.event_description` through the workbook ingest/storage/API/UI path; align the ranking factor semantics with the already-open OQ-CE-17 plan; resolve the new Northline “Undecided” direction against the older D2 ruling; remove the second “what counted” reason line; and expose invited names in the instructor's per-team detail. Existing tickets already cover the tab title, team identity, the OQ-CE-17 implementation, the email-everyone baseline decision, and Justin's test write-up. Do not duplicate them.

Several gaps reported from the live site have relevant support in current `main`: server-side one-run-per-team-per-event refusal, stored asking/refresh state and refresh counts, an `email_everyone` results payload, instructor summaries of settings/results/asking/refresh state, and protections that keep hidden profile fields out of matching and public response models. This is a **source audit of `main`**, not proof that the live GCP deployment runs that commit. Resolve deployment-versus-source differences by recording the deployed SHA and testing that exact build.

The repo already has milestone **#1, “Oct-14 stakeholder board,” due 2026-10-14**. Ann's run-through is 2026-10-16; the source documents also name a 2026-10-30 fix-up date. Treat Oct 14 as the sprint/board deadline, Oct 16 as acceptance run-through, and Oct 30 as the stakeholder's later remediation date unless Ann changes them.

## Evidence and disposition

| Stakeholder request | Current `main` evidence | Finding / action |
|---|---|---|
| Stated interests and past-event credit | `python/smartmatch_domain/smartmatch_domain/student_factors/factors.py` uses Jaccard for stated-interest overlap and past-event-topic overlap. Existing plan PR #257 and issue #289 propose any-match interest plus a related-event count; #289 is already on milestone #1. The stakeholder checklist says Chau must confirm the apparent partial-credit behavior. | **Existing planned change, not implemented.** Reconcile with #289 and its open owner questions; do not open a duplicate. Preserve the explicit one-third example as a test case. |
| “Undecided” goal on Northline | Current `factors.py` awards `0.5` on exploratory events. `smartmatch_domain.exercise.vocabulary` maps event type to exploratory status; current `simulation.py` says Northline and Harbor are both exploratory. Sept 25 decision D2 says half credit applies to broad events and explicitly includes Northline and Harbor. | **Direct policy conflict.** Oct 2 says remove Northline credit. Record whether the latest direction supersedes D2 for Northline only or for both exercise events, then update matching and results together. Current code follows the older decision. Existing #293 is about P004's interest-off result, not this policy question. |
| One reason line per profile; major-only/tie wording | `RankedList.tsx` renders `entry.reason` and then `FactorNames`, which adds a second explanatory line. | **UI contract conflict.** Change the response/projection and renderer as needed so exactly one short reason appears. Use the Oct 2 copy for major-only and ties. Check older OQ-CE-12 wording before changing the owner record. |
| Event descriptions from the new workbook column | The workbook's Events sheet has `event_description` for E11/Northline and E12/Harbor. Current ingest parses event type but not descriptions; current exercise event persistence and public/instructor event views do not carry this column. | **Not implemented.** Plan an end-to-end field addition: workbook validation → domain value → persistence/migration → API response → team and instructor display. Do not hard-code the descriptions in the client. Keep “why someone would come” instructor/team context out of participant-visible copy. |
| Instructor's full-class view | Current `InstructorTeams.tsx` displays each team's saved-setting count, result-run count, asking choice, and refreshed/not-refreshed state. Detail lists saved settings and result runs/counts, but not the names on each invited list. | **Partial; missing invited names.** Extend the scoped detail read path with each event/round's invited names and identify the setting used. Continue the existing withheld-field and no-score response contract. #271 separately tracks names lost after deleting a saved setting. |
| Every press responds; always-visible team status; confirmations | `ExerciseResults.tsx`, `ExerciseInstructor.tsx`, and `InstructorUnlock.tsx` contain action notices/refusal states and confirmation patterns. Issue #268 tracks the missing team number. The full checklist asks for an always-visible multi-field status (team, round/event, results, asking choice, refresh) and clear feedback beside every button that remains until the next action. | **Partially implemented; audit by action/screen.** Keep #268 for the team-number subtask. Plan a separate pass for full persistent status, per-action feedback, error/no-op copy, accessibility, and destructive scope confirmation. Verify server state survives reload and another tab. |
| Results locked and one run per team/event | `ExerciseResults.tsx` renders the server refusal for `exercise_results_locked` and `exercise_results_already_run`; the server route is authoritative. | **Implemented in source; deployment must be verified.** Retain an acceptance test for a second POST after reload and from a second tab. |
| “Email everyone” baseline beside the team's result | `exercise_results_models.py` includes `email_everyone`; `ExerciseResults.tsx` describes the comparison and the response model carries both panels. Existing #295 asks whether the baseline should use a per-team or class-wide seed. | **Contract and screen copy are present; verify rendered panel and resolve existing seed decision.** Do not duplicate #295. |
| Refresh status/summary and refresh-all | Results response models carry refresh counts; the team screen retains server-confirmed refresh state; instructor workspace summaries expose asking choice and refresh time/state. Refresh-all has a shared server policy and reports refreshed/skipped teams. | **Mostly present in source; verify exact checklist copy and live build.** Test second refresh, count-before/after, cross-team isolation, and refresh-all skipped reasons. |
| Class-year table order | `EXERCISE_CLASS_YEARS` is youngest-first: Freshman, Sophomore, Junior, Senior. The tie-break is separately seniors-first. | **Likely aligned in source; verify response map and rendered table.** Keep display order separate from ranking tie-break order. |
| Hidden pink columns and download | `student_factors` prohibits hidden fields; result-only code reads hidden values; instructor/results response models are field-by-field and exclude them. The stakeholder explicitly requires the participant download to exclude both hidden columns. | **Strong server-side separation exists; verify the download allowlist with a negative test.** Keep both hidden values out of ranking, participant API responses, logs, instructor views, and downloads. |
| Browser tab name | `apps/web/legacy-frontend/index.html` still has `<title>IA West SmartMatch CRM</title>`. | **Known gap:** existing issue #267. No duplicate. |
| License line | Current opening screen uses a fixed exercise license constant; prior decision D13 records Ann's wording. Existing #273 asks whether to retire nullable `license_line` or use a per-file addendum. | **Implementation/decision mismatch to reconcile.** Do not replace the current line or reopen D13 silently; use #273. Checklist “once Ann provides it” may be stale relative to D13. |
| Clean test state, e2e run, projector/performance | The checklist requires clearing Teams 1–4, closing both events, two simultaneous teams, reload/re-entry, projector readability, and <5s page load. Existing #299 tracks Justin's row-by-row test list and says there is no e2e harness. | **Operational and verification work remains.** Add an environment-verified reset task; do not clear any live workspace until the exact deployment and fictional dataset are confirmed. Keep tests attached to #299 instead of duplicating the whole test-list task. |

### Technical impact / blast radius

- **Event description:** domain ingest, stored event rows, migration/schema mirror, dataset upload compatibility, API contracts, instructor and team screens, fixture builders, and upload/API/UI tests. If descriptions remain file-owned as requested, a new upload must update what pages render; the application must not ship static duplicates.
- **Matching factors:** shared `student_factors` are referenced by both class-exercise matching and the planned student recommender boundary (ADR-0025). Changing shared function semantics can affect more than this screen. `simulation.py` currently has independent hidden-truth logic, so any ranking-policy change that is meant to alter the lesson must be assessed separately against the results model. Re-pin golden rankings only after documenting the approved formulas.
- **Undecided rule:** changing only the display would be wrong. Matching factor, reason text, and simulation “true career goal” treatment need one recorded rule. Current D2 is explicit; record supersession or scope exception first.
- **Reason rendering:** API/domain reason composition and the frontend's additional factor-label line both affect what students see. Preserve deterministic tie handling and avoid introducing hidden scores or confidence values.
- **Instructor invite names:** expands a passcode-protected instructor response. Scope reads by workspace and dataset; expose only profile number/name/major/year/marker/reason fields that are already safe for the exercise. Do not include pink columns, score, probability, seed, workspace token, or internal IDs.
- **UI status/feedback:** cross-cutting frontend work with server-state freshness, race conditions, reloads, and multiple tabs. Keep server refusals authoritative; disabled UI alone is not enforcement.
- **Deployment discrepancy:** repository instructions currently describe deployment as absent, while Ann says she tested a live GCP site. This is evidence that docs or branches/deployment may be stale. Record the deployed SHA before judging whether a reported behavior is actually absent from the latest code.

## Existing issue and milestone crosswalk

| Existing issue | Relevance | Treatment |
|---|---|---|
| [#1 Oct-14 stakeholder board](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/milestone/1) | Existing milestone due Oct 14; 60 open issues were assigned at audit time. | Use for newly filed action items; distinguish Oct 14 sprint close from Oct 16 run-through. |
| [#267 per-screen tab titles](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/issues/267) | Browser title still says IA West SmartMatch CRM. | Keep existing issue. |
| [#268 show working team](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/issues/268) | Team number is not consistently visible. | Keep as a subtask of the broader status-line work. |
| [#269 invited names in rank order](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/issues/269) | Names/order in invited list. | Keep; distinct from class-year count-table ordering. |
| [#271 preserve result names when setting deleted](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/issues/271) | Instructor/results joins can lose names after a saved setting is deleted. | Keep; coordinate with instructor invited-name detail. |
| [#273 license_line decision](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/issues/273) | Nullable column is unused; current opening screen uses a constant and D13 records wording. | Reconcile existing decision; no duplicate. |
| [#289 OQ-CE-17 any-match and related-event count](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/issues/289) | Matches the apparent partial-credit report; Jaccard remains in code. | Keep; reconcile Ann/Chau confirmations and plan. |
| [#293 P004 interest-off follow-up](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/issues/293) | P004's behavior under existing weights/tie-break. | Keep; do not confuse with the separate Undecided policy conflict. |
| [#295 email-everyone baseline seed decision](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/issues/295) | Per-team versus class-wide baseline draw. | Keep; results response already carries an email-everyone panel. |
| [#299 test write-ups / row-by-row test list](https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped/issues/299) | Includes Oct 16 test list; e2e harness noted absent. | Keep as test-plan home; add acceptance evidence there. |

### New issue drafts for the existing Oct-14 milestone

GitHub mutations were attempted but denied by the linked integration (HTTP 403, “Resource not accessible by integration”) for issue creation and branch creation. These are **ready-to-file drafts**, not created issues. Suggested labels reuse the repo's current taxonomy.

1. **`exercise: ingest and display event descriptions from the Oct 2 workbook`** — `tier-5-ready`, milestone #1. Carry `Events.event_description` from workbook through domain/persistence/API to the team event screen and instructor event view. Treat blanks on past events deliberately; test missing-column rollback, file replacement, and that instructor-only notes and both hidden profile fields never leak.
2. **`exercise: include invited names in the instructor's per-team detail`** — `tier-5-ready`, milestone #1. Show each event/round's invited names alongside its setting, result, asking choice, and refresh state. Reuse scoped workspace reads; preserve #271 behavior and hidden-field protections.
3. **`exercise: show one concise reason line per ranked profile`** — `tier-2-exercise-ux`, milestone #1. Remove the additional `FactorNames` line; apply exact major-only/tie wording; test desktop/mobile and tie precedence.
4. **`exercise: show persistent team/round status and clear action feedback`** — `tier-5-ready`, milestone #1. Add status for team/event/round/results/asking/refresh; verify per-action success/refusal messages, reload and second-tab freshness, accessibility, and destructive confirmation. Link #268 rather than duplicating it.
5. **`decision: supersede OQ-CE-14 for Northline undecided-goal fit`** — `tier-6-decision`, milestone #1. Reconcile Oct 2 with D2; decide whether Northline alone or both exercise events change; update decision/register and matching/results/golden-test plan before code changes.
6. **`ops: reset the deployed exercise for Ann's Oct 16 run-through`** — `tier-3-live-ops`, milestone #1. Record deployed SHA, environment, dataset/checksum, and lock state; clear only Teams 1–4 and close Northline/Harbor results; verify and record before/after state. Run only after confirming this is the fictional exercise deployment.

## Recommended dependency order

1. **Reconcile source and deployment:** capture current deployed SHA/environment and compare it to `main` at `ec471ba…`; run the stakeholder checks against both only if the deploy differs.
2. **Resolve policy gates:** close the open OQ-CE-17 follow-ups and decide the Oct 2 Undecided-overrides-D2 conflict. Confirm the results-baseline seed decision in #295.
3. **Plan/implement data contract:** add event descriptions through ingest/storage/API/UI; decide whether the updated workbook's new column is required and how older workbooks are handled; prove failed upload leaves the prior dataset active.
4. **Implement matching and explanation changes:** implement #289 after confirmation; update Undecided matching and simulation only after the decision record; reduce reasons to one line; keep class-year presentation order separate from tie-break order.
5. **Complete instructor and team observability:** include invited names; fill the persistent status/action-feedback gap; maintain per-team isolation and server-enforced one-run behavior.
6. **Acceptance:** use #299's test list, add missing end-to-end coverage, test simultaneous teams, reloads, second tabs, no-op/error copy, CSV/XLSX hidden-field exclusion, readable projector layout, and <5-second load on the actual classroom machine.
7. **Operations:** once the target deployment is verified, reset Teams 1–4 and close both events; record verification evidence for Ann's Oct 16 run-through.

## Delegated execution prompt for Claude Opus

Use the following prompt in Claude Code after attaching the three named Library files and selecting the SmartMatch Revamped repository.

```text
You are the planning and documentation orchestrator for SmartMatch Revamped. Use Claude Opus 5.5 if that exact model is available; otherwise state the actual model and apply the current official Anthropic Opus prompting and subagent guidance. Work in the repository:
https://github.com/IA-Smart-Match/IA-Smart-Match-Revamped

<mission>
Audit Ann Wang's Oct 2, 2026 stakeholder revisions and user-test checklist against the current source, tests, documentation, GitHub issues, deployment evidence, and the supplied 300-profile workbook. Produce an evidence-backed conflict/blast-radius report, update the repository's documentation system, and make a dependency-ordered plan for every request. Reuse existing GitHub issues; create a tagged issue for a genuinely uncovered task and put it on the existing Oct-14 stakeholder milestone/board. Keep the sprint deadline 2026-10-14, Ann's run-through 2026-10-16, and the later fix-up date 2026-10-30 distinct.

This is planning, documentation, and issue-tracking work. Do not change product code, merge or deploy, clear live exercise data, or alter the stakeholder workbook. You may create a documentation branch/PR and GitHub issues because those are explicit deliverables. Do not commit directly to protected main.
</mission>

<stakeholder_files>
<document name="SmartMatch_Progress_and_Revisions_10022026.docx">Read the supplied attachment in full.</document>
<document name="SmartMatch_User_Test_Checklist_10022026.docx">Read the supplied attachment in full, including tables.</document>
<workbook name="SmartMatch_Student_Body_300_10022026.xlsx">Inspect sheet names, headers, the Events rows for Northline/Harbor, event_description values, Read Me, and the hidden-field definitions. Never publish hidden values.</workbook>
</stakeholder_files>

<known_repo_state>
The audit snapshot observed main at ec471ba222bbad91c16b6875e41d250592041e37 (2026-10-01 merge #254); re-check HEAD and git status before relying on this. Start with README.md, CONTRIBUTING.md, docs/INDEX.md, docs/status-report/README.md, apps/web/AGENTS.md, and relevant class-exercise authorities. Follow repository instructions before any edit.

Known existing tracking to verify, not assume current: milestone #1 “Oct-14 stakeholder board”; #267 tab titles; #268 visible team; #269 invited-name ordering; #271 names after saved-setting deletion; #273 license_line decision; #289 OQ-CE-17 any-match/related-event count; #293 P004 interest-off follow-up; #295 email-everyone seed decision; #299 test write-ups/e2e gap. Search both open and closed issues before creating anything. Existing label tiers include tier-2-exercise-ux, tier-3-live-ops, tier-5-ready, and tier-6-decision.
</known_repo_state>

<delegation>
Use at most five subagents, no nested delegation. Run independent read-only work in parallel, then wait for all results. Keep one owner (you) for final synthesis, all edits, and all GitHub mutations. Ask agents for concise findings with exact file paths, symbol/test names, line references or URLs, evidence excerpts, issue matches, confidence, and unresolved questions. Do not delegate overlapping ownership of writes.

1. Stakeholder-document analyst: extract every requirement, action, acceptance condition, date, lead, and explicit uncertainty from both docs and workbook; separate observation from requested behavior.
2. Backend/data-contract analyst: trace workbook ingestion, schema/migrations, domain factors, simulation, API response allowlists, and hidden-field flow; calculate change blast radius and relevant tests.
3. Frontend analyst: trace all team, instructor, event, results, ranking, download, and action-feedback screens against the checklist; distinguish a missing feature from a feature present in source but absent in the observed deployment.
4. Test/operations analyst: map the checklist to tests, deployment docs/config, run-through setup, reset safety, browser/projector/performance checks, and e2e harness gaps. Do not access or mutate production/live state.
5. Adversarial issue/docs reviewer: search the complete issue history and docs registers for duplicates, stale decisions, date conflicts, and unsupported claims; propose a review matrix and dependency order.

Do not accept agent summaries as proof. The orchestrator verifies material claims in source/tests/docs and records disagreement instead of averaging it away.
</delegation>

<evidence_rules>
- Treat `main` source and tests as implementation evidence; stakeholder browser observations are evidence about the deployed build, not automatically evidence about current `main`.
- Record the commit SHA and note that the contributor guide may be stale if stakeholder evidence proves a deployment exists. Ask for/record the live deployed SHA; never invent it.
- For each item label it: implemented in source; partially implemented; absent; directly conflicts with a prior decision; deployment/source discrepancy; or awaiting owner confirmation.
- Quote only short phrases from the stakeholder docs. Use exact file paths/symbols/tests and link existing issues.
- Use the Oct 2 docs as the latest stakeholder direction. Explicitly reconcile them with Sept 25 decisions instead of silently overriding either.
- Never expose `hidden_true_interests` or `hidden_true_career_goal` values. Confirm the two pink columns never affect ranking and are used only in results/refresh.
- Keep class-year display order (Freshman, Sophomore, Junior, Senior) distinct from the senior-first ranking tie-break.
- No guessed owners, estimates, deployments, passcodes, or test results.
</evidence_rules>

<required_review>
At minimum trace and disposition:
- Jaccard partial credit versus OQ-CE-17's any-match interest / related-event-count proposal, P004 example, golden rankings, and shared-module boundary.
- `Undecided` half-credit under D2/OQ-CE-14 versus Oct 2's Northline request, for both ranker and simulation.
- One-line reason text and major-only/tie copy versus current response/reason composition and UI rendering.
- `Events.event_description` from XLSX through domain, persistence, migration, API, team event pages, and instructor event list.
- Instructor view needs: saved weights, per-event lists/names, per-round results, asking choice, refresh state; keep withheld fields and scores out.
- Button success/refusal feedback, persistent team/event/round/results/asking/refresh status, destructive confirmations, reloads and second tab.
- Email-all comparison, per-team/per-event one-run enforcement, refresh summaries/refresh-all skips, upload rollback, dataset re-point state, team isolation, downloads, browser title, license line, cleanup, projector readability, load time, and e2e coverage.

Inspect the actual current UI as far as the environment permits. If you cannot reach the live deployment, say so and leave live-state checks as acceptance actions.
</required_review>

<deliverables>
1. Add a dated report in `docs/status-report/` that documents the sources/commit, every request and its status, evidence, technical “before vs requested change,” blast radius, risks/decisions, tests, and disposition. Update `docs/status-report/README.md` and relevant docs index only if repository convention requires it; preserve old reports unchanged.
2. Update the authoritative class-exercise decision/open-question record only for decisions confirmed by existing evidence. For the new Undecided conflict, create an explicit decision item with options/safe default and blocked implementation; do not manufacture Ann's answer.
3. Search issue history. For each missing action create a focused GitHub issue with an acceptance checklist, correct existing tier label, links to source/docs, and milestone #1. For existing actions, link the issue and identify any remaining delta; do not duplicate.
4. Update the repository Kanban mechanism in use. If the “board” is the milestone view, put issues on milestone #1; if it is a GitHub Project, use its actual project tooling. If permissions prevent issue/board/docs writes, prepare exact issue drafts and documentation locally, record the permission error, and report what remains blocked.
5. Create a dated, dependency-ordered plan for work through Oct 14, the Oct 16 run-through, and Oct 30 fixes. Include gates, acceptance owner role only where stakeholder names one, technical dependencies, tests, and out-of-scope items.
6. Prepare an updated row-by-row test plan mapped to the stakeholder checklist and issue IDs, including two concurrent teams, reload/re-entry, second-tab duplicate results, upload with the new column, removed-column refusal with old-file retention, hidden-column download exclusion, refresh isolation, projector/browser title, and measured load time.

Write docs/issues as drafts on a new branch and open a PR; do not merge. Do not implement product code or perform destructive live cleanup.
</deliverables>

<execution_sequence>
1. Read repository instructions and inspect branch/status/HEAD; list the actual doc and code paths.
2. Start the five read-only agents and wait for all.
3. Verify key claims yourself in code/tests and search the full issue history.
4. Build a matrix of stakeholder requirement → current behavior → source evidence → status/conflict → blast radius → existing/new issue → dependency/date.
5. Resolve/document decision conflicts and only then draft the plan, report, checklist, and issue set.
6. Have the adversarial reviewer check for duplicate issues, unsupported claims, hidden-field leakage, missed acceptance items, and bad date sequencing. Incorporate corrections.
7. Validate markdown links, issue labels/milestone, and doc index changes. Open a documentation-only PR and report the PR URL, added/updated issue IDs, blocked items, and test/verification status.
</execution_sequence>

<final_response>
Summarize the highest-risk conflicts, the issue/board result, the documentation PR, and what remains blocked. Include the audited main SHA and clearly separate source evidence from deployment evidence.
</final_response>
```

## Prompting-guide note

The prompt above follows Anthropic's current official guidance to be explicit, sequential, and context-rich; use clear XML boundaries for mixed instructions and source documents; and define bounded subagent scopes with the orchestrator retaining final synthesis. Anthropic's current prompt guide refers to Claude Opus 5 and Opus 4.8; this audit did not find a separate official “Opus 5.5” prompting guide. Use Opus 5.5 only if that is the exact available model/alias in the target environment.

References: [Anthropic Prompting best practices](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/prompt-templates-and-variables) · [Claude Code subagents](https://code.claude.com/docs/en/sub-agents).
