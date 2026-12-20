---
status: accepted
---

# hk for git hooks

Hooks lived in `.githooks/` and were enabled by hand with `git config core.hooksPath`, so a fresh clone had none. They covered only post dates and ISBNs on commit and a build on push, with a vnu step that skipped silently when Docker was not running. Nothing enforced linting, formatting or Conventional Commits locally.

## Decision

1. **hk** (pinned in `mise.toml`, configured in `hk.pkl`) replaces `.githooks/`. `mise run setup` runs `hk install --mise`, so hooks exist after setup and run with the pinned toolchain.
2. **pre-commit** checks only staged files: UTC post dates, book-review ISBNs, RuboCop, ESLint and Prettier.
3. **commit-msg** runs commitlint with `@commitlint/config-conventional`. There is no CI job for it, because Renovate already writes `chore(deps): ...` messages and a required check would add a merge-blocking surface that nothing needs.
4. **pre-push** runs the Ruby and Node unit tests and the indexability audit, which builds the site. The full suites run here rather than on commit so that frequent post commits stay fast.
5. **vnu is dropped from the hooks**. A check that skips without Docker is not a gate, and CI's `validate-html` job covers it.
6. **Prettier is scoped** to scripts, asset sources, data, workflows and docs. Jekyll pages, Liquid, posts, generated files and the script-managed `README.md` are ignored.
7. **RuboCop** excludes `_site` and vendored code and keeps existing offences in `.rubocop_todo.yml`, so new code is held to the rules without a repository-wide rewrite.

## Consequences

- Contributors run `mise run setup` once per clone.
- `aube` and Ruby tooling must be on `PATH` through mise for the hooks to run, which `HK_MISE=1` arranges.
- The vnu check can no longer be run by the hook; run it through CI or Docker by hand.
