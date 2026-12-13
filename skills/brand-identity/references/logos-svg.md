# Logos, Marks, and Vector Assets

Logos and marks are high-risk brand assets: a small change can alter legal
meaning, recognition, or accessibility. Use approved files and document every
variant. This reference covers web/product SVG use and asset handling; use the
`bimi` skill for BIMI-specific SVG Tiny PS, VMC/CMC, and mailbox-provider
requirements.

## Brand marks and variants

Define and use only approved variants:

- primary lockup (symbol + wordmark);
- compact or stacked lockup;
- symbol/mark only;
- monochrome or single-color;
- reversed/knockout for dark or photographic backgrounds;
- platform-specific app icon and favicon variants.

Do not redraw, retrace, recolor, stretch, rotate, add gradients, add shadows,
outline, or place the logo in a new container without brand-owner approval.
Keep a clear distinction between a logo and an icon: a product icon is not a
license to crop or simplify the logo.

## Clear space and minimum size

- Use the approved clear-space rule, usually derived from a defined part of the
  mark. Preserve it at every size and against every background.
- Respect minimum digital and print sizes. If a lockup becomes illegible,
  switch to the approved compact variant rather than squeezing it.
- Check optical alignment, not only bounding-box math; some marks need visual
  correction.
- Keep the mark away from competing text, borders, controls, and busy imagery.
- Provide a safe zone for maskable app icons and platform-cropped avatars.
- Test on light, dark, photographic, and saturated backgrounds. If contrast is
  insufficient, use the approved reversed or monochrome variant, not an
  improvised outline.

## SVG construction

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 32"
     role="img" aria-labelledby="brand-title">
  <title id="brand-title">Example brand</title>
  <path d="..." fill="#0057b8"/>
</svg>
```

- Use a `viewBox`; avoid hardcoded `width`/`height` that prevents responsive
  scaling, unless the platform requires intrinsic dimensions.
- Set `preserveAspectRatio` deliberately. Do not stretch a mark by changing the
  aspect ratio.
- Keep `<title>` and/or `aria-label` for meaningful inline SVGs. Use
  `aria-hidden="true"` for decorative marks and prevent them from becoming
  focusable.
- Ensure IDs are unique when inlining multiple SVGs or sprites; duplicate IDs
  can make gradients, masks, and clip paths resolve to the wrong element.
- Prefer simple paths, groups, and defs. Remove editor metadata, hidden layers,
  and unused nodes only after visual comparison.
- For monochrome UI marks, use `currentColor` only when the brand system allows
  it. Do not auto-recolor a full-color logo.
- Provide a raster fallback where SVG support is unreliable, and keep the
  fallback visually matched at the intended sizes.
- Do not embed text as live SVG text unless font availability is guaranteed;
  convert approved wordmarks to paths in the controlled asset pipeline.

## SVG security

SVG can contain active content. Treat untrusted SVG like HTML:

- Remove `<script>`, event-handler attributes, `javascript:` URLs, external
  `<use>`/`<image>` references, `foreignObject`, and untrusted embedded data.
- Sanitize with a maintained SVG sanitizer before serving user-supplied SVG.
- Do not allow SVG uploads to execute with the application's origin. Serve them
  with an appropriate content type and consider a separate origin or download
  behavior.
- Do not trust an SVG because it looks like a logo. Validate the actual bytes and
  provenance.
- Keep external references out of build-time assets so rendering does not depend
  on third-party hosts.
- Review CSP and image proxy behavior; sanitization is not a substitute for
  isolation.

## Accessibility

- A meaningful logo needs an accessible name; a decorative repeated mark should
  be hidden from assistive technology.
- Do not put essential brand or product information only in an image.
- Maintain text alternatives that match the current product name and locale.
- Check contrast of the mark against its background; a logo can be exempt from
  some text rules but still be unreadable or visually broken.
- Ensure linked logos have an accessible name that describes the destination,
  not just "logo".
- Test at 200% zoom, in forced-colors mode, and with images disabled.

## Optimization and delivery

- Optimize with SVGO or an equivalent reviewed pipeline. Compare rendered output
  before and after; do not strip IDs, titles, or defs blindly.
- Keep source and optimized files separate. Do not make the build output the
  only editable source.
- Serve dimensions that match the layout. For raster fallbacks, provide 1x/2x
  and responsive sources where appropriate.
- Cache fingerprint or version brand assets; coordinate cache invalidation with
  rollouts.
- Avoid base64-inlining large logos into HTML or CSS. It hurts caching and
  reviewability.
- Test the installed app icon, favicon, email logo, and social card separately;
  one optimized asset does not fit every surface.

## Raster and platform variants

Provide and document:

- favicon (SVG where supported, ICO/PNG fallback);
- Apple touch icon and Android/maskable icons with safe zones;
- app icon for stores and installed PWAs;
- social/Open Graph image with correct dimensions and safe text area;
- email logo with a light/dark variant and a hosted HTTPS fallback;
- print/PDF logo with appropriate color space and resolution;
- monochrome/reversed variants for constrained surfaces.

Do not upscale a small raster logo. Re-export from the vector source or request
an approved asset. Record which variant belongs to which platform.

## Provenance and licensing

- Record asset owner, source, license, permitted uses, and approval date.
- Keep purchased fonts, stock imagery, and icon sets within their license terms;
  do not commit files that the repository cannot redistribute.
- Do not assume a file found in a repository is approved for public use.
- Track third-party marks separately from the product's own brand assets.
- Remove obsolete or unlicensed assets from the active pipeline, but preserve
  the record needed for legal and historical review.

## Review checklist

- [ ] Approved variant used for the target and background.
- [ ] Clear space and minimum size respected.
- [ ] No distortion, recoloring, effects, or unauthorized redraw.
- [ ] `viewBox`, dimensions, and `preserveAspectRatio` correct.
- [ ] Accessible name or decorative hiding is correct.
- [ ] SVG sanitized and free of active/external content.
- [ ] Unique IDs and functional defs preserved.
- [ ] Raster/favicon/app-icon/social/email variants provided where needed.
- [ ] Provenance, license, and approval recorded.
- [ ] Rendering checked in the target surface, not only a desktop browser.
