# Architecture and Product Decision Log

This file separates approved decisions from proposals and unresolved questions. An AI agent must not promote a proposal to an approved decision without owner approval.

## Approved baseline

| ID | Decision | Basis |
|---|---|---|
| D-001 | Android is the MVP platform | PRD |
| D-002 | Flutter is the mobile framework | PRD and repository |
| D-003 | Supabase Auth, PostgreSQL, and Supabase Storage are used | PRD |
| D-004 | One owner account maps to one workshop in MVP | PRD |
| D-005 | MVP requires an online connection | PRD |
| D-006 | Currency is integer Rupiah with no decimal places | PRD |
| D-007 | Database schema and RLS SQL in PRD are the baseline | PRD |

## Open Decisions — owner approval required

| ID | Question | Why it matters | Status |
|---|---|---|---|
| OQ-01 | Which state management approach/package? | App-wide state and testability | Open |
| OQ-02 | Which routing approach/package? | Navigation and auth guards | Open |
| OQ-03 | Dependency injection approach? | Construction and testing of services | Open |
| OQ-04 | Exact feature folder/layer structure? | Maintainability and consistency | Open |
| OQ-05 | Minimum supported Android SDK/device baseline? | Compatibility and plugin selection | Open |
| OQ-06 | CI provider and required checks? | Automated quality gates | Open |
| OQ-07 | Logging/crash monitoring provider? | Diagnostics and privacy | Open |
| OQ-08 | Production backup and recovery procedure? | Data resilience | Open |
| OQ-09 | Integration test environment strategy? | Safe repeatable backend tests | Open |
| OQ-10 | Release/distribution target (internal APK, Play testing, Play Store)? | Signing, privacy, release process | Open |

## Change process

For each proposed decision, provide:
1. Problem and context.
2. Options considered.
3. Recommendation and reasons.
4. Trade-offs and risks.
5. Impacted files/dependencies/data.
6. Migration/rollback approach.

Record owner approval, date, and decision outcome before implementation.
