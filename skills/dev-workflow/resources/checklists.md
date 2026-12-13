# Development Workflow Checklists & Documentation Impact Matrix

This reference provides detailed checklists for Phase 2 (Design) and Phase 5 (Review & Documentation Sync) of the `dev-workflow` skill.

---

## 1. Documentation Impact Matrix (ドキュメント影響マトリクス)

Whenever you make a change in a repository, inspect which documentation files exist in that repository and check the corresponding rows below to identify all documents that **MUST** be updated before finishing the task:

| Change Category (変更種別) | Spec / Feature Docs | Architecture / ADRs | UI / API Docs | `README.md` & Localized READMEs | Examples / `CHANGELOG.md` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **New / Modified Feature, CLI Flag, API, or Syntax** | **YES** | - | **YES** (if API/CLI) | **YES** (Features, Usage) | **YES** (Optional demo/entry) |
| **New / Modified Config, Env Var, or Setting** | **YES** | - | - | **YES** (Configuration / Usage) | **YES** (`.env.example` etc.) |
| **New / Modified File, Module Split, or Dependency** | - | **YES** | - | - | - |
| **New / Modified Data Flow, Export, or Integration** | **YES** | **YES** | **YES** (if public) | **YES** (Features) | - |
| **New / Modified UI View, Shortcut, or Styling Token** | **YES** | **YES** (if new module) | **YES** | **YES** (Usage / Shortcuts) | - |
| **Security, Auth, Build, or Breaking Change** | **YES** | **YES** | **YES** (migration) | **YES** (if user-facing) | **YES** (Breaking notice) |

---

## 2. Documentation Discovery & Sync Guide (既存ドキュメント確認ガイド)

Before editing documentation, check what actually exists in the repository (for example via `docs/`, `README*.md`, `CHANGELOG.md`, `CONTRIBUTING.md`, `.env.example`):

1. **Sync Existing Docs Only**: Update the existing specification, architecture, API, and README files that match the change. Do not invent new top-level documentation files unless requested or established by the project.
2. **Keep Bilingual READMEs in Parity**: If the repository maintains both `README.md` and a localized file (such as `README_ja.md`), update both together so they do not drift.
3. **Verify Examples & Commands**: Confirm that any CLI commands, config keys, or code snippets documented in Markdown match the actual implemented names and flags.

---

## 3. Engineering & Coding Conventions Checklist (開発・コーディング規約チェックリスト)

During Phase 3 (Development) and Phase 5 (Review), verify compliance with the repository's rules (`AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`) and these universal engineering checks:

### A. Architecture, Typing & Build Hygiene
- [ ] **Thin Entrypoints**: Main entry files (`main.*`, CLI entry, app bootstrap) only wire lifecycle, configuration, and routing/command registration.
- [ ] **Cohesive Modules**: Logic is split into single-responsibility modules without duplicated code paths.
- [ ] **Strict Typing & Error Handling**: Compiles/type-checks cleanly; no unsafe casts (`any` where avoidable), no swallowed exceptions, and all async errors handled properly.
- [ ] **No Build Artifacts or Secrets in Git**: Never stage or commit `dist/`, `build/`, `node_modules/`, compiled binaries, `.env`, or credentials.

### B. Repository Conventions & API/Style Consistency
- [ ] **Repo Rules Followed**: Complies with `AGENTS.md` / `CLAUDE.md` / linter / formatter rules configured in the repository.
- [ ] **Consistent Naming & UX Copy**: UI labels, CLI flags, API fields, and error messages follow the project's established conventions and casing.
- [ ] **Configuration Parity**: New settings/env vars are reflected in defaults, validation/schema, persistence, and example config files (`.env.example`, etc.).

### C. Lifecycle, Resource Management & Performance
- [ ] **Listener & Handle Cleanup**: Registered event listeners, timers, observers, file handles, and network/DB connections are cleaned up on close/teardown.
- [ ] **Lightweight Initialization**: Startup paths stay fast; heavy work is deferred or lazy-loaded where appropriate.
- [ ] **Bounded Work**: Loops, retries, caches, and batch operations avoid unbounded growth or blocking hot paths.

### D. Testing & Quality Gates
- [ ] **Targeted Coverage**: New and modified behaviors have automated tests covering happy paths, edge cases, and failure modes.
- [ ] **Full Suite Passing**: Tests, linters, typecheckers, and builds pass without skipped or relaxed assertions.

### E. Security, Privacy & Cross-Surface Consistency
- [ ] **Zero Unsafe Dynamic Execution**: No `eval()`, `new Function()`, unsanitized shell interpolation, or raw HTML/SQL injection risks.
- [ ] **Boundary Validation**: External inputs, file paths, and API payloads are validated at system boundaries.
- [ ] **Privacy & Minimal Privilege**: No unintended telemetry, hidden network calls, or hardcoded secrets.
- [ ] **Cross-Surface Consistency**: Changes behave consistently across all supported outputs (UI, CLI, API, exports, config defaults).

---

## 4. Phase 5 Final Self-Review Checklist (最終レビューチェックリスト)

Before reporting completion to the user or creating a PR:

1. **Quality Gates**:
   - [ ] All unit/integration tests pass after the final edit.
   - [ ] Linter and formatter checks pass with zero errors (and no newly introduced warnings).
   - [ ] Typecheck and build succeed cleanly.
2. **Documentation Synchronization**:
   - [ ] Checked the **Documentation Impact Matrix** above against the repository's docs.
   - [ ] Updated all affected design/spec/architecture/API docs.
   - [ ] Updated `README.md` (and any localized README such as `README_ja.md`) in parity.
3. **Git Working Tree**:
   - [ ] Inspected `git status` and `git diff`.
   - [ ] Confirmed no build artifacts, temporary scratch files, or unintended edits remain in the working tree.
