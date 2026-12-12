# gabrielbmoro — personal site & GitHub profile

This repository holds two things:

1. **The personal site** — a bilingual (English / Brazilian Portuguese) multi-page site for
   Gabriel Moro, built with [Jaspr](https://jaspr.site/) in static mode, and published with
   GitHub Pages at <https://gabrielbmoro.dev/>.
2. **The GitHub profile READMEs** — `README.md` and `README_ptBr.md`, rendered on
   <https://github.com/gabrielbmoro>.

Jekyll is gone. Do not reintroduce `_config.yml`, `remote_theme`, or GitHub Pages
"deploy from a branch". The site is built with Dart and deployed from GitHub Actions.

## Stack

- Dart (SDK `^3.10.0`) + Jaspr `0.23.x`, `jaspr_router` for every localized page:
  `/`, `/sobre`, `/conteudo`, `/open-source`, `/experiencia`, `/mentoria`, and their
  `/en/...` counterparts (`/en/content` for the content page).
- Static mode: `jaspr build` pre-renders every declared page to HTML.
- `get_it` wires the three independent data sources (JSON content, Medium articles and the
  curated YouTube playlist) and the repository that composes them at startup.
- Plain CSS in `web/site.css`, self-hosted Inter + Montserrat in `web/fonts/`.
- No client-side JavaScript is shipped: the site is entirely pre-rendered, the article/video
  switch is CSS-only (`:has()` + radio inputs), the article carousels scroll with CSS snap, and
  video playback uses third-party YouTube iframes rather than site JavaScript.

## Layout

```
lib/
  main.server.dart              # composition root: repository, Document <head>, JSON-LD, <body>
  app.dart                      # Router built from the repository's pages
  domain/
    models/site_catalog.dart    # localized content + pages returned by the data source
    models/site_content.dart    # immutable content models; copy lives in assets/content
    models/site_links.dart      # canonical URLs and contact email
    site_paths.dart             # SitePaths: page-relative hrefs and canonical URLs
    repository.dart             # SiteContentRepository abstraction
  data/
    models/
      article_source.dart       # source ids/labels shared by the Medium feeds, the ArticleSource.fromUrl resolver and the article carousels
      medium_article.dart       # Medium feed/article models and fetcher typedefs
      youtube_video.dart        # YouTube playlist video model and fetcher typedefs
    json_site_content_data_source.dart # reads assets/content/*.json, resolves routes and links
    medium_article_source.dart  # Medium data source: fetches and parses the publication feeds + the author profile feed
    youtube_video_source.dart   # YouTube data source: reads the curated "Moro no CodandoTV" playlist feed
    repository_impl.dart        # loads all data sources and attaches articles/videos to the pages
  di/service_locator.dart       # GetIt registrations (three data sources + repository)
  ui/
    components/                 # header, footer, SEO head, shared UI
    pages/site_page.dart        # page shell: head, skip link, masthead, body, footer
    sections/                   # hero, explore, about, content hub, experience, toolkit, work, mentoring
assets/content/
  en.json                       # ALL visible English copy, page routes/SEO data, links
  pt-br.json                    # ALL visible PT-BR copy, page routes/SEO data, links
test/                           # feed parsers, content source and repository composition tests
web/
  site.css                      # design system and responsive rules
  fonts/                        # self-hosted woff2 files + attribution
  assets/                       # optimized Open Graph avatar, talk photo, brand mark and icons
  artigos/, en/articles/        # static meta-refresh redirects for the old content routes
  favicon.svg, robots.txt
```

## Commands

Jaspr is driven by the `jaspr` CLI:

```sh
dart pub global activate jaspr_cli 0.23.5
dart pub get
jaspr serve                 # local dev server on http://localhost:8080
jaspr build                 # static output in build/jaspr
dart format lib test
dart analyze
dart test

# Offline builds skip every feed; the article and video lists stay empty.
SITE_SKIP_MEDIUM_FEEDS=1 SITE_SKIP_YOUTUBE_FEED=1 jaspr build

# Architecture checks. Eagle Eye lives in an isolated tool package because it
# pins analyzer 8 while Jaspr 0.23 pins analyzer 12.
dart pub get --directory tool/eagle_eye
dart run --packages=tool/eagle_eye/.dart_tool/package_config.json tool/eagle_eye/bin/run.dart
```

`jaspr serve` prints a warning about a missing `main.client.dart`; that is expected — the site
intentionally has no client entrypoint and ships zero JavaScript.

The GitHub Actions workflow runs `dart format --output=none --set-exit-if-changed lib test`,
`dart analyze`, `dart test`, the Eagle Eye architecture check, and `jaspr build`, prunes compiler
caches (`build/jaspr/packages`, `build/jaspr/.dart_tool`, `build/jaspr/.build.manifest`) from the
artifact, then deploys `build/jaspr`. The build fetches the three Medium feeds and the curated
YouTube playlist; a feed outage only logs a warning and publishes an empty list.

## Deployment

- Pages source **must** be set to **GitHub Actions** in the repository settings, not a branch.
- The workflow `.github/workflows/deploy-site.yml` publishes on pushes to `master`, builds on
  pull requests, and can be run manually.
- The site is served at <https://gabrielbmoro.dev/> from a custom domain pinned in `web/CNAME`.
  The workflow also writes `build/jaspr/CNAME` into the artifact, because Pages only publishes
  the domain carried by the deployed files. Keep that name, `web/CNAME`, the `Sitemap:` line in
  `web/robots.txt` and the `links.siteUrl` field in both content assets in sync.
- All site URLs are page-relative (`site.css`, `../site.css`, `en/`, `../`), so the site works
  both at the domain root and at `/` during local development, without a `<base>` element or a
  build-time base flag. `lib/domain/site_paths.dart` derives every asset prefix, tab href, locale
  switch and canonical URL from the page route; keep new links relative and never hardcode them
  in JSON or widgets. If you add a `<base>` tag, anchors will break.
- Canonical and Open Graph URLs are derived from `links.siteUrl` plus each page's route, and each
  page owns its `<title>`, description and `hreflang` alternates. Update both content assets if
  the domain or repository name changes.
- `jaspr build` emits a sitemap with one entry per page; the workflow normalizes those URLs to a
  trailing slash so they match the canonicals.

## Content conventions

- Change copy in `assets/content/en.json` and `assets/content/pt-br.json`, never in the section
  widgets.
- Brazilian Portuguese is the default locale: it is published at `/`, English at `/en`. The
  locale whose `route` is `/` is served at the site root, used for the document language and as
  the `x-default` / Open Graph target; `SiteContentRepository.defaultContent` exposes it.
- Every user-facing string exists in both JSON assets. Keep the two locales in sync and natural —
  Portuguese is not a literal word-for-word translation. The shared `links` blocks must stay
  identical; the data source fails the build otherwise.
- Feed items are not stored in the content assets. `content` in each JSON asset keeps only the
  section copy (`articleMonths`, content-type filter labels and the video copy) and both sample
  lists empty. Articles come from the Koin Developers + CodandoTV RSS feeds and the author profile
  feed through `MediumArticleSource`; videos come from the curated **Moro no CodandoTV** playlist
  through `YouTubeVideoSource`. The data sources never import each other.
  `MediumArticleSource` keeps items only for `mediumAuthorName`, sorts both lists newest first,
  caps the video list to 6 in `SiteContentRepositoryImpl`, and rebuilds the pages so they see the
  derived lists. A feed failure logs a warning and publishes an empty list;
  `SITE_SKIP_MEDIUM_FEEDS=1` and `SITE_SKIP_YOUTUBE_FEED=1` skip fetching entirely.
- Medium caps a publication feed to its ten newest items across every author, so a new post in the
  publication silently evicts the author's oldest article there. The author profile feed
  (`https://medium.com/feed/@gabrielbronzattimoro.es`, a `MediumFeed.author`) is read alongside the
  publication feeds, and `ArticleSource.fromUrl` maps each of its items back to its publication
  (`blog.insert-koin.io` → Koin Developers, `medium.com/codandotv/…` → CodandoTV) so those evicted
  posts stay in the carousels. Items from an unmapped publication are skipped with a warning; add
  a rule to `ArticleSource.fromUrl` when a new publication joins the feeds.
- The playlist id/URL/feed and the JSON `allVideosHref` must stay in sync. The constants live in
  `lib/data/youtube_video_source.dart`; the JSON test asserts that `allVideosHref` equals
  `moroVideosPlaylistUrl`. The feed returns at most 15 entries, so the source sorts by publication
  date before applying the 6-video cap; the playlist's manual order is not used. Every valid entry
  must expose a video id: it feeds both the embed URL and the thumbnail fallback.
- Articles are split into one horizontal, CSS scroll-snap carousel per publication (`Koin
  Developers`, `CodandoTV`), in first-seen order from the newest-first feed list. The carousels
  are derived in `ContentHubSection` from `Article.sourceId`/`Article.publication`, so adding a
  feed source needs no widget change. Article covers are absolute Medium WebP URLs; there are
  no local article thumbnails to curate.
- Video thumbnails are absolute `i*.ytimg.com` URLs from the playlist feed (with an
  `i.ytimg.com/vi/<id>/hqdefault.jpg` fallback); there are no local video thumbnails either.
- The video cards live in `.video-grid`: two columns above 760 px and one below. Each card shows
  the thumbnail as a poster behind a lazy `youtube-nocookie.com` iframe, and the title below is
  the direct watch link. The poster keeps the card sharp before the player loads; the iframe gets
  a `title` attribute and `allowfullscreen`.
- The content-type filter is CSS-only: radio inputs plus `:has()` hide the articles block or the
  video grid. The chips (`Artigos` / `Vídeos`) are rendered only when both lists exist. There is
  no JavaScript, no client entrypoint, and no URL state for the selected filter. Without `:has()`
  the chips are hidden and both blocks stay visible.
- The old `/artigos/` and `/en/articles/` URLs stay alive through static meta-refresh pages in
  `web/artigos/index.html` and `web/en/articles/index.html`; they are not routes, not in the
  sitemap, and use relative targets so they also work under a subdirectory.
- Each locale JSON declares a `pages` array in tab order. Every page carries an `id` (one of the
  `PageId` values), a localized `path` below the locale root (`''` for the home page), a `title`
  and a `description`; pages in the tab bar also carry `navLabel` and a one-line `summary` for the
  home page index. Both locales must declare the same page ids in the same order, or the build
  fails. Page routes, asset prefixes, canonical URLs, `hreflang` alternates, tab hrefs and the
  locale switch are computed by the data source from those paths — never hardcode them.
- Adding a page means adding a `PageId` value, a `pages` entry in **both** locales, and its body
  composition in `SitePageView._sections` (`lib/ui/pages/site_page.dart`). The router picks it up
  from `SiteContentRepository.pages`, so there is no separate route list to edit.
- `lib/domain/` holds plain data classes, the `SiteCatalog` read model, and the
  `SiteContentRepository` abstraction; it must not import `lib/data/`, Jaspr, or DOM code.
- The three data sources are concrete classes, not interfaces: `JsonSiteContentDataSource`,
  `MediumArticleSource` and `YouTubeVideoSource`. `SiteContentRepositoryImpl.load` receives those
  concrete instances and GetIt registers the concrete types. `lib/data/models/` is domain-free:
  data models may import only other data models. Data source implementations may import only
  `lib/data/models/` and `lib/domain/`; they never import another data source or
  `repository_impl.dart`. The Eagle Eye rules `data-models-depend-only-on-data-models` and
  `data-sources-only-models-and-domain` enforce these boundaries.
- No library-level functions live under `lib/data/` or `lib/domain/`; helpers are private static
  members of the class that owns them, and only constants and typedefs stay top-level.
- Register infrastructure dependencies in `lib/di/service_locator.dart`; UI widgets keep receiving
  their dependencies through constructors instead of resolving them from GetIt.
- Sections are `lib/ui/sections/*.dart`; each takes a `SitePage` and reads its slice from
  `page.content`, using `page.assetPrefix` for images. Pages are discovered through
  `SiteContentRepository.pages`, so the router and the `hreflang` alternates follow the
  repository.
- The masthead is the site identity: a compact brand lockup with the bugdroid-with-cuia mark,
  `siteTitle` (the wordmark) and `tagline`, followed by a tab bar built from the pages that carry a
  `navLabel`, plus the locale switch. On wide screens the lockup sits on the left and the tabs on
  the right; at 1000 px and below the tabs move to a second row, wrapping on narrow phones so the
  locale switch stays visible. The current tab links to its own page and carries `aria-current="page"`.
- Each page is a single column, with two exceptions: the About intro grid places the talk photo
  beside the running text on wide screens and stacks it above the text under 900 px, and the
  video grid uses two columns above 760 px. The article carousels scroll horizontally inside
  their column. Sections, projects, channels, toolkit rows and the footer stack vertically; do
  not reintroduce other side-by-side column layouts.
- Keep the design quiet: near-black forest canvas, sage ink, green accent, Montserrat display/UI +
  Inter body. Montserrat is a variable font (400–700) and the self-hosted stand-in for a Gotham-style
  geometric face; headings use 600 and the wordmark 700, with hierarchy expressed through size and
  spacing. Font sizes are expressed in `rem` on top of a `106.25%` root (17px), so legibility
  is tuned in one place instead of dozens of pixel values.
  Avoid adding a UI framework or a JavaScript dependency for presentation.
- The Experience page renders the roles as a quiet CSS-only timeline: a hairline rail in the
  gutter, one node per role and the role text in the same single column (the rail is decoration,
  not a second content column). The rail, node and body reveal on scroll through CSS
  `animation-timeline: view()`, applied only inside
  `@media (prefers-reduced-motion: no-preference)` and `@supports (animation-timeline: view())`;
  without that support, or with reduced motion, the timeline is fully visible and static. The
  newest role is the first entry and keeps the filled "current" node. Never add JavaScript or an
  IntersectionObserver for this; keep the base styles visible and the motion in that guarded block.
- `README.md` and `README_ptBr.md` must stay in sync (see `README.md` conventions):
  the user is **Moro** / **gabrielbmoro**.

## Assets

- `web/assets/avatar-800.jpg` is a tight crop of `assets/img/avatar.png`, kept under ~100 KB and
  used as the Open Graph / JSON-LD image. The 400 px crop was removed with the old masthead;
  regenerate it only if a smaller inline avatar returns.
- `web/assets/brand-mark.svg` is the header's brand mark: the bugdroid-with-cuia emblem from
  `favicon.svg` without the rounded-square background, recoloured to the site accent. It appears
  once in the compact masthead beside the wordmark; it is not a repeated banner stamp.
- `web/assets/talk-800.jpg` (800×1200) and `talk-400.jpg` (400×600) are the About photo,
  downscaled from `assets/img/talk.jpg` at the source 2:3 ratio (progressive JPEG, target under
  ~150 KB and ~45 KB). The About section pairs them with `about.portraitAlt`.
- Article covers are not stored in the repository: the Medium data source extracts the first
  usable image and rewrites Medium CDN URLs to
  `https://miro.medium.com/v2/resize:fit:480/format:webp/<asset>`. `Article.thumbnail` is that
  absolute URL, or `null` when the post has no usable image.
- Video thumbnails are also remote: the playlist feed supplies `i*.ytimg.com` URLs and the data
  source falls back to `https://i.ytimg.com/vi/<id>/hqdefault.jpg`. `Video.thumbnail` is always an
  absolute HTTPS URL used as the player poster, so there are no local video thumbnails to curate.
- `web/favicon.svg`, `web/favicon.ico`, and `web/assets/apple-touch-icon.png` share a tab-first
  bugdroid-with-cuia emblem on a forest rounded-square. The SVG is the source and is drawn for
  16 px legibility, not as a miniature of the header brand mark; the ICO carries 16/32/48 px renders,
  and the touch icon is a full-bleed 180 px square. The icon links in `seo_head.dart` carry a
  `?v=` cache-buster — bump `_faviconVersion` whenever the artwork changes.
- Font licenses: Inter and Montserrat are SIL OFL 1.1; see `web/fonts/ATTRIBUTION.txt` and
  `web/fonts/OFL.txt`.
