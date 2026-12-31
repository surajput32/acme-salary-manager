# ACME Salary Management

A full-stack monorepo for HR salary visibility and compensation analytics across 10,000 employees. The Rails API stores original salaries and static FX rates in PostgreSQL; the React dashboard provides a paginated directory and SQL-backed organization analytics.

## Overview & Key Features

- 10,000-employee salary directory with server-side pagination, search, filters, and sorting.
- Original annual base salary stored in each employee's currency, with a cached USD equivalent for fast aggregation.
- Immutable `salary_revisions` audit trail for salary changes, including old/new salary, USD values, currency, reason, and creation timestamp.
- Compensation analytics normalized to USD: headcount, total payroll, average, minimum, maximum, median, and country/department/level breakdowns.
- Static `fx_rates` table for deterministic offline-safe currency conversion.
- Responsive React dashboard for Directory and Analytics views.

## Architecture & Design Decisions

- **PostgreSQL + composite index:** `(country, department)` supports country-and-department filters and country-only filters through the B-tree leftmost-prefix rule. The current schema has no standalone `country` index; a standalone index would be redundant and was intentionally removed/omitted in favor of the composite.
- **Cached `salary_usd`:** `employees.salary_usd` is calculated from `annual_base_salary * fx_rates.rate_to_usd` and stored on the employee. This avoids joining/running currency conversion for every aggregate and keeps analytics fast for 10,000 rows.
- **String lookup columns in v1:** `country`, `department`, and `level` remain strings because v1 needs filtering/grouping and a small fixed seed vocabulary, not metadata, budgets, or lifecycle management. Separate lookup tables would add joins and CRUD complexity without a demonstrated current need.
- **Static FX rates:** `fx_rates` provides deterministic, offline-safe conversion and is intentionally not a live API dependency.
- **Single HR persona:** v1 deliberately skips RBAC/SSO and assumes one authenticated HR manager workflow. See [requirements & deliberate non-goals](./docs/requirements.md).

## Tech Stack

- **Backend:** Ruby on Rails 8 API-only, Ruby, PostgreSQL
- **Frontend:** React 19, TypeScript, Vite, Recharts, Lucide
- **Database:** PostgreSQL with Rails migrations, SQL aggregations, and `PERCENTILE_CONT`
- **Testing:** RSpec/Rails request and model specs, FactoryBot
- **AI Workflow:** GitHub Copilot collaboration log in `docs/ai-workflow.md`

## Local Setup & Running Both Services

### Prerequisites

- Ruby/Bundler matching the backend Gemfile
- Node.js/npm
- PostgreSQL running locally

The default development/test configuration uses the current OS user and database names `backend_development` / `backend_test`. On Linux with local PostgreSQL, create a matching superuser role with:

```bash
sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='$USER'" | grep -q 1 || sudo -u postgres createuser --superuser "$USER"
```

Then create the development database through Rails:

```bash
cd backend
bin/rails db:create
```

For RSpec's test database, create it explicitly:

```bash
RAILS_ENV=test bin/rails db:create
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

`db:seed` is deterministic and idempotent. It upserts six static FX rates and bulk-inserts 10,000 employees in batches.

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

The frontend client also falls back to that URL if `VITE_API_BASE_URL` is unset.

## Running Tests

```bash
cd backend
bundle exec rspec
```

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
- Add frontend component/request tests and production deployment configuration.

## Live Demo & Video Walkthrough

- **Live demo:** `TBD`
- **Loom walkthrough:** `TBD`
