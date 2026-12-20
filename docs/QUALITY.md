# Quality gates

## Current verification
The supplied baseline passed the mock-DOM regression run over 576 sessions and 2,880 rounds. This uses fake DOM, mock storage and timers; it is not a real browser or physical Mac test. It exercises paths, not every correct answer. The native source and CI workflow require actual Apple compilation; actual Catalina runtime remains unverified.

## Required next tests
- Unit tests: seeded generators; answer correctness using independent oracles; no repeated/ambiguous choices; valid Sudoku solutions and uniqueness; arithmetic boundaries, Arabic numerical input; difficulty monotonicity where appropriate.
- State tests: correct/incorrect, score computation, timer expiry, premature click, double submit, abandonment, switching routes/language/theme, all levels 1–8, session lengths 5–20, adaptive promotion/demotion, day rollover, distinct daily categories, export/reset/import corrupt/legacy records.
- Browser E2E: Chromium and WebKit/Firefox where available, desktop and mobile widths; keyboard accessibility, RTL, contrast, reduced motion, sound controls, true reload persistence, backup/restore, no uncaught runtime exceptions or external network requests. Test local-file and future hosted mode separately.
- macOS native: compile and ad-hoc sign; launch in own window; no browser/terminal at runtime; resize, minimize, quit/relaunch, keyboard shortcuts, RTL, sound, save/reload, file dialogs, corrupted backup handling; file location/permissions; offline operation. Test Catalina Intel and newer Macs where available. A macOS runner does not guarantee Catalina runtime.
- Data: schema version, item ID uniqueness, deterministic counts, format validation, correct alternatives and source/license metadata, human bilingual review.
- Release: no known severity-1 or severity-2 defects; preserve original progress through migration; docs consistent with observed results; preflight license, privacy, code signing/notarization decisions.

## Definition of done for each work item
1. Acceptance criteria written.
2. Diff scoped and reviewable.
3. Unit/integration tests added where needed.
4. Existing tests rerun without weakening expectations.
5. Actual evidence and unverified scope documented.
6. Owner reviews/approves merge and any publishing actions.
