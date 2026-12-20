---
status: accepted
---

# Jekyll with explicit plugins instead of the github-pages gem

Ruby 4 could not be installed with the `github-pages` gem. It pins `commonmarker` 0.23.x, which declares `required_ruby_version < 4.0`, so Bundler fell back to re-resolving the whole tree to ancient versions and failed to compile `posix-spawn` and `yajl-ruby`. The site is built and deployed by GitHub Actions, not by GitHub's own Pages builder, so the gem's job of mirroring the hosted environment is not needed.

## Decision

1. **Depend on Jekyll 3.10 and the plugins the site uses** (`jekyll-paginate`, `jekyll-redirect-from`, `jekyll-sitemap`, `jemoji`, plus `kramdown-parser-gfm`) rather than the `github-pages` metagem.
2. **Set `future: true` explicitly.** The metagem enabled it by default, so posts dated later today still publish on the next build.
3. **Verify by output.** A full build with the old and new Gemfiles produces byte-identical files apart from feed timestamps and the search cache-buster.
4. **Move to Ruby 4.0.10** in `mise.toml`.

## Consequences

- Ruby majors are no longer blocked by the `github-pages` pins; Renovate can propose them.
- Unused metagem dependencies (themes, `jekyll-github-metadata`, `jekyll-commonmark-ghpages` and others) leave `Gemfile.lock`.
