# Worktree / Directory Cleanup Audit — 2026-10-15

Audit of stale repo copies under `~/Documents/GitHub/` and `/home/danny/worktrees/`.
Scope: SmartMatch (IA-Smart-Match-Revamped) and HealthCentral worktree copies. AMP ignored per request.

**Trunks:** `origin/main` for both repos (SmartMatch `origin/main` = `d0b0ee01`; HealthCentral `origin/main` = `3b2236cb`).
**Method:** `git merge-base --is-ancestor` vs `origin/main` + merged-PR list (`gh`) + per-dir `git status --porcelain` + git-internals audit of broken dirs.
**Global facts:** every live branch tip == its `origin/` tip or is merged into `origin/main`; zero stashes in HealthCentral; SmartMatch shared stash has **14 entries incl. `wt-cleanup` backups — do NOT `git stash clear`**.

## Summary

| Group | Safe to delete | Keep / check |
|---|---|---|
| SmartMatch worktrees (`/home/danny/worktrees`, 60 dirs) | **46** | 14 |
| SmartMatch `.claude/worktrees` + `_worktrees` (16 dirs) | **7** | 9 |
| SmartMatch orphan dirs (GitHub root, 6) | **6** (low risk) | 0 |
| HealthCentral `hc-*` dirs (50) | **~40** | 9 + HC repo itself |
| AMP (`AMP-Inquiryon`, `inquiryon_amp_backend`) | — | ignored |

## 1. SmartMatch — SAFE-DELETE (merged into origin/main, clean)

`/home/danny/worktrees/` — use `git worktree remove` (self-verifying; refuses if dirty):

```
ann-1015-docs ann-1015-rule deploy-seed-gate doc-consolidation docs-auth-sync
fix-exercise-matching-flake fix-main-brand oct16-269 oct16-allowedhosts
oct16-checklist-fixes oct16-csv-nostore oct16-lockout oct16-recap
pin-check-numbers req-ann-sync signup-stepb
sweep-267 sweep-270 sweep-272 sweep-274 sweep-278 sweep-279 sweep-281
sweep-282 sweep-283 sweep-284 sweep-285 sweep-286 sweep-290 sweep-304
sweep-308 sweep-310 sweep-322 sweep-332 sweep-333 sweep-334 sweep-docs-batch-1
wang-390 wang-391 wang-docs wang-lift wang-rule
```

Detached at former `origin/main` tips, zero own commits — delete freely:
`merge-main` `sim-main` `sweep-webdeps` `wang-audit-fable`

In-repo `.claude/worktrees/` — merged, clean:
`agent-a4e410e9d18ce37ff` `agent-a5ae30409d24f399d` `agent-a69f114f5629a69ef` `agent-ab191267f7a0748e5`
`agent-adbf640163668baeb` — stale duplicate of merged `feat/exercise-default-weights-3322`; needs `worktree remove --force` (9 dirty lines = old file versions; commits live on the branch).

`_worktrees/audit-main` — detached at trunk, clean → delete.

`IA-Smart-Match-Revamped.worktrees/oct-2-implementation` — `feat/oct-2-stakeholder-revisions` fully pushed, clean → `worktree remove`; `.worktrees/` parent had no other entries.

## 2. SmartMatch — KEEP (open PRs)

| Dir | Branch | Open PR |
|---|---|---|
| sweep-264 | sweep/issue-264-dead-legacy-frontend | #371 |
| sweep-269 | sweep/issue-269-327-results-panel | #370 |
| sweep-287 | sweep/issue-287-invitation-token-send-time | #376 |
| sweep-294 | sweep/issue-294-eight-team-draft | #383 |
| sweep-297 | sweep/issue-297-registry-3-flip-draft | #374 |
| sweep-306 | sweep/issue-306-scenario-compare | #360 |
| sweep-317 | sweep/issue-317-points-counter-proposal | #359 |
| sweep-320 | sweep/issue-320-drop-factor-names | #386 |
| sweep-336 | sweep/issue-336-asking-choice-harness | #363 |
| sweep-drafts | docs/sweep-2026-10-09-drafts | #377 |
| `.claude/worktrees/agent-a88cce775c65e40c4` | worktree-agent-… | active agent (~Oct 16, at origin/main tip) |

Dirs themselves are lossless to remove (branches pushed); keeping the dirs is only needed if PR work continues there.

## 3. SmartMatch — CHECK before deleting

| Dir | Reason |
|---|---|
| `sweep-280` | Branch merged BUT dirty: modified `python/smartmatch_domain/smartmatch_domain/events.py` + untracked `tests/unit/test_exact_time_dst.py` |
| `_worktrees/deploy-demo` | In-trunk but untracked `.demo.env` + `start-demo.sh` inside |
| `oct14-plans` | **2 unpushed commits on detached HEAD — the only copy.** Salvage: `git -C oct14-plans branch save-oct14-plans` before removing |
| `oct16-localtest` | Local-only `test/oct16-local` (5 merge commits); ref survives dir removal — probably delete |
| `sweep-ledger` | `docs/issue-sweep-2026-10-09-ledger` 3 ahead, pushed, no PR — bookkeeping docs |
| `.claude/worktrees/agent-a284434c014297233` | `local/desk-clickthrough` — 6 unpushed commits |
| `.claude/worktrees/agent-ab8897b4c16a2ac3b` | `fix/pr337-audit-findings` — 5 unpushed commits |
| `.claude/worktrees/agent-adba068090d30bf98` | `fix/exercise-accdb-fixture` — 1 unpushed commit (Access binary fixture) |
| `.claude/worktrees/agent-ae814f022fd3e475f` | `cmp/b-combined` — 1 unpushed commit |
| `.claude/worktrees/exercise-review-port-instructor` | `port/exercise-review-instructor` — 2 unpushed commits |
| `_worktrees/agent-frontend-consumers` | Orphan copy, no `.git` — `diff -r` vs origin/main or accept loss |
| `_worktrees/login-recovery`, `_worktrees/setup-health-deploy` | Broken Windows-path gitfiles, gitdirs pruned — `rm -rf` is the fix |

Unpushed-branch dirs: deletion is safe for committed work (refs persist in `.git`) — the question is whether the *branches* should be pushed/kept.

## 4. SmartMatch orphan dirs (GitHub root) — delete, low risk

```
smartmatch-wt-match-engine smartmatch-wt-pipeline-caller
ia-plan-a1b ia-plan-adr0011 ia-plan-perf IA-Smart-Match-Frontend-Dev
```

All broken worktrees (gitdirs deleted; `git -C` fails). Content frozen ~Aug 28–Sep 7. No `.env`, node_modules, patches, or DB files — only `.agent-memory.yaml`/`.cursor` noise. Caution: `IA-Smart-Match-Frontend-Dev` is the richest (plans through Sep 7, tests/fixtures) — 30-sec `diff -r docs/plans` vs repo before `rm -rf`; its branch was likely `origin/frontend-dev` (`b360ac6`).

## 5. HealthCentral

Main checkout `HealthCentral/` is on `docs/rsi-loop-research` (PR #68 open) — KEEP.

### 5a. Live worktrees — merged + verified clean `git status` (15) — SAFE-DELETE

```
hc-ao-exec hc-bkup-torn hc-dev-sh hc-disclaimer hc-dose-var hc-e2e-flake
hc-gam-badges hc-gam-v2-t1 hc-hover-touch hc-med-utc hc-owner-rows
hc-owner-rows2 hc-owner-rows3 hc-utc-sweep hc-wearables
```

Note: `hc-utc-sweep` had a merge commit dated Oct-15 (recently active) but branch `fix/utc-sweep` is merged.

### 5b. Broken worktree dirs — plain `rm -rf` (25)

Gitdirs already pruned; all committed work pushed (branch tips == origin). No `.env`/data files; only `.vite` caches inside:

```
hc-audit-order hc-bgwarn hc-c2-closure hc-cleanup hc-codex-consolidate hc-devps1
hc-gam-fix hc-gam-v2 hc-hist-race hc-med500 hc-npm-audit-2 hc-p5
hc-para-measure hc-para-r3 hc-rl-exports hc-rr7 hc-rsi-plan hc-streak-0b
hc-tw4-plan hc-w10 hc-w4 hc-w4-plan hc-w5-owner-rows hc-l0-docs hc-l0-verify
```

Caveats: broken dirs can't `git status` → never-committed edits theoretically undetectable (low risk: every candidate branch pushed; trees vintage ≈Oct-7/8). `hc-l0-docs`/`hc-l0-verify` have unidentified branches — eyeball before rm. `hc-gam-fix`/`hc-gam-v2` branch ambiguous but all candidate branches pushed.

### 5c. KEEP — open PRs (9)

| Dir | Branch | Open PR |
|---|---|---|
| hc-adhere-tz | fix/adherence-patterns-tz | #97 |
| hc-assist-utc | fix/assistant-utc | #95 |
| hc-gam-v2-t24 | feat/gamification-v2-t24 | #84 |
| hc-rl-export | fix/rl-export-prompt-snapshot | #82 |
| hc-sched-owner | fix/dose-schedule-ownership | #99 |
| hc-tw4 | feat/tailwind4 | #74 (backup branch `tw4-backup-47a074f` also exists, no PR) |
| hc-w4-refresh | fix/w4-legacy-abstain | #72 |
| hc-wave6-design | docs/wave6-design | #100 (active Oct-15) |
| hc-wear-plans | docs/wearables-plans | #94 (active Oct-14) |

## 6. Other findings

- Untracked files in SmartMatch repo root (user's call): `WangQuestion10_10_26.pdf` (3.4 MB), `.issue-explore/`, `docs/10-2-2026/`, `docs/plans/2026-10-09-goal-issue-sweep*.md`, `2026-10-09-issue-sweep-tasklist.md`
- Regenerable caches: `.grimp_cache`, `.import_linter_cache`, `.mypy_cache`, `.pytest_cache`, `.ruff_cache`
- HealthCentral `.git/worktrees/` also holds `hand`/`l0v` entries pointing into `/tmp/claude-1000/...` — marked prunable; `git worktree prune` cleans them.
- Not audited (unrelated projects in `~/Documents/GitHub/`): ASL-App, BroncoHack2026-*, CS4210_MachineLearning, DIGITAL-*, HackathonForBetterFuture2026, Herculean, Hermes, ITC_2025, MEP_*, PersonalWebsite, PortfolioWebsiteV1, RememberMe-Map, Screenshot-Ingestion, SelfCFO, TakeBackMyDay, agents, design-refs, everything-claude-code, flutter_test_1, skills.

## Suggested deletion order

1. `git worktree remove` the 46 merged `/home/danny/worktrees` dirs (+ `--force` for `agent-adbf…`)
2. `git worktree remove` the 15 clean HC worktrees
3. `rm -rf` the 25 broken `hc-*` dirs (eyeball `hc-l0-*` first)
4. `rm -rf` the 6 SmartMatch orphan dirs (diff `Frontend-Dev/docs/plans` first)
5. Resolve CHECK items (salvage `oct14-plans`, inspect `sweep-280`/`deploy-demo` dirt, decide push-vs-discard on unpushed branches)
6. `git worktree prune` + `git branch -d` merged branches in both repos


## Execution update — 2026-10-19

This records cleanup performed after the 2026-10-15 audit. GitHub API access failed during this run; PR state and remote freshness remain unverified. Decisions below use locally cached origin/main refs and the last-known open-PR list above.

### HealthCentral

- Removed 31 clean registered worktrees whose HEADs were ancestors of cached origin/main. Deleted 31 corresponding local branches only when normal git branch -d accepted them.
- Kept the main checkout and all 9 last-known open-PR worktrees. Moved the 9 PR worktrees with git worktree move into the sibling directory HealthCentral.worktrees/.
- Moved the 25 broken-link directories intact into HealthCentral.worktrees/legacy-unlinked/. Their old .git pointers still target missing metadata; contents were preserved and not audited as clean.
- Added HealthCentral.worktrees/README.md with the layout and future worktree path convention. A prune dry-run reported no stale HealthCentral worktree metadata.
- The main HealthCentral checkout remains dirty exactly as before; its files were preserved.

### SmartMatch

- Removed 49 clean registered worktrees under /home/danny/worktrees and deleted their corresponding local branches when git branch -d accepted them.
- Removed 6 clean merged project-local worktrees. Deleted fix/pr337-audit-findings with git branch -D only after confirming its tip is an ancestor of cached origin/main and no worktree still used it.
- Preserved all last-known open-PR worktrees, dirty sweep-280, the unique-commit worktrees, the dirty duplicate worktree for feat/exercise-default-weights-3322, the deploy-demo worktree, and oct-2-implementation.
- Preserved all root-level user files and the 14-entry stash. Did not remove the sweep-320 index.lock or run SmartMatch worktree prune.
- The SmartMatch root remains on Frontend-Experimental with its existing untracked user files.

### Why the folders existed

Each Git worktree is a separate real checkout directory. Parallel tasks created one checkout per branch, and earlier orchestration placed them flat beside each repository. Future HealthCentral worktrees should go under HealthCentral.worktrees/<task>; remove merged clean worktrees with git worktree remove. This groups active checkouts without deleting their working files.

- The 6 unregistered SmartMatch root orphan folders were not removed. A current docs/plans comparison showed IA-Smart-Match-Frontend-Dev contains historical plans absent from the primary repo, including 2026-08-28-a1-institutional-sign-in-plan.md and 2026-08-28-d6-rewards-s8-s9-plan.md. The other five remain pending their own content comparisons.
