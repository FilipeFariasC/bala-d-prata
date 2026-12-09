#!/usr/bin/env python3
"""Convert a supported common SVG into a BIMI SVG Tiny PS 1.2 candidate.

The converter is deliberately conservative: it rewrites metadata, dimensions,
and known editor artifacts, but refuses scripts, animation, raster images,
filters, external references, and other unsupported constructs instead of
silently deleting artwork. The output is still a candidate: validate it with
the current BIMI Group RNC schema and provider tools before publishing.

Usage:
  convert-bimi-svg.py [options] INPUT.svg

Exit codes:
  0 converted (or dry-run clean), 1 refused/invalid, 2 usage/environment error.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import tempfile
from dataclasses import dataclass, field
from pathlib import Path
from typing import List, Optional, Sequence, Tuple
from xml.etree import ElementTree

from _bimi_svg import (
    DEFAULT_MAX_BYTES,
    INKSCAPE_NS,
    SVG_NS,
    SODIPODI_NS,
    XLINK_NS,
    XML_NS,
    SvgEnvironmentError,
    SvgError,
    errors,
    format_number,
    parse_length,
    parse_style_declarations,
    parse_svg_bytes,
    parse_view_box,
    read_svg,
    serialize_svg,
    split_tag,
    validate_tree,
    warnings,
)

EDITOR_NAMESPACES = frozenset({SODIPODI_NS, INKSCAPE_NS})
PRESENTATION_PROPERTIES = frozenset(
    {
        "fill",
        "fill-opacity",
        "fill-rule",
        "stroke",
        "stroke-opacity",
        "stroke-width",
        "stroke-dasharray",
        "stroke-dashoffset",
        "stroke-linecap",
        "stroke-linejoin",
        "stroke-miterlimit",
        "color",
        "color-rendering",
        "solid-color",
        "solid-opacity",
        "stop-color",
        "stop-opacity",
        "font-family",
        "font-size",
        "font-style",
        "font-variant",
        "font-weight",
        "text-anchor",
        "text-align",
        "direction",
        "unicode-bidi",
        "display-align",
        "line-increment",
        "vector-effect",
        "visibility",
        "display",
        "image-rendering",
        "shape-rendering",
        "text-rendering",
        "buffered-rendering",
        "viewport-fill",
        "viewport-fill-opacity",
    }
)
FIXABLE_CODES = frozenset({"E011", "E012", "E013", "E020", "E021", "E050"})
BACKGROUND_RE = re.compile(
    r"^(#[0-9a-fA-F]{3,8}|[a-zA-Z]+|rgba?\([^)]*\)|hsla?\([^)]*\))$"
)
DEFAULT_SIZE = 512


@dataclass
class Conversion:
    root: ElementTree.Element
    view_box: Tuple[float, float, float, float]
    changes: List[str] = field(default_factory=list)
    warnings: List[str] = field(default_factory=list)


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Convert supported common SVG files into a BIMI SVG Tiny PS candidate.",
        epilog="The output is not certified. Validate with the current BIMI Group RNC schema and provider tools.",
    )
    parser.add_argument("input", help="source SVG file")
    parser.add_argument("--output", help="output path (default: <name>.tiny-ps.svg)")
    parser.add_argument("--in-place", action="store_true", help="replace the input atomically")
    parser.add_argument("--title", help="title text, required when the source has none")
    parser.add_argument("--description", help="description text, used when the source has none")
    parser.add_argument("--force-title", action="store_true", help="replace an existing title")
    parser.add_argument("--force-description", action="store_true", help="replace an existing description")
    parser.add_argument("--background", help="solid background color (for example #ffffff)")
    parser.add_argument("--size", type=int, help=f"square output size in pixels (default: keep, or {DEFAULT_SIZE})")
    parser.add_argument("--square", action="store_true", help="pad the viewBox to a square canvas")
    parser.add_argument("--keep-metadata", action="store_true", help="keep text-only <metadata> (removed by default)")
    parser.add_argument(
        "--max-bytes",
        type=int,
        default=DEFAULT_MAX_BYTES,
        help=f"maximum output size in bytes (default: {DEFAULT_MAX_BYTES})",
    )
    parser.add_argument("--dry-run", action="store_true", help="validate and report without writing")
    parser.add_argument("--force", action="store_true", help="overwrite an existing output file")
    parser.add_argument("--json", action="store_true", help="emit machine-readable JSON")
    return parser


def main(argv: list[str]) -> int:
    args = build_parser().parse_args(argv)
    if args.max_bytes <= 0:
        print("Error: --max-bytes must be positive", file=sys.stderr)
        return 2
    if args.size is not None and args.size < 96:
        print("Error: --size must be at least 96 pixels for Gmail compatibility", file=sys.stderr)
        return 2
    if args.in_place and args.output:
        print("Error: --in-place and --output cannot be used together", file=sys.stderr)
        return 2
    if args.in_place and Path(args.input).is_symlink():
        print("Error: --in-place refuses a symlink input; resolve it first", file=sys.stderr)
        return 2
    if args.background and not BACKGROUND_RE.match(args.background.strip()):
        print("Error: --background must be a CSS color such as #ffffff or rgb(255 255 255)", file=sys.stderr)
        return 2

    output = Path(args.input) if args.in_place else Path(args.output or default_output(args.input))
    if not args.dry_run and output.exists() and not args.in_place and not args.force:
        print(f"Error: output exists: {output} (use --force or choose --output)", file=sys.stderr)
        return 1

    try:
        source_root, _ = read_svg(args.input, strip_doctype=True)
    except SvgEnvironmentError as exc:
        return report_environment_error(args, str(exc))
    except SvgError as exc:
        return report_error(args, str(exc))

    preflight = validate_tree(source_root)
    hard_errors = [finding for finding in errors(preflight) if finding.code not in FIXABLE_CODES]
    if hard_errors:
        return report_findings(args, hard_errors, "source contains unsupported SVG constructs")

    try:
        conversion = transform(source_root, args)
        data = serialize_svg(conversion.root)
        output_root = parse_svg_bytes(data, source=str(output))
    except SvgError as exc:
        return report_error(args, str(exc))

    final_findings = validate_tree(output_root, byte_size=len(data), max_bytes=args.max_bytes)
    final_errors = errors(final_findings)
    if final_errors:
        return report_findings(
            args,
            final_errors,
            "conversion did not produce a valid SVG Tiny PS candidate",
            conversion.changes,
        )

    if not args.dry_run:
        try:
            write_atomically(output, data, args.in_place)
        except OSError as exc:
            return report_environment_error(args, f"cannot write {output}: {exc}")

    return report_success(
        args,
        input_path=args.input,
        output_path=str(output),
        data=data,
        conversion=conversion,
        final_findings=final_findings,
        wrote=not args.dry_run,
    )


def default_output(input_path: str) -> str:
    path = Path(input_path)
    return str(path.with_name(f"{path.stem}.tiny-ps.svg"))


def transform(root: ElementTree.Element, args: argparse.Namespace) -> Conversion:
    changes: List[str] = []
    notes: List[str] = []
    remove_editor_artifacts(root, not args.keep_metadata, changes)
    flatten_style_attributes(root, changes)
    ensure_profile(root, changes)
    ensure_title_and_description(root, args, changes)
    view_box = normalize_dimensions(root, args.size, args.square, changes, notes)
    insert_background(root, args.background, view_box, changes)
    return Conversion(root=root, view_box=view_box, changes=changes, warnings=notes)


def remove_editor_artifacts(
    element: ElementTree.Element, strip_metadata: bool, changes: List[str]
) -> None:
    for child in list(element):
        namespace, name = split_tag(child.tag)
        if namespace in EDITOR_NAMESPACES:
            element.remove(child)
            changes.append(f"removed editor element <{name}>")
        elif namespace == SVG_NS and name == "metadata":
            if strip_metadata:
                element.remove(child)
                changes.append("removed <metadata>")
        else:
            remove_editor_artifacts(child, strip_metadata, changes)

    for attribute in list(element.attrib):
        namespace, name = split_tag(attribute)
        if namespace in EDITOR_NAMESPACES or (
            namespace and namespace not in (XLINK_NS, XML_NS)
        ):
            del element.attrib[attribute]
            changes.append(f"removed editor attribute {name}")
        elif not namespace and (name.startswith("data-") or name.startswith("aria-")):
            del element.attrib[attribute]
            changes.append(f"removed non-SVG attribute {name}")


def flatten_style_attributes(element: ElementTree.Element, changes: List[str]) -> None:
    style = element.get("style")
    if style is not None:
        for property_name, property_value in parse_style_declarations(style):
            if property_name not in PRESENTATION_PROPERTIES:
                raise SvgError(
                    f"style property '{property_name}' is not supported; "
                    "flatten it into presentation attributes manually"
                )
            if not property_value:
                raise SvgError(f"style property '{property_name}' has an empty value")
            if "!important" in property_value.lower():
                raise SvgError(
                    f"style property '{property_name}' uses !important; flatten it manually"
                )
            element.set(property_name, property_value)
        del element.attrib["style"]
        changes.append(f"flattened style= on <{split_tag(element.tag)[1]}>")
    for child in element:
        flatten_style_attributes(child, changes)


def ensure_profile(root: ElementTree.Element, changes: List[str]) -> None:
    if root.get("version") != "1.2":
        root.set("version", "1.2")
        changes.append('set version="1.2"')
    if root.get("baseProfile") != "tiny-ps":
        root.set("baseProfile", "tiny-ps")
        changes.append('set baseProfile="tiny-ps"')
    for attribute in ("x", "y"):
        if attribute in root.attrib:
            del root.attrib[attribute]
            changes.append(f"removed root {attribute}=")


def ensure_title_and_description(
    root: ElementTree.Element, args: argparse.Namespace, changes: List[str]
) -> None:
    titles = [child for child in root if split_tag(child.tag)[1] == "title"]
    existing_title = titles[0] if len(titles) == 1 else None
    if len(titles) > 1:
        raise SvgError("source has multiple <title> elements; keep exactly one and rerun")
    if existing_title is not None and existing_title.text and not args.force_title:
        if args.title:
            raise SvgError("source already has a title; use --force-title to replace it")
    else:
        text = args.title
        if not text:
            raise SvgError('source has no usable <title>; pass --title "Company name"')
        if existing_title is not None:
            existing_title.text = text
            changes.append("replaced <title>")
        else:
            title = ElementTree.Element(f"{{{SVG_NS}}}title")
            title.text = text
            root.insert(0, title)
            changes.append("added <title>")
    ensure_title_first(root, changes)

    descriptions = [child for child in root if split_tag(child.tag)[1] == "desc"]
    if len(descriptions) > 1:
        raise SvgError("source has multiple <desc> elements; keep at most one and rerun")
    empty = [item for item in descriptions if not (item.text or "").strip()]
    for item in empty:
        root.remove(item)
        changes.append("removed empty <desc>")
    remaining = [child for child in root if split_tag(child.tag)[1] == "desc"]
    if args.description:
        if remaining and not args.force_description:
            raise SvgError("source already has a description; use --force-description to replace it")
        if remaining:
            remaining[0].text = args.description
            changes.append("replaced <desc>")
        else:
            desc = ElementTree.Element(f"{{{SVG_NS}}}desc")
            desc.text = args.description
            insert_after_title(root, desc)
            changes.append("added <desc>")


def ensure_title_first(root: ElementTree.Element, changes: List[str]) -> None:
    titles = [child for child in root if split_tag(child.tag)[1] == "title"]
    if not titles or list(root).index(titles[0]) == 0:
        return
    root.remove(titles[0])
    root.insert(0, titles[0])
    changes.append("moved <title> to the first child")


def insert_after_title(root: ElementTree.Element, element: ElementTree.Element) -> None:
    position = 1
    for index, child in enumerate(list(root)):
        if split_tag(child.tag)[1] == "title":
            position = index + 1
            break
    root.insert(position, element)


def normalize_dimensions(
    root: ElementTree.Element,
    requested_size: Optional[int],
    square: bool,
    changes: List[str],
    notes: List[str],
) -> Tuple[float, float, float, float]:
    view_box = parse_view_box(root.get("viewBox"))
    width = parse_length(root.get("width"))
    height = parse_length(root.get("height"))

    if view_box is None:
        if width and height:
            view_box = (0.0, 0.0, width[0], height[0])
        else:
            side = float(requested_size or DEFAULT_SIZE)
            view_box = (0.0, 0.0, side, side)
        root.set("viewBox", format_view_box(view_box))
        changes.append(f'set viewBox="{format_view_box(view_box)}"')

    if square:
        view_box = square_view_box(view_box)
        root.set("viewBox", format_view_box(view_box))
        changes.append("padded viewBox to a square canvas")

    new_width, new_height = output_dimensions(
        view_box, width, height, requested_size, square, notes
    )
    root.set("width", format_number(new_width))
    root.set("height", format_number(new_height))
    changes.append(f'set width="{format_number(new_width)}" height="{format_number(new_height)}"')
    return view_box


def square_view_box(view_box: Tuple[float, float, float, float]) -> Tuple[float, float, float, float]:
    x, y, width, height = view_box
    if abs(width - height) < 0.01:
        return view_box
    side = max(width, height)
    return (x - (side - width) / 2.0, y - (side - height) / 2.0, side, side)


def output_dimensions(
    view_box: Tuple[float, float, float, float],
    width: Optional[Tuple[float, str]],
    height: Optional[Tuple[float, str]],
    requested_size: Optional[int],
    square: bool,
    notes: List[str],
) -> Tuple[float, float]:
    _, _, view_width, view_height = view_box
    if requested_size is not None:
        if abs(view_width - view_height) > 0.01 and not square:
            notes.append(
                "viewBox is not square; square width/height will letterbox the artwork"
            )
        return float(requested_size), float(requested_size)

    new_width = width[0] if width else view_width
    new_height = height[0] if height else view_height
    if square:
        new_width = new_height = max(view_width, view_height)
    smallest = min(new_width, new_height)
    if smallest < 96:
        scale = 96.0 / smallest
        new_width *= scale
        new_height *= scale
        notes.append("raised width/height to at least 96 pixels for Gmail compatibility")
    return new_width, new_height


def format_view_box(view_box: Tuple[float, float, float, float]) -> str:
    return " ".join(format_coordinate(value) for value in view_box)


def format_coordinate(value: float) -> str:
    text = f"{value:.4f}".rstrip("0").rstrip(".")
    return text or "0"


def insert_background(
    root: ElementTree.Element,
    color: Optional[str],
    view_box: Tuple[float, float, float, float],
    changes: List[str],
) -> None:
    if not color:
        return
    if has_full_background(root, view_box):
        changes.append("kept existing full-canvas background")
        return
    x, y, width, height = view_box
    rect = ElementTree.Element(f"{{{SVG_NS}}}rect")
    rect.set("x", format_number(x))
    rect.set("y", format_number(y))
    rect.set("width", format_number(width))
    rect.set("height", format_number(height))
    rect.set("fill", color.strip())
    insert_after_headers(root, rect)
    changes.append(f"inserted {color.strip()} full-canvas background")


def insert_after_headers(root: ElementTree.Element, element: ElementTree.Element) -> None:
    position = 0
    for index, child in enumerate(list(root)):
        if split_tag(child.tag)[1] in ("title", "desc"):
            position = index + 1
    root.insert(position, element)


def has_full_background(
    root: ElementTree.Element, view_box: Tuple[float, float, float, float]
) -> bool:
    x, y, width, height = view_box
    for element in root.iter():
        if split_tag(element.tag)[1] != "rect":
            continue
        parsed_x = parse_length(element.get("x"))
        parsed_y = parse_length(element.get("y"))
        parsed_width = parse_length(element.get("width"))
        parsed_height = parse_length(element.get("height"))
        if parsed_width is None or parsed_height is None:
            continue
        actual_x = 0.0 if parsed_x is None else parsed_x[0]
        actual_y = 0.0 if parsed_y is None else parsed_y[0]
        if (actual_x, actual_y, parsed_width[0], parsed_height[0]) == (x, y, width, height):
            return True
    return False


def write_atomically(path: Path, data: bytes, in_place: bool) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    descriptor, temp_name = tempfile.mkstemp(prefix=f".{path.name}.tmp.", dir=path.parent)
    temp = Path(temp_name)
    try:
        with os.fdopen(descriptor, "wb") as handle:
            handle.write(data)
        mode = path.stat().st_mode if in_place else 0o644
        os.chmod(temp, mode)
        os.replace(temp, path)
    except OSError:
        temp.unlink(missing_ok=True)
        raise


def report_success(
    args: argparse.Namespace,
    *,
    input_path: str,
    output_path: str,
    data: bytes,
    conversion: Conversion,
    final_findings: Sequence,
    wrote: bool,
) -> int:
    payload = {
        "input": input_path,
        "output": output_path,
        "dry_run": args.dry_run,
        "written": wrote,
        "bytes": len(data),
        "changes": conversion.changes,
        "warnings": [finding.format() for finding in warnings(final_findings)],
        "notes": conversion.warnings,
    }
    if args.json:
        print(json.dumps(payload, indent=2))
    else:
        print(f"BIMI SVG converter: {input_path} -> {output_path}")
        for change in conversion.changes:
            print(f"  change: {change}")
        for note in conversion.warnings:
            print(f"  note: {note}")
        for finding in warnings(final_findings):
            print(f"  {finding.format()}")
        print(f"  size: {len(data)} bytes")
        action = "dry-run; no file written" if args.dry_run else "written"
        print(
            f"Result: VALID candidate ({action}). "
            "Validate with the current BIMI Group RNC schema and provider tools before publishing."
        )
    return 0


def report_findings(
    args: argparse.Namespace,
    findings: Sequence,
    summary: str,
    changes: Optional[List[str]] = None,
) -> int:
    payload = {
        "input": args.input,
        "dry_run": args.dry_run,
        "converted": False,
        "summary": summary,
        "findings": [finding.format() for finding in findings],
        "changes": changes or [],
    }
    if args.json:
        print(json.dumps(payload, indent=2))
    else:
        print(f"BIMI SVG converter: {args.input}")
        for finding in findings:
            print(f"  {finding.format()}")
        print(f"Result: REFUSED ({summary})")
    return 1


def report_error(args: argparse.Namespace, message: str) -> int:
    if args.json:
        print(json.dumps({"input": args.input, "converted": False, "error": message}, indent=2))
    else:
        print(f"BIMI SVG converter: {args.input}")
        print(f"  error [E001] {message}")
        print("Result: REFUSED")
    return 1


def report_environment_error(args: argparse.Namespace, message: str) -> int:
    if args.json:
        print(json.dumps({"input": args.input, "converted": False, "error": message}, indent=2))
    else:
        print(f"BIMI SVG converter: {args.input}")
        print(f"  error [E002] {message}")
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
