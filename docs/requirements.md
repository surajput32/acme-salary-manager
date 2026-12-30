# ACME Salary Management — Requirements Document (v1)

## 1. Goal & Persona
- **Persona:** HR Manager at ACME (10,000 employees across multiple countries).
- **Problem:** Managing salaries in spreadsheets is error-prone and makes answering org-wide compensation questions slow and tedious.
- **Goal:** Replace spreadsheets with a fast, web-based tool to view, search, update, and analyze employee compensation across countries.

## 2. Core Features (In Scope — v1)
1. **Employee Salary Directory (10,000 seeded rows):** Server-side paginated, searchable, filterable (country, department, role/level, salary range), and sortable table.
2. **Salary Management & Audit Trail:** Create/update employee salary with validation and an immutable `salary_revisions` history (old salary, new salary, effective date, reason).
3. **Compensation Analytics ("How the Org Pays People"):** Server-side SQL aggregations normalized to a base currency (USD), showing total payroll, average/min/max/median by country and department, and headcount breakdown.
4. **Seed Script:** Deterministic bulk seed script generating 10,000 realistic employees across multiple countries and departments.

## 3. Deliberately Out of Scope (and Why)
- **Payroll disbursement, taxes, PF/401k:** Out of scope for compensation visibility and would add country-specific regulatory complexity.
- **Full RBAC / SSO:** Single HR Manager persona in v1; adding enterprise SSO would distract from core data modeling and analytics.
- **Live FX rate APIs:** Using a static seeded `fx_rates` table keeps the app deterministic, fast, and demo-safe offline.
- **CSV/Excel bulk import-export:** Can be added cleanly in v2 once the core schema and validations are proven.

## 4. Confirmed Scope Decisions (Aligned with HR)
- **Multi-Currency Handling:** Store original `currency` and `annual_base_salary` per employee, and normalize cross-country analytics to **USD** using a seeded static `fx_rates` table (deterministic, offline-safe; live FX rates omitted).
- **Compensation Scope:** **Annual gross base salary** for full-time employees only. Bonuses, equity, and tax deductions are deliberately omitted to keep data modeling focused on compensation visibility.
- **Authentication & Roles:** Single **HR Manager** persona; full authentication, RBAC, and SSO are intentionally skipped so effort stays on core salary management and analytics.