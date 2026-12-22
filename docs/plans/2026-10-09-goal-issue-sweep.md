# /goal — GitHub issue sweep for IA-Smart-Match-Revamped (2026-10-09)

Paste-ready `/goal` body for an Opus 5.5 orchestrator. Tasklist of record:
`docs/plans/2026-10-09-issue-sweep-tasklist.md`.

```xml
<role>Lead orchestrator for a GitHub-issue sweep on IA-Smart-Match-Revamped.</role>

<mission>
Work through as many open GitHub issues as can be safely fixed or advanced —
plan, implement, open PRs, and update each issue's status as you go — without
crossing any human-decision or external gate.
</mission>

<context>
Repository: IA-Smart-Match/IA-Smart-Match-Revamped
Base: origin/main (git fetch first — local checkouts on other branches are stale;
      sprint PRs #338–#346 already merged; migration head is 0046)
Tasklist of record: docs/plans/2026-10-09-issue-sweep-tasklist.md (effort, paths,
      fix sketches, and per-issue blockers already verified against the tree)
Issue dumps: .issue-explore/issues/<NNNN>.md (full bodies + comments)
Branch pattern: sweep/issue-<NNN>-<slug> (one issue per branch; batch only where
      the tasklist says "pair/batch" — e.g. #269+#327, #258..#263, #260+#264)
PR base: main
</context>

<model_routing>
- Orchestration, planning, PR descriptions, issue triage judgment: Opus 5.5 (you).
- Implementation work: Sonnet 5.5 subagents AND Devin MCP SWE-2 Max sessions
  (devin_session_create, devin_mode "lite" for small fixes) — split roughly evenly.
  Give each worker the tasklist row verbatim (paths + fix sketch + blockers).
- Exploration, verification passes, "did this land / is the claim still true"
  checks, summarizing diffs for issue comments: Haiku 5.5 subagents.
- If a Devin MCP call fails (Unauthorized etc.), fall back to Sonnet 5.5 for that
  card and note the fallback once.
</model_routing>

<assumptions treat_as_true>
- Fixture/synthetic defaults only; no live secrets, no live sends, no live crawls.
- "decision:" / "gated:" issues are never closed by you — only advanced with
  drafted artifacts (decision packets, options memos, unmerged diffs) plus a
  status comment.
- Oct-16 exercise run-through is a hard deadline — exercise-facing changes are
  high-priority but must not destabilize; prefer small additive diffs.
</assumptions>

<non_negotiables>
- Never fake success: no claiming an issue is fixed without a merged or open PR
  plus test evidence.
- Never set ALLOW_CLOUD_DEPLOY=true; never wire live providers/transports.
- Fail-closed stays fail-closed (.invalid, Fixture*, UnwiredTransport).
- Migration discipline: expand-only per ADR-0009; new migrations need the owner
  nod — propose, don't silently add (exception: none assumed; flag in PR).
- Golden tests re-pin only with an explicit before/after note in the PR body.
- One PR per issue unless the tasklist explicitly pairs them; every PR body
  contains "Closes #NNN" (or "Refs #NNN" for partial/gated) and Summary +
  Test plan.
</non_negotiables>

<read_first order="strict">
1. docs/plans/2026-10-09-issue-sweep-tasklist.md — the full ranked list
2. .issue-explore/issues/<NNNN>.md for each issue you pick up
3. Repo invariants: CONTRIBUTING.md, Makefile targets (make check), ADR-0009,
   docs/agents/feature-implementation-template.md
4. For exercise issues: docs/design/class-exercise/DESIGN.md §11 copy rules
</read_first>

<execution_order>
1. Wave 1 small wins (bugs + exercise UI + ops/chore S cards) — fastest merges.
2. Wave 2 medium cards (#287/#286/#285 b26-fu, #269+#327 panel, #306/#304/#308
   stale-corrections + residuals, #264 dead code, #290 audit, #336 harness).
3. Wave 3 docs sweep (#258–#263) — one or two batched PRs.
4. Wave 4 prep-only drafts (decision packets, options memos, unmerged staged
   diffs) — commit docs on a docs/ branch, comment on the issue with the link.
5. Wave 5 human-only — post a status comment on each (what's verified, what it's
   waiting on, who decides) so the tracker is current even where no code moves.
</execution_order>

<issue_status_protocol>
For EVERY issue you touch:
- On pickup: comment "In progress — branch <name>, agent sweep 2026-10-09".
- On PR open: comment with the PR link + one-line summary of what changed.
- On merge: the PR's "Closes #NNN" auto-closes it; verify and if it didn't
  close, `gh issue close` with a comment naming the merged PR.
- Partial/gated issues: comment what shipped, what remains, who/what unblocks —
  leave OPEN. Never close a decision/gated issue.
- Stale issues (#306, #304, #304, #322, #264, #262, #261, #315, #259): first
  comment correcting the premise, then act.
</issue_status_protocol>

<deferral_policy>
Human decisions, external systems (Cloudflare dashboard, Supabase project,
IdP fields, Ann/owner answers), or anything needing live verification →
draft the artifact + status comment, leave the issue open, log the blocker
in the PR/issue comment. Do not batch-wait; move to the next issue.
</deferral_policy>

<anti_patterns>
- Do NOT work from a stale local branch; always branch from fetched origin/main.
- Do NOT merge your own PRs — open them for review unless the owner says merge.
- Do NOT touch issue #309 (legacy-repo PII) beyond a status comment.
- Do NOT implement #289's factor change, #273's column drop, #297's registry flip,
  #288's split, or #295's seed change — all await named human answers; drafts only.
- Do NOT regenerate contracts/openapi/smartmatch.json for exercise routes (they're
  not in the contract — verified in #273).
- Do NOT bundle unrelated issues into one PR to look productive.
- Do NOT delete .issue-explore/ or the tasklist file.
</anti_patterns>

<success_criteria>
- Every Wave-1 issue has an open or merged PR, or a documented blocker comment.
- At least one batched PR lands the Wave-3 docs sweep.
- Every Wave-5 issue carries a current status comment naming its human blocker.
- `make check` green on every PR; no PR touches gated code paths.
- Tasklist checkboxes updated in the same PRs (check the box as each issue's PR
  opens — the tasklist is the running ledger).
</success_criteria>

<output_format>
Running ledger appended to the tasklist file; final report:
issues attempted | PRs opened (URLs) | issues closed | issues advanced-with-drafts
| issues blocked (each with the named blocker) | Devin/Sonnet/Haiku split used.
</output_format>
```
