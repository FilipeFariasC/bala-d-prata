# Performance and Core Web Vitals

## Targets (p75 field data)

| Metric | Good | Focus |
|---|---:|---|
| LCP | ≤ 2.5s | Hero image/text, server/TTFB, render blocking |
| INP | ≤ 200ms | Long tasks, event handlers, hydration/main-thread work |
| CLS | ≤ 0.1 | Missing dimensions, font swap, injected content |

## Measurement

- Lab: Lighthouse, WebPageTest, Chrome DevTools Performance.
- Field: RUM with `web-vitals` library/analytics; segment by route/device/connection.
- Set performance budgets in CI (bundle size, Lighthouse thresholds).

## LCP

- SSR/SSG/streaming for critical content where appropriate.
- Optimize LCP image: modern format, correct size, `fetchpriority="high"`, no lazy loading.
- Reduce TTFB: CDN, caching, server optimization.
- Avoid render-blocking CSS/JS; inline critical CSS carefully.

## INP

- Break up long tasks; yield to main thread.
- Avoid heavy work in input handlers; debounce/throttle intentionally.
- Reduce hydration cost; island/partial hydration where framework supports.
- Audit third-party scripts; load async/defer, isolate or remove.

## CLS

- Always set image/video/iframe dimensions or aspect ratio.
- Reserve space for ads/embeds/dynamic content.
- Font loading: `font-display: swap` or `optional`; preload critical fonts; match fallback metrics.
- Avoid inserting content above existing content except on user interaction.

## Assets

- Code split by route/component; tree shake; remove unused deps.
- Compress (Brotli/gzip), HTTP cache immutable hashed assets.
- Prefetch/prerender only with intent; avoid over-prefetching.
