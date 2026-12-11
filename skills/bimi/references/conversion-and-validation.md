# SVG conversion and validation

## Why conversion is restricted

“Common SVG” is not one profile. Illustrator, Inkscape, Figma, Canva, and
hand-authored files can contain filters, raster images, editor namespaces,
external fonts, CSS, animation, and unsupported elements. A converter that
silently deletes those features can destroy the mark or produce a file that
renders differently at the receiver.

The bundled converter is therefore **conservative**:

- it rewrites known metadata, dimensions, and editor artifacts;
- it refuses unsupported constructs instead of guessing;
- it validates the serialized result before writing;
- it writes atomically and supports a dry run.

It does not make a design decision. A successful conversion is a candidate,
not brand approval or provider certification.

## Validator

```sh
python3 scripts/validate-bimi-svg.py logo.svg
python3 scripts/validate-bimi-svg.py --profile gmail logo.svg
python3 scripts/validate-bimi-svg.py --json logo.svg
python3 scripts/validate-bimi-svg.py --warnings-as-errors logo.svg
```

Exit codes: `0` valid, `1` invalid, `2` usage/unreadable/DANGEROUS input.

Checks include:

- UTF-8, well-formed XML, no DTD/entity/stylesheet PI;
- LF-only line endings (`E070`), normalized XML declaration when present
  (`W071`), and `.svg`/`.svgz` extension (`E072`/`W072`);
- root SVG namespace, `version="1.2"`, `baseProfile="tiny-ps"`;
- no root `x`/`y`;
- one non-empty `<title>`; non-empty `<desc>` when present;
- allowed elements, no scripts/animation/images/filters/foreign content;
- local-only `href`/`url(#...)` references and resolvable IDs;
- no event handlers or `javascript:`;
- fixed attribute values for `externalResourcesRequired`, `zoomAndPan`,
  `focusable`, `snapshotTime`, `playbackOrder`, and `timelineBegin`;
- uncompressed size, square/aspect warnings, color count, Gmail dimensions;
- editor namespaces reported as warnings.

The validator is a preflight aid. The official BIMI Group RNC schema and
provider validators remain authoritative.

## Converter

```sh
python3 scripts/convert-bimi-svg.py \
  --title "Example Inc." \
  --description "Example Inc. brand mark" \
  --square \
  --size 512 \
  --background "#ffffff" \
  logo.svg
```

Default output: `logo.tiny-ps.svg`. Use `--output`, `--in-place`, or
`--dry-run` as needed. Existing output is not overwritten without `--force`.

Options:

| Option | Effect |
|---|---|
| `--title TEXT` | Fill a missing title; required when the source has none |
| `--force-title` | Replace an existing title |
| `--description TEXT` | Fill a missing description |
| `--force-description` | Replace an existing description |
| `--square` | Expand the viewBox to a square canvas |
| `--size N` | Square output size in pixels; minimum 96 |
| `--background COLOR` | Insert a full-canvas rect if none exists |
| `--keep-metadata` | Keep text-only `<metadata>` (removed by default) |
| `--dry-run` | Validate and report without writing |
| `--force` | Overwrite an existing output file |
| `--in-place` | Atomically replace the input |
| `--json` | Machine-readable report |
| `--max-bytes N` | Output size limit; default 32 KiB |

What it rewrites:

- removes simple DOCTYPE declarations (DTD internal subsets and entities are
  refused);
- removes Inkscape/Sodipodi elements and attributes, other editor namespaces,
  `data-*`, and `aria-*` attributes;
- removes `<metadata>` by default (use `--keep-metadata` for text-only metadata);
- flattens simple `style=` presentation properties into attributes; refuses
  unsupported properties instead of dropping them;
- sets `version="1.2"` and `baseProfile="tiny-ps"`;
- removes root `x`/`y`;
- adds or moves `<title>` first;
- normalizes absolute dimensions, derives a missing viewBox, raises dimensions
  below 96 px, and optionally squares the canvas;
- optionally inserts a solid background;
- serializes UTF-8 with an XML declaration and no DTD.

What it refuses:

- `<script>`, event handlers, animation, `<image>`, `<foreignObject>`,
  `filter`/`mask`/`clip-path`, `switch`, links, external `href`/`url()`,
  external CSS, DTDs with internal subsets, entities, and stylesheet PIs;
- `<style>` elements, `tspan`, embedded-font elements, and unsupported
  `style=` properties (flatten them manually);
- unknown or non-SVG elements outside metadata (except removable editor
  elements);
- malformed `viewBox` or invalid XML;
- a missing title when no `--title` is supplied;
- multiple titles/descriptions, or replacing existing metadata without the
  matching force flag;
- output larger than the configured limit;
- output that fails the final validator.

A refusal is a signal to fix the source or involve a designer, not to bypass
the check with a looser tool.

## Safe conversion workflow

1. Keep the original file under source control. Never edit the only copy.
2. Copy the working file into a staging directory.
3. Run the converter with an explicit title, description, size, and background
   decision.
4. Read every reported change and warning. Reject any change that alters the
   mark.
5. Run the validator with `--profile gmail`.
6. Render at 16, 32, 64, 128, and 512 px in light and dark contexts.
7. Compare against the approved master and obtain brand approval.
8. Run the official RNC schema or BIMI Group validator.
9. Record the SHA-256 of the approved file.
10. Publish that exact file; do not re-optimize it in the CDN.

## Manual fallback

If the converter refuses a file that is legitimately needed:

- ask the designer to export a clean SVG Tiny 1.2/Tiny PS master;
- simplify or redraw filters, effects, raster content, and complex gradients;
- remove editor metadata in the design tool;
- fix the root attributes, title, dimensions, and external references by hand;
- re-run both the offline validator and the official schema after every change.

Do not disable validation to force a publish.

## Test matrix

| Case | Expected |
|---|---|
| Clean Tiny PS, 512 square | valid |
| Missing `version`/`baseProfile` | invalid |
| Root `x`/`y` | invalid |
| `<image>` or raster data | refused |
| `<script>` or event handler | refused |
| External `href` or `url(http...)` | refused |
| DTD or entity | refused |
| CRLF line endings | invalid (`E070`) |
| Single-quoted XML declaration | warning (`W071`); error with `--warnings-as-errors` |
| Wrong extension (for example `.txt`) | invalid (`E072`) |
| `.svgz` extension | warning (`W072`); preflight decompressed bytes |
| Over 32 KiB | invalid |
| Gmail `width="64"` | invalid for Gmail profile |
| Missing title | converter refuses without `--title` |
| Valid common SVG | converted and valid |
| Existing output | refused without `--force` |
| Unsupported source | refused, no output |
| Square padding/background | expected viewBox/rect in output |
| In-place | atomic replacement, then valid |

Run `scripts/test-bimi-scripts.sh` locally. The suite is offline and uses only
Python's standard library plus POSIX shell.

## Official validation

Use the current resources, not a snapshot from this skill:

- BIMI Group SVG guidance and conversion tools:
  <https://bimigroup.org/creating-bimi-svg-logo-files/>
- BIMI Group SVG issues:
  <https://bimigroup.org/solving-svg-issues/>
- SVG Tiny PS draft and RNC schema:
  <https://datatracker.ietf.org/doc/draft-svg-tiny-ps-abrotman/>
- SVG certificate-image profile (LF endings, no scripts or external IRIs,
  `.svgz` naming): RFC 6170 Section 5.2,
  <https://www.rfc-editor.org/rfc/rfc6170.txt>. This is a certificate-image
  profile, not BIMI core, but some providers quote it for logo files.
- BIMI Group validator/inspector:
  <https://bimigroup.org/bimi-generator/>

Provider validators can differ. If Gmail and a generic validator disagree,
investigate the specific rule; do not assume one is universally correct.
