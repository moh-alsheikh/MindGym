# MindGym Plus

An original, offline-first brain-training app with 36 games, six cognitive categories, Arabic and English, eight levels, customizable sessions, local progress and backup/restore. It has a standalone browser build and a native macOS AppKit/WebKit host. In-game accuracy is not an IQ measurement, medical assessment, or evidence of broad cognitive improvement.

This repository is the development handoff of version 4.1. The native host source and gameplay are from the existing installer. The build separates the HTML template, styling, app logic and content banks, then bundles them into the same self-contained HTML. There are no npm runtime dependencies.

<div dir="rtl">

## نظرة عامة

تطبيق MindGym Plus هو تطبيق أصلي ثنائي اللغة (العربية والإنجليزية) لألعاب تدريب الذهن، يعمل دون اتصال بالإنترنت كملف HTML5 واحد أو كتطبيق أصلي على نظام macOS.

يضم التطبيق 36 لعبة ضمن ست فئات: الذاكرة والانتباه والمنطق والسرعة والرياضيات واللغة، مع ثمانية مستويات صعوبة متكيفة وتمارين يومية، وحفظ التقدم محليًا مع إمكانية النسخ الاحتياطي والاستعادة، ودعم اتجاه الكتابة من اليمين إلى اليسار. وتعبّر النتائج عن الأداء داخل الألعاب فقط، وليست قياسًا لمعدل الذكاء أو تقييمًا طبيًا.

</div>

## Quick start

Requirements for development: Git and Node.js 18+ (use a supported Node version compatible with your macOS; check your existing installation). Native macOS installation additionally requires Apple Command Line Tools and a macOS SDK. The minimum target is macOS 10.15 Catalina, not yet verified on a real Catalina machine.

```bash
node --version
npm --version
git --version
npm test
npm run build
```

Open the local offline HTML directly (no server required):

```bash
open dist/MindGym.html
```

Build and install the dedicated native app on macOS:

```bash
xcode-select -p
npm run install:mac
```

If the Apple command-line compiler is missing, run `xcode-select --install` and complete the Apple installation before trying again. `npm run install:mac` compiles the native executable locally and installs to `~/Applications/MindGym Plus.app`. It does not open an external browser. After installation, launch from Finder/Dock. The installer preserves an existing app with a timestamped name. It uses local ad-hoc signing, not notarization. No sudo, server, npm dependency installation or runtime account is required.

To prepare the installer without running it:

```bash
npm run package:mac
```

The installer folder is `dist/MindGym Mac Installer/`. The source and compiled HTML are included in it.

## Repository layout

| Path | Purpose |
|---|---|
| `src/index.template.html` | HTML shell; build markers for styles and script |
| `src/styles.css` | UI styling, responsive layout |
| `src/app.js` | Existing game engine, generators, UI, persistence, i18n |
| `src/content/banks.js` | Existing vocabulary, pairs, associations, groups, symbols, objects |
| `native/macos/` | Objective-C AppKit/WebKit host, metadata, icon and installer |
| `scripts/` | Zero-dependency build and package scripts |
| `tests/` | Mock-DOM gameplay regression suite and bundle checks |
| `docs/` | Roadmap, current inventory, quality plan, decisions and progress |
| `AGENTS.md` | Codex task and repository rules |
| `CLAUDE.md` | Claude Code task and repository rules |
| `.github/workflows/ci.yml` | Automated game smoke tests and macOS native compilation on GitHub |
| `dist/` | Generated output, not committed |

Always change the source files, not the generated HTML in dist. The banks file is a JavaScript fragment injected within the original engine's closure at build time; it is not yet an ES module. See the roadmap for a staged modularization plan.

## Starting with a coding agent

From the repository root, choose one:
```bash
codex
# OR:
claude
```
Paste the prompt from `docs/START_AGENT.md`. Use one agent at a time or separate Git branches. Review each diff and run tests before merging. Commit a baseline first.

## Data and safety

Browser progress stays in browser local storage, with browser support varying for local files. The native host stores progress at `~/Library/Application Support/MindGym Plus/progress.json`. Export browser records and restore them in the native app to transfer. Never commit personal progress, exported backups, credentials, prompts containing private material, or signing secrets.

Do not add external assets or network dependencies to the game runtime. Use original/permissioned content; verify provenance and language quality before expanding the dataset. No license is selected yet: the owner should decide before publishing publicly.

## Tests and limitations

The baseline mock-DOM suite exercised 576 sessions and 2,880 rounds (all 36 games × 2 languages × 8 levels × 5 rounds). It also exercises daily workout, data serialization/filtering, and navigation. It does NOT establish correctness of every randomly generated answer or real browser/macOS behavior. The CI workflow is configured but has not run on GitHub in this environment. The native host is not yet compiled or tested on an actual Mac.

Read `docs/QUALITY.md` for required release acceptance checks.
