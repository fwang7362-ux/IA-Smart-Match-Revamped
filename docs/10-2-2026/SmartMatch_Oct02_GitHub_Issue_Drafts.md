# SmartMatch Oct 2 review — ready-to-file GitHub issue drafts

Repository: `IA-Smart-Match/IA-Smart-Match-Revamped`  
Milestone for all six: **#1 — Oct-14 stakeholder board** (due 2026-10-14).  
Source: Ann Wang's Oct 2, 2026 Progress and Revisions document and User Test Checklist. These were not created because the connected GitHub integration returned HTTP 403, “Resource not accessible by integration,” for issue writes.

---

## 1. `exercise: ingest and display event descriptions from the Oct 2 workbook`

**Labels:** `tier-5-ready`  
**Milestone:** #1

The Oct 2 workbook adds `Events.event_description` for Northline and Harbor. Current ingest, persisted event shape, instructor/team event views, and database schema do not carry this field, so uploading the new workbook cannot surface the descriptions yet.

**Implement:** carry the source description from workbook parse through persistence and API response into both team event pages (above the sliders) and the instructor event list. Keep instructor-only “why someone would come” commentary out of participant views. Add a migration only if the chosen persistence design requires it; preserve old-dataset behavior deliberately.

**Acceptance:**

- Both descriptions match the uploaded workbook and display on team and instructor pages.
- Empty descriptions on past events remain valid; data-file replacements change the displayed text without a frontend hard-coded copy.
- A missing required column is a plain upload refusal and leaves the prior active dataset/team pointers intact.
- Tests prove neither hidden pink profile column enters any public list, response, page, or download while adding this field.

**Likely seams:** `smartmatch_domain.exercise.ingest`, exercise persistence schema/repository + migration, instructor/event response models, `ExerciseEventPicker`/event pages, instructor events view, upload tests.

**Stakeholder source:** Dr. Ann Wang, *Smart Match: Progress Check and Revisions Due Oct 16* and *Smart Match — User Test Checklist*, both dated 2026-10-02. Track under the existing Oct-14 stakeholder board milestone (Sprint deadline 2026-10-14; stakeholder run-through 2026-10-16).

---

## 2. `exercise: include invited names in the instructor's per-team detail`

**Labels:** `tier-5-ready`  
**Milestone:** #1

The instructor detail currently exposes saved settings, result-run counts, asking choice, and whether refresh has happened, but it does not expose the invited profile names for each saved list/run. Ann needs the full view to lead the class discussion.

**Acceptance:**

- For each team, the instructor can inspect saved list names and the names invited in each event/round, with the relevant saved weights/setting, result counts, chosen asking method, and refresh status.
- Event and round labels are unambiguous; old runs remain understandable if a saved setting is later deleted.
- Reuse existing workspace/dataset-scoped read paths where possible; do not add hidden interests/goals, scores, seeds, workspace IDs, tokens, or internal IDs to the response.
- Tests cover multiple teams, reload, both rounds, and a deleted setting.

**Likely seams:** `InstructorTeams.tsx`, instructor workspace response models/route, repository read projection, exercise instructor tests. Related existing issue: #271 (saved-setting deletion loses result names).

**Stakeholder source:** Dr. Ann Wang, *Smart Match: Progress Check and Revisions Due Oct 16* and *Smart Match — User Test Checklist*, both dated 2026-10-02. Track under the existing Oct-14 stakeholder board milestone (Sprint deadline 2026-10-14; stakeholder run-through 2026-10-16).

---

## 3. `exercise: show one concise reason line per ranked profile`

**Labels:** `tier-2-exercise-ux`  
**Milestone:** #1

The ranked list renders `entry.reason` and then a second “what counted”/factor-label line. Ann's Oct 2 direction is one short reason line per name. A major-only profile must read “same major; nothing else on file”; ties must read “tied on major; ordered by year.”

**Acceptance:**

- Exactly one explanatory line is rendered for each profile at desktop and mobile sizes.
- Major-only and tie wording follows the Oct 2 copy; tie precedence remains deterministic.
- No factor-label subline or second rationale is shown.
- Update API/domain projection and focused tests where the current contract composes the second line.

**Likely seams:** `RankedList.tsx`, ranked-list response/reason builders, OQ-CE-12/design decision record, ranked-list tests.

**Stakeholder source:** Dr. Ann Wang, *Smart Match: Progress Check and Revisions Due Oct 16* and *Smart Match — User Test Checklist*, both dated 2026-10-02. Track under the existing Oct-14 stakeholder board milestone (Sprint deadline 2026-10-14; stakeholder run-through 2026-10-16).

---

## 4. `exercise: show persistent team/round status and clear action feedback`

**Labels:** `tier-5-ready`  
**Milestone:** #1

The Oct 2 checklist asks every team screen to keep team number, event/round, results-used state, asking choice, and refresh status visible, and every action to explain its outcome next to the control. The current branch has a separate narrow team-number issue (#268) and individual action notices; verify each surface before changing it, then close the full checklist gap without duplicating those pieces.

**Acceptance:**

- Every team page has an always-visible status summary for team, event/round, result-run state, asking choice, and refresh state, backed by persisted server reads so it survives reloads and a second tab.
- Success and refusal messages are adjacent to the action, remain until the next action, and state why a no-op occurred.
- Destructive/reset/repoint/refresh-all actions state the scope and require confirmation; one team's action cannot mutate another team's state.
- Accessibility tests cover live announcement, keyboard focus, disabled/reused controls, and projector layout.

**Likely seams:** `ExerciseScreen.tsx`, exercise page action notices, shared API refusal handling, workspace/status response models, `InstructorTeams`/`InstructorUnlock`, focused UI and API tests. Keep #268 as the team-number subtask; do not duplicate it.

**Stakeholder source:** Dr. Ann Wang, *Smart Match: Progress Check and Revisions Due Oct 16* and *Smart Match — User Test Checklist*, both dated 2026-10-02. Track under the existing Oct-14 stakeholder board milestone (Sprint deadline 2026-10-14; stakeholder run-through 2026-10-16).

---

## 5. `decision: supersede OQ-CE-14 for Northline undecided-goal fit`

**Labels:** `tier-6-decision`  
**Milestone:** #1

The 2026-09-25 decision D2 and OQ-CE-14 explicitly grant an undecided career goal 0.5 on broad exploratory events and name Northline and Harbor as included. The 2026-10-02 stakeholder review now says Northline is not broad and asks that an undecided goal not count for it. Current domain code classifies Northline as exploratory, so the current implementation follows the earlier decision and conflicts with the latest review.

**Decision needed/documentation:** record whether the 10/02 instruction supersedes D2 for Northline only or all exercise events; update the OQ/decision record and the case/results-rule description. Do not quietly change the factor or simulation rule before recording the chosen scope.

**Acceptance after decision:** tests show the chosen Northline and Harbor behavior in both matching and simulation (hidden goal remains results-only); the reason line does not claim a fit where none exists; golden rankings/results are reviewed for impact.

**Likely seams:** `student_factors/factors.py`, exercise-event exploratory classification, `simulation.py`, vocabulary, OQ-CE-14/D2 and golden tests.

**Stakeholder source:** Dr. Ann Wang, *Smart Match: Progress Check and Revisions Due Oct 16* and *Smart Match — User Test Checklist*, both dated 2026-10-02. Track under the existing Oct-14 stakeholder board milestone (Sprint deadline 2026-10-14; stakeholder run-through 2026-10-16).

---

## 6. `ops: reset the deployed exercise for Ann's Oct 16 run-through`

**Labels:** `tier-3-live-ops`  
**Milestone:** #1

Before Ann's run-through, clear test work from Teams 1–4 and close results for both exercise events. The current repository has reset/unlock controls, but the stakeholder asks for a clean deployed starting state; verify the target deployment and current data file before taking action.

**Runbook/acceptance:**

- Identify and record the deployed commit, URL/environment, active dataset label/checksum, and current event lock states.
- Confirm this is the fictional exercise environment, then clear only Teams 1–4 and close Northline and Harbor results.
- Verify each team is at the start, no other teams were changed, both results are closed, and dataset/team pointers are correct.
- Record timestamp, operator, before/after state, and rollback/recovery procedure in the operations record.

Do not run this against an unverified environment or a different course's data.

**Stakeholder source:** Dr. Ann Wang, *Smart Match: Progress Check and Revisions Due Oct 16* and *Smart Match — User Test Checklist*, both dated 2026-10-02. Track under the existing Oct-14 stakeholder board milestone (Sprint deadline 2026-10-14; stakeholder run-through 2026-10-16).
