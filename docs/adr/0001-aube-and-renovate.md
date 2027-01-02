---
status: accepted
---

# aube for Node packages and Renovate for dependency updates

This repository mixes Ruby (Jekyll and the `github-pages` gem), Node tooling (CSS and JavaScript minification, image conversion, Lighthouse CI) and a few Python packages. Node packages were managed with pnpm and updated by Dependabot, which left lockfile regeneration to chance, installed unfrozen in CI, and ran a different toolchain from the rest of the johnsyweb repositories.

## Decision

1. **mise** pins Ruby, Node, Python and aube in `mise.toml`, and exposes `ci-install`, `cibuild`, `update` and `update-deps` tasks that match the fleet.
2. **aube** replaces pnpm. `aube-lock.yaml` is tracked and CI installs with `aube ci` (frozen). `aube-workspace.yaml` sets `paranoid: true` and a seven-day `minimumReleaseAge` (10080 minutes), aligned with Renovate. Temporary pins, `minimumReleaseAgeExclude` entries and security overrides carry a removal marker, and glyptodont (`./script/todos`) fails CI once that marker is older than the cooling window. No dependency build scripts are approved, so `allowBuilds` is empty.
3. **Renovate** (hosted Mend app) owns bundler, GitHub Actions, npm, mise and pip updates through [johnsyweb/renovate-config](https://github.com/johnsyweb/renovate-config). Dependabot configuration and its auto-merge workflow are removed; GitHub's own security alerts are unaffected.
4. **aube-lock workflow** runs on `renovate/**` pushes, regenerates `aube-lock.yaml`, runs `./script/cibuild`, and publishes `renovate-verify` on the final commit, with no GitHub App. After a lockfile commit it approves the pull request runs waiting on that commit, so the real required checks run there. A `workflow_dispatch` run isn't linked to the pull request, so it can't satisfy them. It never publishes copies of those checks: a copy can pass before the real CI has finished.
5. **`renovate-verify` on other pull requests** is a CI job that passes once `test`, `validate-html` and `validate-seo` are green, so the fleet ruleset does not block ordinary PRs.
6. **`script/cibuild` is the fast core**: frozen install, Ruby and Node unit tests, and a production build without image optimisation. Link checking and Lighthouse stay advisory.
7. **Playwright's Chromium download** is part of the `capture` script rather than `postinstall`, because only that script needs it.
8. **Python packages** are pinned in `requirements.txt` so Renovate can update them.
9. **Fleet membership and the merge-gate ruleset** live in [johnsyweb/github-infra](https://github.com/johnsyweb/github-infra) (`renovate/repos.yaml` and `renovate/rulesets.yaml`).

## Consequences

- Required checks on `main` become `renovate-verify`, `test`, `validate-html` and `validate-seo`.
- The bot jobs that push to `main` (`build-search-index` and `refresh-readme`) need a write deploy key to bypass the ruleset, and manual changes go through pull requests.
- Bundler updates are made by Renovate directly; `aube-lock` still runs `cibuild` on them so they are verified before automerge.
