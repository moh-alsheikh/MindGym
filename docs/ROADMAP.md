# Roadmap — baseline 4.1 to a reliable 5.0

Targets below are proposals, not implemented features or commitments. Complete milestone gates sequentially; keep game IDs stable.

| Milestone | Deliverable | Exit gate |
|---|---|---|
| M0 — Stabilize native host | Actual Catalina compile/launch, verified progress persistence/export/import, no browser fallback, native logs | Build and run on owner's Mac; record tested OS, architecture, SDK, acceptance outcomes |
| M1 — Architecture and test foundation | Separate game registry, seeded RNG, pure question/result logic, i18n dictionary, session state machine, data schema and migration | 36 games retained, baseline tests pass, deterministic independent generator assertions and old backup restore |
| M2 — Core mechanics and UX | Fix duplicates; real timed speed games; memory timers with accessibility modes; full valid Sudoku; clear feedback and level behavior | All games have documented rules and level effects; correct/wrong/timeout/cancel/retry tested, no timer or double-submit bugs |
| M3 — Content expansion | Versioned offline content packs, metadata, provenance, distractor validation; add diverse math and logic formats | Schema, deduplication, human review and validation pass; documented counts by language/category/level |
| M4 — Personal training & analytics | Goal-aware workout, focus on weaker skills, history filters/trends, streaks, backup migration | Transparent scoring; progress reloads across launches; daily/session behavior verified |
| M5 — Distribution | Accessible keyboard/touch UI, real browser QA, native release builds, signed/notarized distribution if desired, optional offline-first PWA | Checklist in QUALITY.md passes; owner approves license, publishing and release |

## Content expansion targets

Do not fabricate data simply to reach these targets. Build and validate smaller reviewed batches first (e.g. 100–250 items per bank per language, then grow). Allow the owner to revise the targets.

| Content | Baseline | Proposed target |
|---|---:|---:|
| English vocabulary | 302 | 5,000 |
| Arabic vocabulary | 254 | 5,000 |
| Associations, total | 104 | 2,000 |
| Synonym/antonym triples, total | 80 | 2,000 |
| Analogies, total | 18 | 1,000 |
| Logic deduction templates | 1 basic pattern | 50 |
| Numeric pattern types | 5 | 30 |
| Visual symbols | 16 | 100 |
| Memory objects | 30 | 300 |
| Sudoku | Single-blank 4x4 | Full 4x4, 6x6, 9x9 with checked unique solutions |

Version each content pack. Proposed schema fields: stable item_id, game_id, language, level, prompt, answer, distractors, explanation, category/tags, source/provenance, license or original-author status, review_status, schema_version. Keep semantic answer variants and avoid ambiguous questions. Review Arabic diacritics, morphology and RTL explicitly. Separate authored items from generated combinations in metrics.

## Suggested priorities
Spend first work sessions on compatibility, architecture and independent answer validation. Enrich language and logic before creating more games. Do not claim health, IQ or general cognition improvements. PWA distribution is optional; preserve serverless Mac/browser mode in every phase.
