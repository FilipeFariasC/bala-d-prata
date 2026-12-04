# Frontend SEO

## Fundamentals

- Crawlable content: semantic HTML, real text, meaningful links.
- SSR/SSG/prerender for SEO-critical pages; avoid client-only critical content.
- Correct HTTP status codes: 200, 301/308, 404, 410.

## Metadata

- Unique `<title>` and meta description per page.
- Canonical URL (`<link rel="canonical">`) for duplicate/parameterized pages.
- Robots meta and `robots.txt` intentionally configured.
- Open Graph and Twitter card metadata for sharing.
- `lang` attribute; localized metadata.

## Structured data

- JSON-LD for visible, accurate content (Article, Product, Breadcrumb, FAQ as applicable).
- Do not mark up hidden or misleading content.
- Validate with rich result/schema tools.

## International SEO

- `hreflang` alternates for locale variants; include x-default where appropriate.
- Localized sitemaps and canonical strategy.
- Consistent locale routing.

## Site structure

- XML sitemap, updated on content changes.
- Clean URL structure; avoid crawl traps in faceted navigation.
- Pagination: clear links, canonical strategy, no infinite crawl depth.
- Internal linking with descriptive anchor text.

## Performance and UX

- CWV and mobile usability affect SEO.
- Avoid intrusive interstitials; ensure accessible navigation.
- Images optimized with alt text and dimensions.
