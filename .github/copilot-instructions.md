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

## AI Workflow Logging
- At the end of each completed feature or milestone, remind me to update (or update when asked) `docs/ai-workflow.md` with:
  1. Prompt / goal
  2. Files changed
  3. Key architectural decisions & trade-offs
  4. Bugs caught or refactored