# BIMI logo and SVG Tiny PS

## Start with the mark, not the file

Use the approved vector master (AI, EPS, PDF, or a clean SVG) for the BIMI
indicator. A PNG or JPG is a preview, a placement reference, or a source for
manual tracing; it is not an indicator and must not be embedded in the SVG or
renamed to `.svg`.

Before producing the file, agree on:

- which mark is authorized for the certificate;
- the exact brand colors and safe area;
- whether the mark works in light and dark inbox themes;
- whether the provider displays a circle, square, or rounded square;
- who approves the final rendering.

## Composition

- Use a square 1:1 canvas. Receivers crop or pad into small circular or
  rounded-square slots.
- Center the mark with generous padding; do not fill the canvas edge to edge
  unless the brand system requires it.
- Use a solid background. Transparent backgrounds can render unpredictably
  against dark or light mail surfaces.
- Keep the mark legible at roughly 16-32 px. Test small sizes before approval.
- Prefer simple shapes and a limited palette. Fine detail, thin strokes, and
  subtle gradients disappear at inbox sizes.
- Use at least two rendered colors and verify contrast. A one-color mark on a
  same-color background is not a usable indicator.
- Avoid text that depends on a font the receiver may not have. Convert critical
  wordmarks to outlines in the vector master, then re-check file size and
  legibility.
- Do not add QR codes, dates, personal data, or transient campaign copy.

## SVG Tiny PS structure

Root requirements:

```xml
<svg xmlns="http://www.w3.org/2000/svg"
     version="1.2"
     baseProfile="tiny-ps"
     width="512" height="512" viewBox="0 0 512 512">
  <title>Example Inc.</title>
  <desc>Example Inc. brand mark</desc>
  ...
</svg>
```

- SVG namespace, `version="1.2"`, `baseProfile="tiny-ps"`.
- Exactly one non-empty `<title>`. Keep it under 64 characters.
- `<desc>` is optional but recommended for accessibility and metadata.
- No `x=` or `y=` on the root `<svg>`; position with `viewBox`.
- Absolute `width`/`height` in pixels. Gmail requires at least 96 x 96 and
  rejects percentages for these attributes.
- A `viewBox` is strongly preferred; preserve the aspect ratio unless the
  artwork is intentionally stretched.
- LF (`0x0A`) line endings throughout; hash checks use LF-normalized XML.
- Use the `.svg` extension, or `.svgz` only for gzip-compressed SVG.

Allowed drawing vocabulary is deliberately small: paths, basic shapes, text,
groups, defs, simple linear/radial gradients, solid colors, local `use`
references, and limited metadata. The official RNC schema is authoritative; the
offline allowlist is a preflight aid.

## Forbidden content

Do not include:

- `<script>`, event handlers (`on*`), `javascript:` URLs;
- animation (`animate`, `animateTransform`, `set`, and similar);
- `<image>`, embedded raster data, or `data:` images;
- filters, masks, clip paths, patterns, markers, or `switch`;
- external links, external CSS, `@import`, or non-fragment `url(...)`;
- `<foreignObject>`, iframes, audio, or video;
- `<style>` elements, `tspan`, and embedded-font elements; prefer presentation
  attributes and text converted to outlines where needed;
- DTDs, entity declarations, or `xml-stylesheet` processing instructions;
- root `x`/`y`, or unsupported editor namespaces/attributes;
- private data in metadata, comments, or element IDs.

SVG is executable content in browsers. BIMI's profile removes that surface, and
the provider may parse the file with a hardened renderer. Treat every SVG as
untrusted input even when it came from design software.

## Size

Keep the uncompressed file at or below **32 KiB (32,768 bytes)**. The limit is
evaluated before compression; a small gzip transfer does not make a large SVG
conformant.

Ways to reduce size:

- simplify paths and remove invisible or duplicate nodes;
- flatten unnecessary groups;
- remove editor metadata, hidden layers, and unused defs;
- limit gradients and avoid embedded-font elements;
- avoid converting a raster into thousands of traced paths;
- remove comments and editor-specific attributes.

Do not minify blindly. Re-validate after any optimization, and confirm that the
rendered mark still matches the approved artwork.

## Gmail specifics

Google's current setup guidance adds requirements and recommendations:

- Minimum `width` and `height` of 96 px.
- Dimensions must be absolute pixels, for example `width="96" height="96"`;
  percentages such as `width="100%"` are not accepted.
- Square, centered artwork and a solid background are recommended.
- `<desc>` is recommended.
- The file should be 32 KB or smaller.

Gmail's rules can change by product and tenant. Validate with Google's current
documentation and test with a real authenticated message.

## Apple Mail and other clients

Apple Mail can display BIMI on supported OS versions and iCloud.com, but the
receiving mail provider must implement BIMI, be verified by Apple, validate an
evidence document, and add the required headers. Apple's documentation refers
to VMCs and other BIMI evidence documents; provider acceptance still decides.
Apple Business Connect Branded Mail is a separate program and does not replace
BIMI.

Do not claim a client will display a logo based only on the sender's SVG. Test
with the actual receiving provider.

## Raster handling (PNG/JPG)

Use raster files only as:

- visual references for the vector master;
- inputs to a deliberate vectorization/tracing step;
- previews for stakeholders.

A production conversion from raster to vector is a design task:

1. start from the highest-resolution source;
2. trace or redraw with a designer;
3. simplify paths and remove noise;
4. set a square canvas and solid background;
5. compare against the original at small and large sizes;
6. run the validator and the official schema.

Do not auto-trace a photograph, screenshot, or low-resolution logo and publish
it without review. The result may be large, noisy, and visually different from
the approved mark.

## Accessibility and brand safety

- `<title>` is the short accessible name; `<desc>` explains the mark.
- Do not put essential brand information only in metadata.
- Avoid text baked into paths when localization or accessibility requires live
  text.
- Keep a source-controlled master and document the approved checksum.
- Re-approve the mark when colors, shapes, or wordmarks change.

## Review checklist

- [ ] Approved vector source and brand owner sign-off.
- [ ] Square composition, solid background, safe padding.
- [ ] Legible at 16, 32, 64, and 128 px.
- [ ] `version="1.2"` and `baseProfile="tiny-ps"`.
- [ ] One non-empty `<title>`; optional `<desc>`.
- [ ] Absolute `width`/`height`; Gmail minimum met.
- [ ] `viewBox` correct; no root `x`/`y`.
- [ ] No scripts, animation, images, filters, external references, DTDs.
- [ ] LF-only line endings; `.svg` or `.svgz` extension.
- [ ] Local fragment references resolve.
- [ ] Uncompressed size at or below 32 KiB.
- [ ] Validated with the offline preflight and the current RNC schema.
- [ ] Rendered in a test message at a target provider.

## Sources

- BIMI Group: Creating BIMI SVG logo files:
  <https://bimigroup.org/creating-bimi-svg-logo-files/>
- BIMI Group: SVG issues and Tiny PS compliance:
  <https://bimigroup.org/solving-svg-issues/>
- BIMI Group: images and resolutions:
  <https://bimigroup.org/bimi-images-and-resolutions/>
- Google Workspace: Set up BIMI (Gmail SVG rules):
  <https://knowledge.workspace.google.com/admin/security/set-up-bimi>
- IETF SVG Tiny Portable/Secure:
  <https://datatracker.ietf.org/doc/draft-svg-tiny-ps-abrotman/>
