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

## Milestone — Frontend scaffold cleanup

- **Prompt / goal:** Remove unused Vite starter assets and packages that were not referenced by the ACME dashboard.
- **Files changed:** `frontend/src/assets/*`, `frontend/public/icons.svg`, `frontend/package.json`, `frontend/package-lock.json`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Kept the Vite favicon and React/Vite packages. Removed only unused starter assets and unused Tailwind/devtools packages; the app uses custom CSS and does not import Tailwind or devtools packages.
- **Bugs caught or refactored:** No runtime behavior changed. The cleanup reduces scaffold noise and package-lock size without affecting the dashboard feature code.
