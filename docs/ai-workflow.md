# AI Workflow Log — ACME Salary Manager

This document tracks how GitHub Copilot was used across milestones, including key prompts, architectural decisions, and issues caught during review.

## Milestone — Backend scaffold cleanup

- **Prompt / goal:** Remove empty Rails scaffold placeholder files that have no runtime or development value.
- **Files changed:** `backend/app/controllers/concerns/.keep`, `backend/app/models/concerns/.keep`, `backend/lib/tasks/.keep`, `backend/script/.keep`, `docs/ai-workflow.md`.
- **Key architectural decisions & trade-offs:** Kept Rails directories that have current code and removed only empty `.keep` placeholders. These placeholders are unnecessary once a directory contains real files or is not used.
- **Bugs caught or refactored:** No behavior changed; the cleanup only removed empty scaffold markers.
