# Plans

Design proposals for non-trivial work: what to build, why, and in what order.
Plans are **not** the task tracker. Who is doing what lives in GitHub Issues,
and [backlog.md](backlog.md) indexes the R/A items until each has an issue.

## Lifecycle

Every plan starts with a header:

```yaml
---
status: draft | active | done | abandoned
updated: YYYY-MM-DD
issue: "#N", or a note
---
```

| Status | Meaning |
| --- | --- |
| `draft` | Proposal under discussion. Don't implement it yet. |
| `active` | Approved. Items are being turned into issues and implemented. |
| `done` | Implemented. Move the file to `archive/`. |
| `abandoned` | Not pursued. Say why in one line under the header, then move it to `archive/`. |

Rules:

- Update `updated:` whenever the plan's content or status changes.
- When a plan produces a lasting product or architecture rule, record it as an
  ADR or a decision-log entry in `docs/decisions/`. A plan is not where future
  agents look for current rules.
- Keep item IDs (R01, A07, …) stable, and use them in issue titles and commits.

## Current plans

| Plan | Status |
| --- | --- |
| [ABSTRACTION_REFACTORING_PLAN.md](ABSTRACTION_REFACTORING_PLAN.md) | active |
| [EXAM_HISTORY_PLAN.md](EXAM_HISTORY_PLAN.md) | active (all but H03 done) |
| [QUESTION_EXPLANATIONS_PLAN.md](QUESTION_EXPLANATIONS_PLAN.md) | draft |
| [STUDY_TIPS_PLAN.md](STUDY_TIPS_PLAN.md) | active (page built; when to show it undecided) |
| [SCS_EXPLANATIONS_PLAN.md](SCS_EXPLANATIONS_PLAN.md) | draft |
| [GLOSSARY_PLAN.md](GLOSSARY_PLAN.md) | active (compiler, practice UI and Glosario page in; overrides, report, content open) |
| [QUESTION_SEARCH_PLAN.md](QUESTION_SEARCH_PLAN.md) | active (all done but the Android check) |
| [ONBOARDING_PLAN.md](ONBOARDING_PLAN.md) | active |
| [WHITE_LABEL_PLAN.md](WHITE_LABEL_PLAN.md) | active |
| [DESIGN_REFRESH_PLAN.md](DESIGN_REFRESH_PLAN.md) | active (all D items done; P01–P05 open) |
| [PURCHASES_PLAN.md](PURCHASES_PLAN.md) | draft |
| [ACCOUNT_API_PLAN.md](ACCOUNT_API_PLAN.md) | draft |
| [archive/REPOSITORY_LAYERS_PLAN.md](archive/REPOSITORY_LAYERS_PLAN.md) | done |
| [archive/SIMULACRO_PRESETS_PLAN.md](archive/SIMULACRO_PRESETS_PLAN.md) | done |
| [archive/PAUSED_SIMULACROS_PLAN.md](archive/PAUSED_SIMULACROS_PLAN.md) | done |
| [archive/WIDGETBOOK_PLAN.md](archive/WIDGETBOOK_PLAN.md) | done |
| [../docs/REFACTORING_REVIEW.md](../docs/REFACTORING_REVIEW.md) (R01–R27) | mostly done; see backlog |
