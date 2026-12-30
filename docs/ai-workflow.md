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
