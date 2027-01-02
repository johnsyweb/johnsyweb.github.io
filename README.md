# johnsyweb.github.io

A complete waste of cyberspace.

## Development

### Toolchain (mise)

This project uses [mise](https://mise.jdx.dev) for Ruby, Node, and [aube](https://aube.jdx.dev) (the Node package manager; there is no pnpm or npm). Do not rely on system Ruby or Bundler.

1. Install mise: <https://mise.jdx.dev>
2. In this repo run: `mise run setup` (installs dependencies and git hooks; `mise run bootstrap` installs dependencies only)
3. Start local development with: `mise run server`
4. Use `mise exec -- rake …` for ad hoc tasks (or ensure your shell has `mise activate` so `rake` and `aube` come from mise).

All Rake tasks run subshell commands (bundle, jekyll, aube, node, ruby) via `mise exec`, so builds and tests use the versions in `mise.toml`.

`mise run server` runs four processes:

- **Initial image conversion**: Generates missing WebP assets before Jekyll starts
- **CSS watcher**: Automatically minifies CSS files when they change
- **JS watcher**: Automatically minifies JavaScript files when they change
- **Image watcher**: Regenerates WebP assets when `.jpg`, `.jpeg`, or `.png` files change
- **Jekyll server**: Serves the site with live reload on http://localhost:4000

```bash
mise run server
```

All file changes are detected automatically, and your browser will refresh when Jekyll content changes.

### Testing

The full test suite is `rake test` (build, HTML/feed validation, Lighthouse style checks). On GitHub Actions, Nu Html Checker (`vnu`) runs on the built site and the workflow fails if it reports errors. Run tests with mise so Ruby and Node match the project:

```bash
mise exec -- rake test
```

Ruby helpers under `scripts/lib/` have Minitest unit tests (run as part of `rake test`):

```bash
mise exec -- rake test_ruby
```

Node helpers under `scripts/lib/` have unit tests:

```bash
mise exec -- aube run test:scripts
```

After a Jekyll build, you can run the SEO audit locally (same checks as the `validate-seo` CI job):

```bash
mise exec -- bundle exec jekyll build
node scripts/seo-audit.mjs
```

Duplicate `<meta name="description">` values are reported across **blog posts and pages** under the audited paths. Each cluster lists every URL so you can add a unique `description` in front matter. Tune behaviour with environment variables: `SEO_DESC_DUP_SEVERITY` (`error` or `warn`, default `error`), `SEO_DESC_DUP_INCLUDE_POSTS` (set to `0` to skip posts in duplicate detection), `SEO_DESC_DUP_MAX_PAGES` (default `1`: fail or warn when _more than_ this many URLs share one description — so two URLs with the same meta string is a hit). CI currently sets `SEO_DESC_DUP_SEVERITY=warn` until duplicates are worked through.

### Book reviews

Book reviews use `layout: review` and `categories: [books]`. They render
bibliographic chrome (cover, rating, notable quotable, where-to-get links) via
`_includes/book-review.html`, and are listed at [`/books/`](https://www.johnsy.com/books/).
Start from `config/review-front-matter-template.yml`.

Require `book_title`, `book_author`, and a valid **ISBN-13** in `isbn13`
(13 digits, `978`/`979`, correct check digit; hyphens allowed). The page `title` is always derived as
`Book review: {book_title} by {book_author}`
(`_plugins/book_review_defaults.rb`); omit `title` from front matter.
`og_image` defaults to `cover` when omitted. Optional `isbn_audio` uses the same ISBN
rules for Libro.fm. Where-to-get links are generated in order: Author
(`author_url`) → Booko → Libro.fm → Bookshop.org → optional `buy_links`
(e.g. indie) → Library (WorldCat). Pre-commit runs
`scripts/validate_book_reviews.rb` on staged posts.

### Blog post timestamps

Post `date` (and non-empty `updated_at`) values must be UTC with an explicit
`+0000` offset, matching `timezone: Etc/UTC` in `_config.yml`:

```yaml
date: '2026-11-14 09:45:00 +0000'
```

Generate a stamp with `date -u '+%Y-%m-%d %H:%M:%S +0000'`, or use
`mise exec -- rake "write[Post title]"` which writes UTC automatically.

### Search indexing

Pages that should not appear in Google are kept out of `sitemap.xml`:

- Archive pages beyond the first (`/blog/page2/` onwards) are `noindex,follow`
  and are excluded from the sitemap (`_plugins/paginated_archive_sitemap.rb`).
- Posts under about 100 words (and anything else not worth indexing) carry
  `noindex: true` and `sitemap: false` in their front matter. Add both to a
  new short post by hand; the indexability check below catches a mismatch.
- `redirect_from` stubs are `noindex`. Link to a post's current URL, never to a
  redirecting one, and avoid `+`, `$` and spaces in post slugs.

`scripts/validate_indexability.rb` (part of `rake test` and the CI SEO job)
fails when the built site lists a `noindex` page or redirect stub in the
sitemap, or when a page links to a redirect stub.

### Site chrome for other sites

The header, main navigation and footer are rendered by `_includes/site-header.html`,
`_includes/site-nav.html` and `_includes/site-footer.html`, and published as
page-agnostic fragments for microsites under `www.johnsy.com` to fetch when they
deploy:

- `https://www.johnsy.com/chrome/v1/header.html`: the site title and tagline
- `https://www.johnsy.com/chrome/v1/nav.html`: the main navigation, with no page marked current
- `https://www.johnsy.com/chrome/v1/footer.html`: the footer

Links are absolute, and breadcrumbs, the `<head>` and the content stay with each
microsite. The fragments are served as HTML but are not documents, so CI leaves
them out of HTML validation and `robots.txt` asks crawlers to skip them. Other
sites' deploys depend on them, so `scripts/validate_chrome_contract.rb` (part of
`rake test` and the CI SEO job) fails the build if one goes missing or empty,
loses what microsites rely on, links to a navigation item that is not there, or
stops using absolute links. Make a breaking change under a new version path
(`/chrome/v2/`), and keep `v1` until the microsites have moved.

After publishing a post, open Google Search Console, inspect the new URL and
choose **Request indexing** (about 10 requests a day are allowed). Google does
not support IndexNow, so new posts can otherwise sit undiscovered for weeks.
The home page lists the six latest posts, and `/blog/archive/` lists every
indexable post by year, so crawlers have a direct link to each one.

### Dependency updates

Node packages are managed with [aube](https://aube.jdx.dev) (`aube-lock.yaml`, with paranoid settings and a seven-day cooling period in `aube-workspace.yaml`). Python packages are pinned in `requirements.txt` and Ruby gems in `Gemfile.lock`.

[Renovate](https://docs.renovatebot.com/) opens the update pull requests using the shared [johnsyweb/renovate-config](https://github.com/johnsyweb/renovate-config) preset, and this repository is listed in [johnsyweb/github-infra](https://github.com/johnsyweb/github-infra). On Renovate branches the `aube-lock` workflow regenerates `aube-lock.yaml`, runs `./script/cibuild` and publishes the `renovate-verify` check. Pull requests from anywhere else get `renovate-verify` from the CI workflow once the required jobs pass. See [ADR 0001](docs/adr/0001-aube-and-renovate.md).

`main` is protected by the `require-ci-clean-build` ruleset from [johnsyweb/github-infra](https://github.com/johnsyweb/github-infra): changes go through pull requests, and `renovate-verify`, `test`, `validate-html` and `validate-seo` must pass before merging. The `build-search-index` and `refresh-readme` jobs commit to `main` with the write deploy key `ci-push` (Actions secret `CI_DEPLOY_KEY`), the only identity that can bypass the ruleset. Keep it as the only write deploy key, because every write key inherits the bypass.

Useful tasks:

```bash
mise run cibuild      # the merge-gate checks: install, unit tests, production build
mise run update       # refresh tools and dependencies after git pull
mise run update-deps  # show outdated Node packages and bump within package.json ranges
mise run todos        # fail when a TODO is more than 7 days old (needs Docker and full git history)
```

### Git hooks

Hooks are managed with [hk](https://hk.jdx.dev) (`hk.pkl`). `mise run setup` installs the toolchain and dependencies and registers the hooks; run it once per clone. It also removes the old `core.hooksPath` setting if it still points at `.githooks`.

| Hook         | Checks                                                                                                                                               |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| `pre-commit` | Staged posts for UTC (`+0000`) timestamps and valid book-review ISBN-13s; RuboCop on staged Ruby; ESLint on staged scripts; Prettier on staged files |
| `commit-msg` | [Conventional Commits](https://www.conventionalcommits.org/) via commitlint                                                                          |
| `pre-push`   | Ruby and Node unit tests, then the indexability audit (which builds the site)                                                                        |

HTML validation with `vnu` runs in CI only (`validate-html`). Prettier ignores Jekyll pages, Liquid includes and layouts, posts, generated files and the script-managed `README.md`; see `.prettierignore`. RuboCop records existing offences in `.rubocop_todo.yml` so only new ones fail; remove entries as the code is cleaned up. Format everything Prettier covers with `mise exec -- aube run format`.

### Syndication

The blog exposes **RSS 2.0** at **`/rss.xml`** (canonical) and **`/feed.xml`** (same feed for existing subscribers), and **Atom** at `/atom.xml` (production: `https://www.johnsy.com/rss.xml`, `https://www.johnsy.com/feed.xml`, `https://www.johnsy.com/atom.xml`). Main feed titles use `_config.yml` **`feed_title`** (the site **`name`** stays the domain for header branding). The full test run validates these feeds (and the career break feeds) after a Jekyll build.

## Microsites Showcase

The homepage features a showcase of microsites, similar to the parkrun utilities page. Microsites are configured in `_data/microsites.yml` and displayed as compact rows using the `utility-row.html` include (the parkrun utilities page uses `utility-card.html`).

### Adding a New Microsite

1. Open `_data/microsites.yml`
2. Add a new entry under the `microsites:` array with the following structure:

```yaml
- id: unique-id
  title: Display Name
  url: https://www.johnsy.com/path/
  image: https://www.johnsy.com/path/og-image.png
  image_alt: 'Alt text for the preview image'
  description: 'Brief description of what the microsite does'
  purpose: 'One-line purpose statement'
  features:
    - Feature one
    - Feature two
    - Feature three
  seo:
    keywords: 'comma, separated, keywords'
    schema_type: 'WebApplication' # or "SoftwareApplication"
    audience: 'Target audience description'
```

3. The microsite will automatically appear on the homepage
4. If the microsite URL is under `www.johnsy.com` and ends with `/`, its sitemap will be automatically included in `sitemap-index.xml`

### Setting Up URL Redirects

To create a redirect from one URL to another (e.g., `/qrty/` → `/QRTY/`):

1. Create a directory with the redirect source path (e.g., `qrty/`)
2. Add an `index.html` file with front matter:

```yaml
---
redirect_to: https://www.johnsy.com/QRTY/
permalink: /qrty/
---
```

The `jekyll-redirect-from` plugin will generate a 301 redirect.

## Search

This site uses [Pagefind](https://pagefind.app/) for client-side search. After adding or updating content, regenerate the search index before committing:

```bash
./scripts/update_search.sh
```

The script builds the site, runs Pagefind, and refreshes the assets in `assets/pagefind/`. If you are using a custom Ruby version manager, ensure the environment can run `bundle exec jekyll build` first.

<!-- BEGIN TOC -->

## Website Sections

- [About](https://www.johnsy.com/about/)
- [Blog](https://www.johnsy.com/blog/)
- [Contact](https://www.johnsy.com/contact/)

## Recent Blog Posts

- 2026-12-12: [Data you never kept can't be stolen](https://www.johnsy.com/blog/2026/12/12/data-you-never-kept-cant-be-stolen/)
- 2026-11-28: [Grow the connections: parkrun APAC Ambassador Conference 2026](https://www.johnsy.com/blog/2026/11/28/grow-the-connections-parkrun-apac-ambassador-conference-2026/)
- 2026-11-15: [Book review: Theo of Golden by Allen Levi](https://www.johnsy.com/blog/2026/11/15/theo-of-golden/)
- 2026-11-14: [Run for Your Lives](https://www.johnsy.com/blog/2026/11/14/run-for-your-lives/)
- 2026-11-07: [Kane's Bridge and a p-index of 12](https://www.johnsy.com/blog/2026/11/07/kanes-bridge-and-a-p-index-of-12/)
- 2026-10-18: [noreply@ considered harmful](https://www.johnsy.com/blog/2026/10/18/noreply-considered-harmful/)
- 2026-09-06: [Nine weeks back](https://www.johnsy.com/blog/2026/09/06/nine-weeks-back/)
- 2026-08-15: [Kirkdale Reserve parkrun event #220](https://www.johnsy.com/blog/2026/08/15/kirkdale-reserve-parkrun-event-#220/)
- 2026-07-14: [Foretoken when replacement finish tokens fail](https://www.johnsy.com/blog/2026/07/14/foretoken-when-replacement-tokens-fail/)
- 2026-07-13: [The Ultimate Principle of Simplicity](https://www.johnsy.com/blog/2026/07/13/the-ultimate-principle-of-simplicity/)

<!-- END TOC -->

## Dependency audit

Dependencies are audited on every pull request and push to `main`, and weekly by the [`aube-audit`](.github/workflows/aube-audit.yml) workflow.

When a security fix is too new for `minimumReleaseAge`, add that release to `minimumReleaseAgeExclude` in [`aube-workspace.yaml`](aube-workspace.yaml) and mark temporary overrides with a `TODO`. The same marker belongs on any other temporary pin, such as holding a mise tool below a release the current toolchain cannot install, or pinning a gem to a commit that builds on the current Ruby. [glyptodont](https://github.com/johnsyweb/glyptodont) fails CI and `mise run cibuild` once a TODO is more than seven days old, so those pins are removed after the blocker has cleared. Run the check with `mise run todos`, which needs Docker and the full git history. Pre-existing TODOs that are not part of that reminder are listed in [`.glyptodont.yaml`](.glyptodont.yaml).

## License

[MIT](LICENSE)
