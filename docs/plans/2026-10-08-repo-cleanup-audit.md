# Repo cleanup audit — deferred

**Status:** deferred, recorded 2026-10-08. Nothing here is approved for
deletion. Revisit after the current priority work is done, and re-verify every
finding first: line counts and caller evidence are from `main` @ `10537a48` and
will drift.

**Owner direction (2026-10-08):** customer requirements change often, so
**preserve built features**. A feature that is unreachable today is a candidate
to *reconnect* into the product if the directive changes, not a candidate to
delete. Only genuinely dead code (no feature behind it), duplicate helpers, and
unused dependencies are cleanup candidates.

## How this was produced

- An over-engineering audit (`ponytail-audit`) of the whole tree, split across
  three read-only agents: `apps/web`, `python/smartmatch_*`, and
  `services/api` + `services/worker`. `tools/`, `scripts/`, root files and
  Python dependencies were checked separately.
- Every "no caller" claim comes from a whole-repo grep (including tests,
  fixtures, contracts and string references). **CONFIRMED** means the grep
  shows no runtime caller; **PLAUSIBLE** means it needs a human look.
- Scope was complexity only. Correctness, security and performance were out of
  scope.
- Not checked: settings or env vars that nobody sets (the scan timed out on
  `/mnt/c`); only the worker's spend-ceiling and identity settings were checked
  by hand.
- Python runtime dependencies all have real callers: no cuts there.

Totals as found: about 26,400 lines and 42 of 60 npm runtime dependencies,
about 13,200 lines of them CONFIRMED. Under the preserve-features direction, most
of the line count moves to the "dormant features" table below.

## A. Dormant features — preserve, candidates to reconnect

Built and tested, but no route, job or screen reaches them today. Keep. If a
customer directive brings one back, this is where to start.

| # | Feature | Where | Size | State / what reconnecting needs |
|---|---|---|---|---|
| A1 | Retired admin pages: Dashboard, Pipeline, Calendar, Volunteers, Outreach, Events, Opportunities, plus their panels and hooks | `apps/web/legacy-frontend/src/app/pages/{Dashboard,DashboardSections,Pipeline,Calendar,CalendarSections,Volunteers,VolunteersSections,Outreach,Events,Opportunities}.tsx`; `src/components/{AgenticOutreachPanel,CrawlerFeed}.tsx`; `src/app/components/{PipelineFunnelTiles,DiscoveryFeed,MetricCard}.tsx`; `src/app/hooks/{useUnitMetrics,useAuthorizedUnit}.ts`; supporting code in `src/lib/{api,metrics,signals,calendarCoverage,calendarProvenance}.ts` | ~7,980 lines | No route mounts them; `src/app/legacyRedirects.ts` redirects their addresses. Already policy: `tests/unit/test_cba_surface_composition.py:33` — "Gated surfaces are unreachable, not deleted" (see `docs/plans/open-questions/cba-phase-deferred.md`). Reconnect = add routes, remove redirects. |
| A2 | Paid-extraction spend subsystem (budget reservations, sweeper, paid provider, worker handler) | `smartmatch_domain/spend.py`, `smartmatch_persistence/{spend,spend_sweeper}.py`, `smartmatch_providers/paid.py`, `smartmatch_providers/registry.py:309-374`, `smartmatch_worker/paid_extraction.py`, `smartmatch_worker/main.py:442-455,503-511`, `smartmatch_worker/config.py:494-557` | ~3,070 lines | Ratified by ADR-0015 A1. Only a synthetic provider exists; nothing enqueues `extraction.paid_pages`; no `SMARTMATCH_SPEND_CEILING*` is set anywhere, so the handler never registers. Reconnect = a real paid provider + a producer + ceiling config. |
| A3 | Event extraction: iCal and JSON-LD parsers, candidate resolver, fixture ingest | `smartmatch_domain/{jsonld_parser,ical_parser,event_candidate}.py`, `smartmatch_providers/fixture_ingest.py`, `smartmatch_worker/event_ingest.py` | ~2,600 lines | Only tests call `ingest_fixture_directory_into_events`; `tests/unit/test_fixture_ingest_wiring.py` pins it as unwired. Events come from `routers/manual_events.py` today. Reconnect = a scheduled ingest job. Relates to backlog "Handshake as an event source". |
| A4 | Speaker portal (B26 T6b) | `routers/{speaker_portal,speaker_self,me_contact_channels,speaker_portal_activation}.py` + frontend | ~2,010 lines (API) | Behind `Capability.SPEAKER_PORTAL`, `False` in every scope (`product_scope.py:284,313,349`). Waits on Pia/Lisa (see backlog row 1). |
| A5 | Generic contact-channel router | `services/api/smartmatch_api/routers/outreach_contacts.py` (+ `tests/contract/test_outreach_contacts.py`, 819 lines) | 951 lines | Twin of `cba_contact_channels.py` with 3 field-identical models; no `apps/web` caller. Consent surface. If kept long-term, consider sharing the models with the CBA router. |
| A6 | Production task identity: OIDC/JWT verifiers | `smartmatch_worker/identity.py:203-250,358-536,602-682`, `smartmatch_worker/signature_backend.py`, `smartmatch_providers/jwks.py` | ~875 lines | Planned Cloud Run path. `build_task_verifier` is called without `jwks=`/`signature_verifier=`, so production gets the refusing verifier. When Cloud Run lands, compare against `google.oauth2.id_token.verify_oauth2_token` before wiring the hand-rolled one. |
| A7 | Superseded G1 two-factor scoring | `smartmatch_domain/scoring.py:142-160,236-417`, `factors/topic_relevance.py`, `factors/travel_burden.py` | ~565 lines | CBA path replaced it. `worker/handlers.py:1358` still branches on `SUPERSEDED_G1_MODEL` — stored old-version runs may replay through it. |
| A8 | Small dormant features | `smartmatch_domain/checkin.py` (QR check-in tokens, 450), `smartmatch_domain/feedback.py` (coordinator weight proposals, 331), `smartmatch_domain/cba_topic_explanation.py` (211), `smartmatch_domain/match_depth.py` (151), `smartmatch_providers/resend.py` (Resend email, 339; waits on OQ-002), route-matrix provider in `smartmatch_providers/{registry,base,fixtures}.py` (~147), `POST /v1/units/{unit_id}/pipeline-records/{record_id}/stages` in `routers/pipeline.py:422-514` (~120) | ~1,750 lines | Each is tested and unwired. Check-in has `test_checkin_wiring.py` asserting it stays unwired. |
| A9 | Unmounted screens | `src/app/pages/volunteer/VolunteerConfirmedSpeaker.tsx` (430), `src/app/pages/exercise/ProfilePointsCounter.tsx` + `smartmatch_domain/exercise_points.py` (~426) | ~860 lines | Points counter is the backlog row "Per-profile points counter in the exercise". |
| A10 | Local Cloud Scheduler / Cloud Tasks emulation | `smartmatch_worker/local_scheduler.py`, HTTP half of `local_tasks.py`, `config.py:116-189` | ~430 lines | The only queue that runs today; mirrors the planned GCP shape. A simplification would reverse a documented design decision. |

## B. Cleanup candidates — no feature lost

Safe when there is time. Each removes code or dependencies without removing a
capability.

| # | Tag | What | Where | Size | Evidence / caveat |
|---|---|---|---|---|---|
| B1 | delete | 11 npm deps with zero imports: `@emotion/react`, `@emotion/styled`, `@mui/material`, `@mui/icons-material`, `@popperjs/core`, `canvas-confetti`, `react-dnd`, `react-dnd-html5-backend`, `react-popper`, `react-responsive-masonry`, `react-slick` | `apps/web/legacy-frontend/package.json`; dead `@mui/`/`@emotion/` branch in `vite.config.ts` `manualChunks` | 11 deps | No import in `src/`, `tests/`, config or CSS. CONFIRMED. |
| B2 | delete | 37 never-imported shadcn kit files and the 29 deps only they use (20 `@radix-ui/react-*`, `cmdk`, `embla-carousel-react`, `input-otp`, `next-themes`, `react-day-picker`, `react-hook-form`, `react-resizable-panels`, `sonner`, `vaul`) | `src/app/components/ui/` (accordion … use-mobile; full list in the audit) | 4,245 lines, 29 deps | Zero importers. Generated kit, not product features — `npx shadcn add` restores any of them. Keep `@radix-ui/react-tooltip`: `test_frontend_dashboard_stats_contract.py:479` asserts it. CONFIRMED. |
| B3 | reuse | Duplicate helpers: `EventTimeView` = `StudentEventTimeView` = `SpeakerRequestTimeView`; `_mapped_terms` (`events.py:322` = `student_events.py:638`); `_load_job_or_404` (`jobs.py:81` = `redrive.py:205`); `_token_page`/`_read_answer_form` in `main.py:877-886,948-986` vs `token_pages.py`; `_fold` ×3 (`events.py`, `naics_sectors.py`, `cba_role_categories.py`); `_constraint_name` ×3 in `smartmatch_persistence/exercise/*_repository.py` | services + persistence | ~240 lines | AST body hashes match. CONFIRMED. |
| B4 | shrink | 33 per-router `_authorize_*` helpers share one body → one `authorize_unit(session, principal, unit_id, roles, **policy)` in `smartmatch_api/units.py` | 22 router files | ~370 lines | Keep each helper's name: `tests/authz/test_policy_matrix.py` reads them from the AST. CONFIRMED. |
| B5 | shrink | 98 hand-written tenant composite FKs → `_tfk(col, table, *, ondelete, name)` helper | `smartmatch_persistence/schema.py` | ~400 lines | The schema drift test compares constraint names; 27 FKs carry `name=`. PLAUSIBLE. |
| B6 | delete | Zero-reference files: `FeedbackForm.tsx` (313), `CaliforniaCampusHeatmap.tsx` (232), `OutreachWorkflowModal.tsx` (173), `CrawlerContext.tsx` (45), `breakNeed.ts` (31), `mockProfilePhotos.ts` (29), `figma/ImageWithFallback.tsx` (27) | `apps/web/legacy-frontend/src/` | 850 lines | `git grep -w` returns only the file itself. Check each against section A's direction before deleting — `FeedbackForm` and the heatmap may be feature prototypes. |
| B7 | delete | 31 unused declarations in `src/lib/api.ts` (`rankSpeakers`, `scoreSpeaker`, `fetchVolunteerRecovery`, `initiateWorkflow`, …) and 9 legacy `/api` portal fetchers (`api.ts:1740-1847`) used only by an un-run test | `src/lib/api.ts` | ~530 lines | Keep the 4 crawl helpers: `test_fixture_ingest_wiring.py:648` says "kept, not deleted". Keep anything section A1 would need on reconnect. |
| B8 | delete | Seven uncalled repository methods: `SpeakerContactRepository.list_match_eligible`, `MatchWeightSettingRepository.revisions`, `ExerciseDatasetRepository.list_profiles`, `EventRepository.matchable_terms`, `CbaHandoffRepository.evidence_for_invitation`, `OutreachRepository.get_send_for_job`, `RewardsRepository.load_redemption` | `smartmatch_persistence/*` | ~180 lines | Grep returns only the `def`. CONFIRMED. |
| B9 | delete | `outreach_dryrun.py` (re-exports `outreach.compose_draft`, "adds nothing" per its docstring); persistence-projection half of `public_url.py:330-419` (empty allow-list) | `smartmatch_domain/` | ~250 lines | Test-only callers. CONFIRMED. |
| B10 | native | `@iconify/react` for one icon → `lucide-react` (already in 100 files); `date-fns` for one relative time → `Intl.RelativeTimeFormat` | `src/components/AppIcon.tsx` (sole use `StudentRewards.tsx:88`); `coordinator/RedemptionTicketRow.tsx:17,82` | 2 deps, ~50 lines | Redemption tests may assert exact wording. |
| B11 | native | Hand-rolled worker job-payload parsers → Pydantic models with `ConfigDict(strict=True)` | `smartmatch_worker/handlers.py:338-436,995-1126`, `outreach.py:135-209` | ~170 lines | PLAUSIBLE: tests may assert message text. |
| B12 | native | Four Idempotency-Key validators → one `Annotated[str, Header(alias="Idempotency-Key", …)]` (form already in `manual_events.py:300`) | `commands.py`, `redrive.py`, `cba_invitations.py`, `cba_contacts.py` | ~50 lines | Contract change: missing key becomes 422 instead of `400 idempotency_key_required`. |
| B13 | yagni | Second frontend test runner nobody runs: `npm test` over `tests/**/*.test.ts` (26 files) — fold into `vitest.config.ts` or wire into CI | `apps/web/legacy-frontend/package.json:12` | 0 lines | `verify.yml:276` runs only `test:components`. |
| B14 | shrink | Vite proxy table written twice (`server` and `preview`) → one `const proxy` | `apps/web/legacy-frontend/vite.config.ts` | ~35 lines | CONFIRMED. |

## Checked, not a cut

- `smartmatch_domain/zcta_centroids.py` (1,894 lines): used by
  `services/api/smartmatch_api/zip_proximity.py:186`.
- `pipeline.py`, `rewards.py`, `factor_registry.py`: no repeated per-entity
  block; about half of each file is docstring.
- Exercise DI getters in `exercise_dependencies.py`: tests override them.
- `MaxBodySizeMiddleware`: Starlette ships no body-size limit.
- Python dependencies (`numpy`, `openpyxl`, `defusedxml`, `ortools`,
  `cryptography`, …): all have runtime callers.

## When revisiting

1. Re-run the greps for the rows you plan to touch; this file is a snapshot.
2. Settle section A with the owner row by row: keep dormant, reconnect, or
   retire. Default is keep.
3. Do section B in small PRs, deps first (B1, B2, B10), then dedupe (B3, B4).
4. Deleting a module means deleting its tests; the line counts above exclude
   tests.
