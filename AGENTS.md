# MindGym development instructions

Read README.md, docs/ROADMAP.md, docs/QUALITY.md, docs/PROGRESS.md and docs/DECISIONS.md before implementing. Follow the current milestone; don't jump to a full rewrite.

## Product contract
- Preserve the 36 original game identities, their six categories, bilingual UI/RTL, adaptive levels, round settings, local progress, daily workouts, export/import and offline behavior.
- Preserve the existing storage key and native progress bridge until a tested migration is provided. Preserve existing user data and game ID mapping.
- Native macOS edition must launch in its own AppKit/WebKit window. No external browser fallback. Browser edition must still run from a local single-file HTML without server.
- Support macOS 10.15 as a target until the owner explicitly approves a newer baseline. Verify on target hardware; a recent GitHub macOS runner is only a compilation check.
- No runtime network, paid API, cloud storage, trackers or new dependencies without explicit user approval.
- Describe scores as game performance only; no IQ, medical or unsupported cognitive-benefit claims.
- Original or appropriately licensed content only. Track provenance, language review and testability. Don't generate thousands of low-quality records merely to reach a count.
- Keep the UI clean, accessible and easy to navigate; prioritize repair of existing mechanics over new games.

## Engineering workflow
1. Inspect source and run `npm test` before changes. Record actual baseline; don't pretend tests passed.
2. Make one focused task/branch at a time. Provide a plan and acceptance criteria before major migrations.
3. Add tests for success, error, repeated submissions, cancellation, and boundaries. Validate answers independently from the generator. Use reproducible seeds for new procedural tests.
4. Run the relevant tests and `npm test` after changes. For native changes also compile on macOS where possible. Report any unavailable tools and what remains unverified.
5. Update docs/PROGRESS.md with changed files, commands, observed results and remaining work; record important tradeoffs in docs/DECISIONS.md.
6. Do not modify generated dist files directly or commit personal progress/backups, secrets, tool caches or generated build output.
7. Do not push, publish, change visibility, add licenses, release, install software, or make destructive changes without the owner's explicit authorization. Review `git diff` and present a proposed commit.

## Commands
- `npm run build`: generate dist/MindGym.html from source.
- `npm test`: build, run mocked gameplay, verify package contracts.
- `npm run package:mac`: prepare native installer directory.
- `npm run install:mac`: build and install native app on the local Mac (ask before using).
- `bash -n "native/macos/Install MindGym.command"`: shell syntax check.

Do not weaken tests, delete existing games or disable functionality just to get a passing result.
