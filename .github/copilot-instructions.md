# Project Instructions — ACME Salary Management

## Stack & Architecture
- Backend: Ruby on Rails API-only with relational DB (PostgreSQL), RSpec tests
- Frontend: ReactJS + TypeScript (Vite)
- Scale target: 10,000 employees across multiple countries

## Engineering Standards
- Keep changes small, focused, and easy to review.
- Use server-side pagination, filtering, sorting, and SQL aggregations (never send 10k rows to the browser).
- Write fast, deterministic RSpec unit/request tests for core logic and edge cases.
- Use static FX rates for currency normalization unless explicitly asked otherwise.

## AI Workflow Logging (Automatic)
- After completing any feature, migration, refactor, or bug fix, **automatically append** a new entry to `docs/ai-workflow.md` before concluding your response.
- Do not ask for permission to update it and do not overwrite previous entries.
- Use this exact Markdown format for every entry:

### [YYYY-MM-DD] <Short Milestone Title>
- **Prompt / Goal:** <1–2 sentence summary of what I asked>
- **Files Changed:** <bullet or comma-separated list>
- **Key Decisions & Trade-offs:** <why we chose this approach>
- **Issues Caught / Refactored:** <any bugs, redundant indexes, or adjustments made>