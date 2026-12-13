---
name: dev-workflow
description: >-
  Standardized end-to-end 5-phase engineering workflow (Requirements -> Design ->
  Development -> Testing -> Review & Documentation Sync) for any software repository.
  Use this skill whenever developing a new feature, modifying specifications,
  refactoring architecture, or fixing bugs to ensure zero documentation drift and
  strict quality compliance.
license: MIT
---

# Development Workflow Skill

This skill defines a standard 5-phase engineering workflow (**Requirements → Design → Development → Testing → Review & Documentation Sync**) applicable to any software repository.

Follow these phases in order when implementing features, enhancements, bug fixes, or architectural changes so that code quality, test coverage, and documentation (`docs/`, design specs, `README.md`, etc.) always remain in sync.

---

## Phase 1: Requirements (要件定義)

Before writing code, clarify the scope, user value, project context, and constraints.

1. **Inspect Repository Rules & Context**:
   - Read existing project guidelines and entrypoints if present (e.g., `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `README.md`, `docs/`).
   - Understand the tech stack, package manager, build/test tooling, and existing conventions.
2. **Clarify Purpose & User Experience**:
   - Identify **Why** the change is needed and **What** user or system scenario it solves.
   - If any requirement or edge case is ambiguous (e.g., default behavior, API contract, error handling, compatibility), ask the user for clarification before proceeding.
3. **Define Functional Scope & Impact Surfaces**:
   - **Public Interfaces**: Does this introduce or change APIs, CLI flags/commands, UI components, or syntax/directives?
   - **Configuration & Data**: Does it add or modify settings, environment variables, config files, or data/DB schemas?
   - **Output & Integration Surfaces**: How should this behave across all consumers (e.g., UI views, CLI output, exports, API responses, background jobs)?
4. **Verify Non-Functional Principles**:
   - **Backward Compatibility**: Avoid breaking existing behavior unless explicitly planned and documented.
   - **Security & Privacy**: Protect secrets, validate untrusted inputs, and avoid unintended network calls or telemetry.
   - **Performance & Reliability**: Watch for hot-path regressions, unbounded memory/resource usage, and failure modes.

---

## Phase 2: Design (設計 & ドキュメント影響特定)

Design the module structure and explicitly identify which design documents and README sections must be updated.

1. **Architecture & Module Boundaries**:
   - Keep entrypoints thin (e.g., `main.*`, CLI bootstrap, router registration) and delegate domain logic to focused modules.
   - Respect the repository's existing directory structure and naming conventions; keep files cohesive and single-responsibility.
   - Reuse existing utilities, types, and patterns instead of duplicating logic.
2. **Identify Documentation Impact (Mandatory Planning)**:
   Inspect what documentation files exist in the repository and use the **Documentation Impact Matrix** in [resources/checklists.md](./resources/checklists.md) to identify every document requiring updates:
   - Specification / requirements docs (e.g., `docs/design/specification.md`, `docs/spec*.md`)
   - Architecture / ADR docs (e.g., `docs/design/architecture.md`, `docs/adr/*.md`)
   - UI/UX or API reference docs (e.g., `docs/design/ui-ux.md`, `docs/api.md`, OpenAPI specs)
   - `README.md` and localized READMEs (e.g., `README_ja.md`)
   - Examples, sample configs, or `CHANGELOG.md`
3. **Align on Design (For Complex Tasks)**:
   - For non-trivial features, multi-file refactors, or breaking changes, briefly present the proposed design and affected files to the user before implementation.

---

## Phase 3: Development (開発・実装)

Implement the changes in strict compliance with the repository's coding conventions and engineering best practices.

1. **Branch Hygiene**:
   - Check the current branch (`git branch --show-current`). Work on a dedicated feature/fix branch off the repository's default/integration branch (`main`, `master`, or `develop`) unless instructed otherwise.
2. **Repository Conventions & Code Quality (Mandatory)**:
   - **Follow Repo Rules**: Strictly adhere to `AGENTS.md`, `CLAUDE.md`, `.editorconfig`, and linter/formatter configs (ESLint, Ruff, Prettier, Clippy, etc.).
   - **Modular Organization**: Keep entrypoints minimal and split responsibilities into focused, readable functions and modules with shallow nesting.
   - **No Build Artifacts or Secrets in Git**: Never stage or commit build outputs (`dist/`, `build/`, `node_modules/`, compiled binaries) or credentials (`.env`, API keys, tokens).
   - **Type Safety & Explicit Error Handling**:
     - Use strict typing where the language supports it (e.g., TypeScript `strict: true`, Python type hints, Go explicit error returns); avoid `any` or silent exception swallowing.
     - Handle async errors cleanly (no unhandled floating promises or ignored error returns).
   - **Safe Lifecycle & Resource Management**:
     - Clean up event listeners, timers, observers, file handles, DB connections, and child processes on teardown/shutdown.
     - Keep startup/initialization lightweight; defer heavy work until needed.
   - **UI / CLI / UX Consistency**:
     - Match the repository's existing copy style, naming conventions, accessibility patterns, and CSS/styling rules (avoid style leakage or fragile overrides like `!important`).
   - **Security Hygiene**:
     - Never introduce unsafe dynamic code execution (`eval`, `new Function`, unsanitized shell interpolation, raw HTML injection).
     - Validate and sanitize external inputs at system boundaries.
   - **Cross-Surface Parity**:
     - When updating shared behavior, keep all affected surfaces (UI, CLI, API, exports, config defaults) consistent.

---

## Phase 4: Testing (テスト & 品質ゲート)

Verify the implementation with automated tests and static analysis.

1. **Write / Update Automated Tests**:
   - Add or update unit, integration, and regression tests covering happy paths, edge cases, and error paths following the repository's test structure.
   - Do not weaken or skip assertions to make tests pass.
2. **Run All Repository Quality Gates**:
   Detect the repository's configured checks (from `package.json`, `Makefile`, `pyproject.toml`, `go.mod`, `Cargo.toml`, CI workflows, etc.) and run the full relevant verification suite:
   - **Tests**: e.g., `npm test`, `pytest`, `go test ./...`, `cargo test`
   - **Lint & Format**: e.g., `npm run lint`, `ruff check .`, `golangci-lint run`, `cargo clippy`
   - **Typecheck & Build**: e.g., `npm run build`, `tsc --noEmit`, `mypy .`, `go build ./...`
   - Resolve all errors and warnings before moving to Phase 5.

---

## Phase 5: Review & Documentation Sync (レビュー・ドキュメント反映)

Perform a thorough self-review and synchronize all documentation before concluding the task.

1. **Update Documentation & Design Docs (Mandatory Gate)**:
   Update all applicable documents identified in Phase 2 using the checklist in [resources/checklists.md](./resources/checklists.md) (update only documents that exist and apply; do not create unrequested extra doc files):
   - [ ] Specification / design documents updated (if specs, commands, config, or APIs changed)
   - [ ] Architecture documents updated (if modules, dependencies, or data flows changed)
   - [ ] UI/UX or API docs updated (if UI, shortcuts, endpoints, or styles changed)
   - [ ] `README.md` (and localized READMEs such as `README_ja.md` if present) updated in parity
   - [ ] Examples / sample files / `CHANGELOG.md` updated (if applicable)
2. **Code & Git Self-Review**:
   - Run `git status` and `git diff` to inspect all modified and untracked files.
   - Ensure build artifacts, temporary files, debug logs, and secrets are **not** left dirty or staged for commit.
   - Verify all items in the **Self-Review Checklist** in [resources/checklists.md](./resources/checklists.md).
3. **Report & Next Steps**:
   - Present a clear summary of changes (Code, Tests with exact observed results, and Documentation updated) to the user.
   - When the user is ready to open a Pull Request, suggest or invoke the `create-pr-body` skill to draft the PR title and description.
