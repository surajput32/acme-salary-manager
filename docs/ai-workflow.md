# AI Workflow Log — ACME Salary Manager

This document tracks how GitHub Copilot was used across milestones, including key prompts, architectural decisions, and issues caught during review.

## Milestone — Backend scaffold cleanup

- **Prompt / goal:** Remove empty Rails scaffold placeholder files that have no runtime or development value.
- **Files changed:** `backend/app/controllers/concerns/.keep`, `backend/app/models/concerns/.keep`, `backend/lib/tasks/.keep`, `backend/script/.keep`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Kept Rails directories that have current code and removed only empty `.keep` placeholders. These placeholders are unnecessary once a directory contains real files or is not used.
- **Bugs caught or refactored:** No behavior changed; the cleanup only removed empty scaffold markers.

## Milestone — Explicit employee salary presence validation

- **Prompt / goal:** Add explicit `presence: true` validation to `Employee#annual_base_salary`, update specs, run specs, and log the milestone.
- **Files changed:** `backend/app/models/employee.rb`, `backend/spec/models/employee_spec.rb`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Kept `numericality: { greater_than: 0 }` alongside presence validation so nil/blank values receive a clear “can't be blank” error while zero and negative values remain rejected as non-positive. The database `null: false` constraint remains the final persistence safeguard.
- **Bugs caught or refactored:** The existing numericality validation rejected nil but did not explicitly classify it as blank. The new presence validation makes the intended requirement explicit and improves validation errors.

## Milestone — `/api/v1` REST API

- **Prompt / goal:** Build the ACME Salary Manager REST API under `/api/v1`, including employee pagination/search/filter/sort, detail with revisions, transactional salary updates with immutable audit trail, SQL analytics, dynamic filters, CORS, and deterministic request specs.
- **Files changed:** `backend/config/routes.rb`, `backend/config/initializers/cors.rb`, `backend/app/services/employee_query.rb`, `backend/app/controllers/api/v1/*.rb`, `backend/spec/requests/api/v1/*.rb`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** A shared `EmployeeQuery` service applies search/filter/sort consistently. List endpoints use SQL `OFFSET/LIMIT`, analytics use database aggregates and PostgreSQL `PERCENTILE_CONT`, and filters use distinct SQL values. Salary updates lock the employee row inside a transaction, update the salary through Active Record callbacks, then create the audit revision atomically. The API uses direct JSON salary parameters with optional nested `employee` support; blank reasons return a clean 422.
- **Bugs caught or refactored:** The initial sort parser retained a direction from an invalid column, so `sort=email desc` incorrectly sorted the default full-name column descending. It now defaults invalid columns to `full_name asc`. Request specs also exposed PostgreSQL `PERCENTILE_CONT` JSON serialization as a number while other aggregates serialize as strings, so specs assert the actual API representation.

## Milestone — Revision ordering by creation timestamp

- **Prompt / goal:** Use `created_at` for salary revision ordering, remove the `changed_at` database column and all code references, and keep immutable revisions' creation timestamp as their audit timestamp.
- **Files changed:** `backend/db/migrate/20261230090133_create_salary_management.rb`, `backend/db/migrate/20261230111055_remove_changed_at_from_salary_revisions.rb`, `backend/app/controllers/api/v1/employees_controller.rb`, `backend/app/models/salary_revision.rb`, `backend/spec/factories/salary_revisions.rb`, `backend/spec/requests/api/v1/employees_spec.rb`, `backend/db/schema.rb`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Kept `created_at` as the single immutable audit timestamp. The detail endpoint orders revisions by `created_at DESC, id DESC` for deterministic newest-first behavior. A new removal migration handles existing databases, while the original migration was edited so fresh databases never create `changed_at`. The rollback restores `changed_at` from `created_at`, then enforces non-null.
- **Bugs caught or refactored:** `changed_at` was duplicated audit state despite revisions being immutable. It was removed so `created_at` is authoritative and cannot drift from the revision creation timestamp.

## Milestone — Redundant salary route action removed

- **Prompt / goal:** Remove the redundant `action: :salary` parameter from the member salary route.
- **Files changed:** `backend/config/routes.rb`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Kept `patch :salary, on: :member` because Rails infers the route action from the named member route. Explicitly setting `action: :salary` was redundant and added no behavior.
- **Bugs caught or refactored:** Removed a redundant route option without changing the URL, helper, or controller action. Route verification confirmed `PATCH /api/v1/employees/:id/salary` still resolves to `api/v1/employees#salary`.

## Milestone — React HR Salary Management dashboard scaffolding and packages

- **Prompt / goal:** Scaffold the React + TypeScript + Vite frontend and install the packages needed by the ACME Salary Management dashboard.
- **Files changed:** `frontend/.gitignore`, `frontend/README.md`, `frontend/eslint.config.js`, `frontend/index.html`, `frontend/package.json`, `frontend/package-lock.json`, `frontend/public/*`, `frontend/tsconfig*.json`, `frontend/vite.config.ts`, `frontend/src/main.tsx`, `frontend/src/App.tsx`, `frontend/src/App.css`, `frontend/src/index.css`, `frontend/src/assets/*`.
- **Key architectural decisions & trade-offs:** Kept the Vite scaffold as a separate commit with TypeScript bundler configuration, React/Vite plugins, ESLint, Recharts, Lucide, and the starter entry point. The scaffold commit intentionally contains only setup and starter UI so feature review can begin from a clean package/config baseline.
- **Bugs caught or refactored:** The original dashboard commit combined scaffold, packages, and feature code. It was reset and split so package/scaffold changes are independently reviewable.

## Milestone — Frontend scaffold cleanup

- **Prompt / goal:** Remove unused Vite starter assets and packages that were not referenced by the ACME dashboard.
- **Files changed:** `frontend/src/assets/*`, `frontend/public/icons.svg`, `frontend/package.json`, `frontend/package-lock.json`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Kept the Vite favicon and React/Vite packages. Removed only unused starter assets and unused Tailwind/devtools packages; the app uses custom CSS and does not import Tailwind or devtools packages.
- **Bugs caught or refactored:** No runtime behavior changed. The cleanup reduces scaffold noise and package-lock size without affecting dashboard feature code.

## Milestone — React HR Salary Management dashboard feature implementation

- **Prompt / goal:** Build the responsive HR Salary Management dashboard feature set on top of the scaffold, including analytics charts, directory search/filter/sort/pagination, employee detail drawer, salary updates, loading/empty/error states, and automatic refresh.
- **Files changed:** `frontend/src/App.tsx`, `frontend/src/App.css`, `frontend/src/index.css`, `frontend/src/api/*.ts`, `frontend/src/hooks/useDebouncedValue.ts`, `frontend/src/utils/format.ts`, `frontend/src/components/*.tsx`, `frontend/.env.example`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Used a typed fetch client with `VITE_API_BASE_URL` and the `http://localhost:3000/api/v1` fallback. Kept API types under `src/api`, reusable UI under `src/components`, and server-side query parameters mapped directly to Rails. Analytics uses Recharts and SQL-provided breakdowns; directory search is debounced 300ms and table sorting/pagination remain server-side. Salary updates submit direct JSON parameters, display 422 errors, close/refresh the drawer after success, and increment directory/analytics refresh keys so both views update when revisited.
- **Bugs caught or refactored:** The starter Vite UI was replaced with the dashboard. The update endpoint returns the employee without embedded revisions, so the typed update client returns `Employee` and the drawer reloads the detail endpoint after save. ESLint's React effect rule initially flagged synchronous loading-state updates inside effects; initial loading remains true, while refresh effects only fetch and update data asynchronously.

## Milestone — Directory, analytics, and salary validation UI improvements

- **Prompt / goal:** Reduce directory/analytics empty space, keep table columns fixed on desktop with responsive mobile fallback, reduce rows/page and row height, keep pagination accessible, remove duplicate page titles, fit analytics charts on one laptop screen, simplify chart legend/x labels, and prevent oversized salary updates from returning 500.
- **Files changed:** `frontend/src/App.css`, `frontend/src/components/DirectoryView.tsx`, `frontend/src/components/EmployeeTable.tsx`, `frontend/src/components/EmployeeDrawer.tsx`, `frontend/src/components/AnalyticsView.tsx`, `frontend/src/components/AnalyticsChart.tsx`, `backend/app/models/employee.rb`, `backend/spec/models/employee_spec.rb`, `backend/spec/requests/api/v1/employees_spec.rb`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Kept desktop table columns fixed with `table-layout: fixed` and explicit widths, while preserving horizontal scrolling on narrow devices. Reduced directory page size to 10, row padding/avatar size, and made pagination sticky on desktop with static fallback on mobile. Analytics now uses three chart columns on laptop widths, a shared legend, abbreviated x labels with full-name tooltips, and current-dollar-to-k tick formatting. Salary UI uses database precision maximum `999999999999.99`; backend model validation enforces the same maximum and rejects converted USD values above database precision with readable errors.
- **Bugs caught or refactored:** The old dynamic SQL Brakeman warnings were not present on latest main because the merged Arel refactor was retained. Oversized salary values could exceed PostgreSQL decimal precision and return 500; model validation now returns 422 before persistence. RSpec increased to 25 examples, all passing.

## Milestone — Analytics spacing cleanup

- **Prompt / goal:** Remove the live PostgreSQL status text and eliminate empty space below chart x-axis labels.
- **Files changed:** `frontend/src/components/AnalyticsView.tsx`, `frontend/src/components/AnalyticsChart.tsx`, `frontend/src/App.css`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Removed the status pill because the page is always live from the API. Reduced the Recharts bottom margin from 55 to 8 while retaining the XAxis height of 55, so the axis label area is reserved once instead of being double-counted.
- **Bugs caught or refactored:** The chart had a second bottom margin in addition to XAxis height, creating excess empty space after the x-axis.

## Milestone — Staff-level monorepo README

- **Prompt / goal:** Create a concise Staff-level root README for the ACME Salary Management monorepo and replace backend/frontend boilerplate with pointers to the root source of truth.
- **Files changed:** `README.md`, `backend/README.md`, `frontend/README.md`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** The root README documents the actual Rails routes, PostgreSQL schema, deterministic seed, frontend package scripts, and API base URL. Architecture notes explain the composite `(country, department)` leftmost-prefix index, cached `salary_usd`, string lookup columns, static FX rates, and single HR persona. The current schema has no standalone `country` index; the README states that a redundant standalone index was intentionally removed/omitted, while accurately noting the composite supports country-only filters.
- **Bugs caught or refactored:** Removed default Rails/Vite boilerplate from subdirectory READMEs so setup and architecture have one maintained source. The README uses the actual seed behavior (`db:seed` upserts six FX rates and bulk-inserts 10,000 employees) and actual frontend fallback URL.

## Milestone — README current-state refresh

- **Prompt / goal:** Update the root README to match the current code, UI, seed, validation, CI/CD, and deployment setup.
- **Files changed:** `README.md`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Documented the current 10-row directory, fixed desktop table columns, sticky pagination, compact three-chart analytics layout, shared chart legend, salary precision validation, deterministic name generation, and idempotent upsert behavior. Added exact GitHub Actions workflow behavior, GitHub secret names, Render/Vercel hook setup, Vercel project/repository/branch/root-directory settings, and frontend lint/build commands.
- **Bugs caught or refactored:** Replaced stale README statements about 25-row pagination, bulk-insert-only seeding, and production deployment configuration as future work. The README now distinguishes hook-only deployment from Vercel Git auto-deploy and documents that the Vercel project must connect to the current `surajput32/acme-salary-manager` repository.

## Milestone — Backend PR CI lint and security fixes

- **Prompt / goal:** Fix the backend PR workflow build failures reported by RuboCop and Brakeman while keeping RSpec green.
- **Files changed:** `backend/app/services/employee_query.rb`, `backend/app/controllers/api/v1/analytics_controller.rb`, `backend/config/initializers/cors.rb`, `backend/config/routes.rb`, `backend/db/migrate/20261230090133_create_salary_management.rb`, `backend/db/seeds.rb`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Replaced dynamic sort SQL with Arel attributes and `asc`/`desc`, and replaced analytics group/order interpolation with a fixed whitelist of Arel attributes. RuboCop array-spacing offenses were corrected in generated/configuration/seed files.
- **Bugs caught or refactored:** Brakeman flagged two whitelisted dynamic SQL paths as possible injection. The refactor removes interpolation from those paths. RuboCop reported 24 array-spacing offenses, all corrected. RSpec remained at 22 examples with 0 failures.

## Milestone — Backend dependency security update

- **Prompt / goal:** Resolve the Bundler Audit critical advisories reported for `image_processing` in the backend PR workflow.
- **Files changed:** `backend/Gemfile`, `backend/Gemfile.lock`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Updated `image_processing` from the Rails scaffold `~> 1.2` constraint to `>= 2.0.3`, retaining Active Storage image variant support while using a patched release.
- **Bugs caught or refactored:** Bundler Audit found critical command/code execution advisories in `image_processing 1.14.0`. The lockfile was updated to a patched 2.x release and the audit rerun.

## Milestone — PR-only backend test and conditional deploy workflows

- **Prompt / goal:** Move the backend CI workflow to the repository root, run backend tests on pull requests targeting main, and gate backend/frontend deployments by changed paths and successful validation.
- **Files changed:** `.github/workflows/backend-ci-test.yml`, `.github/workflows/backend-deploy.yml`, `.github/workflows/frontend-ci-test.yml`, `.github/workflows/frontend-deploy.yml`, `backend/.github/workflows/ci.yml`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** The backend PR workflow is intentionally PR-only and has no push trigger, so it does not run on merges to main. A separate backend deploy workflow runs on backend changes pushed to main, reruns RSpec, then calls the Render deploy hook. Frontend PR validation and frontend deploy hooks are separate, with Vercel deployment triggered only after lint/build succeeds. Path filters keep frontend/backend validations and deployments independent.
- **Bugs caught or refactored:** GitHub Actions ignores workflows under `backend/.github/workflows`; the existing CI file was moved to root. The new backend PR workflow adds PostgreSQL and RSpec, while preserving the existing Brakeman/Bundler Audit/RuboCop checks.

## Milestone — Seed name uniqueness cleanup

- **Prompt / goal:** Reduce exact full-name duplication in the deterministic 10,000-employee seed and ensure rerunning the seed updates existing seeded names without overwriting salary changes.
- **Files changed:** `backend/db/seeds.rb`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Generated names from 20 first names × 25 last names × 20 middle initials, producing 10,000 deterministic combinations. Three deliberate duplicate pairs remain with two occurrences each so the seed contains only three exact duplicate names. `upsert_all` now updates only `full_name` on existing employee codes, preserving salary updates and other user data while repairing old seeded names.
- **Bugs caught or refactored:** The previous periodic mapping repeated every exact full name 100 times. The new mapping makes each generated combination unique and prevents the directory from appearing to show repeated employee rows.