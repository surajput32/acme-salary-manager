# ACME Salary Management

A full-stack monorepo for HR salary visibility and compensation analytics across 10,000 employees. The Rails API stores original salaries and static FX rates in PostgreSQL; the React dashboard provides a responsive directory and SQL-backed organization analytics.

## Overview & Key Features

- 10,000-employee salary directory with server-side pagination, search, filters, sorting, and 10 rows per page.
- Fixed desktop table column widths with horizontal scrolling on narrow devices.
- Sticky pagination on desktop and static pagination fallback on mobile.
- Original annual base salary stored in each employee's currency, with cached USD equivalent for fast aggregation.
- Immutable `salary_revisions` audit trail for salary changes, including old/new salary, USD values, currency, reason, and creation timestamp.
- Employee detail drawer with current salary, USD equivalent, revision timeline, required reason, and readable 422 validation errors.
- Salary update UI/backend validation at PostgreSQL decimal precision maximum `999999999999.99`; converted USD overflow is also rejected.
- Compensation analytics normalized to USD: headcount, total payroll, average, minimum, maximum, median, and country/department/level breakdowns.
- Three compact laptop-friendly charts with a shared legend, abbreviated x labels, full-name tooltips, and `$k` Y-axis ticks.
- Static `fx_rates` table for deterministic offline-safe currency conversion.
- Responsive React Directory and Analytics views with loading skeletons, empty states, error banners, and automatic refresh after salary updates.

## Architecture & Design Decisions

- **PostgreSQL + composite index:** `(country, department)` supports country-and-department filters and country-only filters through the B-tree leftmost-prefix rule. The current schema has no standalone `country` index; a standalone index would be redundant.
- **Cached `salary_usd`:** `employees.salary_usd` is calculated from `annual_base_salary * fx_rates.rate_to_usd` and stored on the employee. This avoids joining/running currency conversion for every aggregate and keeps analytics fast for 10,000 rows.
- **String lookup columns in v1:** `country`, `department`, and `level` remain strings because v1 needs filtering/grouping and a small fixed seed vocabulary, not metadata, budgets, or lifecycle management. Separate lookup tables would add joins and CRUD complexity without a demonstrated current need.
- **Static FX rates:** `fx_rates` provides deterministic, offline-safe conversion and is intentionally not a live API dependency.
- **Single HR persona:** v1 deliberately skips RBAC/SSO and assumes one authenticated HR manager workflow. See [requirements & deliberate non-goals](./docs/requirements.md).
- **Deterministic seed:** The seed upserts six FX rates and 10,000 employees. Name generation uses 20 first names × 25 last names × 20 middle initials, with only three intentional duplicate pairs of two occurrences each.
- **Idempotent employee updates:** `upsert_all` updates only `full_name` for existing employee codes, repairing old seeded names without overwriting salary changes or other user data.

## Tech Stack

- **Backend:** Ruby 3.3.14, Rails 8 API-only, PostgreSQL
- **Frontend:** React 19, TypeScript, Vite, Recharts, Lucide
- **Database:** PostgreSQL with Rails migrations, SQL aggregations, `PERCENTILE_CONT`, and cached USD salary
- **Testing:** RSpec/Rails request and model specs, FactoryBot
- **CI/CD:** GitHub Actions; Render deploy hook for backend; Vercel deploy hook for frontend
- **AI Workflow:** GitHub Copilot collaboration log in `docs/ai-workflow.md`

## Local Setup & Running Both Services

### Prerequisites

- Ruby 3.3.14 and Bundler
- Node.js 22 and npm
- PostgreSQL running locally

The default development/test configuration uses the current OS user and database names `backend_development` / `backend_test`. On Linux with local PostgreSQL, create a matching superuser role with:

```bash
sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='$USER'" | grep -q 1 || sudo -u postgres createuser --superuser "$USER"
```

If your local PostgreSQL role differs from `$USER`, set `DATABASE_URL` or update `backend/config/database.yml` locally.

### 1. Backend

```bash
cd backend
bundle install
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
bin/rails s -p 3000
```

For a clean local test database:

```bash
cd backend
RAILS_ENV=test bin/rails db:create db:schema:load
bundle exec rspec
```

`db:seed` is deterministic and idempotent. It upserts six static FX rates and 10,000 employees in batches. Existing employee codes update only `full_name`, preserving salary changes.

### 2. Frontend

In another terminal:

```bash
cd frontend
npm install
cp .env.example .env
npm run dev
```

The Vite dev server runs at `http://localhost:5173`. `.env` uses:

```env
VITE_API_BASE_URL=http://localhost:3000/api/v1
```

The frontend client falls back to that URL if `VITE_API_BASE_URL` is unset.

## Running Tests

Backend:

```bash
cd backend
bundle exec rspec
```

Frontend validation:

```bash
cd frontend
npm run lint
npm run build
```

## CI/CD

GitHub Actions workflows live at the repository root:

- `backend-ci-test.yml`: runs for every PR targeting `main`; PostgreSQL, clean schema load, RSpec, Brakeman, Bundler Audit, and RuboCop.
- `backend-deploy.yml`: runs on backend changes pushed to `main`; reruns RSpec, then calls `RENDER_DEPLOY_HOOK_URL`.
- `frontend-ci-test.yml`: runs for frontend changes in PRs targeting `main`; npm lint/build.
- `frontend-deploy.yml`: runs on frontend changes pushed to `main`; npm lint/build, then calls `VERCEL_DEPLOY_HOOK_URL`.

GitHub Actions repository secrets:

```text
RENDER_DEPLOY_HOOK_URL
VERCEL_DEPLOY_HOOK_URL
```

For hook-only frontend deployment:

- Vercel project must connect to `surajput32/acme-salary-manager`, not a separate Vercel-created repository.
- Production branch: `main`.
- Root Directory: `frontend`.
- Framework: Vite.
- Build Command: `npm run build`.
- Output Directory: `dist`.
- Install Command: `npm ci`.
- Node.js: 22.
- Disable Vercel Git auto-deploy so GitHub Actions is the sole deploy trigger.
- Set Ignored Build Step to **Don't ignore build step** for deploy-hook builds.

Render backend deployment uses the Render deploy hook and should have Render Auto-Deploy disabled so GitHub Actions is the sole deploy trigger.

## API Endpoints Summary

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/v1/employees` | Paginated/searchable/filterable/sortable employee directory |
| `GET` | `/api/v1/employees/:id` | Employee detail plus newest-first salary revisions |
| `PATCH` | `/api/v1/employees/:id/salary` | Transactional salary update + immutable audit revision |
| `GET` | `/api/v1/analytics/summary` | USD totals, statistics, median, and country/department/level breakdowns |
| `GET` | `/api/v1/filters` | Distinct countries, departments, levels, and currencies |

## Artifacts & Documentation

- [Requirements & deliberate non-goals](./docs/requirements.md) — one-page v1 scope, persona, compensation scope, static FX decision, and out-of-scope items.
- [AI workflow log](./docs/ai-workflow.md) — prompts, architectural decisions, review catches, and milestone history.

## Trade-offs & Future Improvements (v2)

- Add RBAC/SSO and per-user audit identity.
- Add CSV/Excel import and export.
- Replace static FX rates with a live FX API, caching, and rate-effective dates.
- Extract country/department/level lookup tables when metadata, budgets, localization, or lifecycle management are required.
- Add salary-effective dates and revision approval workflows.
- Add frontend component/request tests.
- Add production monitoring, rollback, and deployment health checks.

## Live Demo & Video Walkthrough

- **Live demo:** `TBD`
- **Loom walkthrough:** `TBD`
