# Architectural decisions

## ADR-001: Shared offline frontend
Keep one HTML5 frontend bundled into a single distributable file. Native host consumes the same content. No runtime server or cloud dependency. Source was split losslessly into HTML template, CSS, app code, and bank fragment. Further modularization should be staged and tested.

## ADR-002: Native macOS host
Use Objective-C AppKit/WebKit with the system WebKit engine and native save/open dialogs. The existing installer compiles locally via Apple's compiler, ad-hoc signs, and installs into the user's Applications folder. It does not launch an external browser. Compilation and physical-device QA are still pending.

## ADR-003: Preserve user records
Maintain game IDs 0–35, the storage key mindgym-desktop-plus-v1 and native JSON bridge/window.__mgDesktopState/window.__mgRestore through tested migrations. Browser and native storage are separate; export/import is explicit.

## ADR-004: Honest training metrics
Scores represent game performance, not a clinical intelligence measure. Report authored question counts separately from theoretical generated combinations.

## ADR-005: Release control
No public repository or license selected by default. Owner approves visibility/license and release, signing and dependencies. Generated files and personal backups must not be committed.
