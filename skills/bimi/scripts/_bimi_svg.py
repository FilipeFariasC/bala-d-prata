"""Shared parsing and validation for BIMI SVG Tiny PS files.

Standard library only, no network access, no external entity expansion.
This is a preflight check for common BIMI/SVG problems, not a substitute for
the BIMI Group's current RNC schema and mailbox-provider validators.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable, List, Optional, Sequence, Tuple
from xml.etree import ElementTree

SVG_NS = "http://www.w3.org/2000/svg"
XLINK_NS = "http://www.w3.org/1999/xlink"
XML_NS = "http://www.w3.org/XML/1998/namespace"
SODIPODI_NS = "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
INKSCAPE_NS = "http://www.inkscape.org/namespaces/inkscape"

DEFAULT_MAX_BYTES = 32 * 1024
MAX_INPUT_BYTES = 8 * 1024 * 1024
MAX_ELEMENT_DEPTH = 256
GMAIL_MIN_PIXELS = 96

ALLOWED_SVG_ELEMENTS = frozenset(
    {
        "svg",
        "g",
        "defs",
        "title",
        "desc",
        "metadata",
        "path",
        "rect",
        "circle",
        "ellipse",
        "line",
        "polyline",
        "polygon",
        "text",
        "textArea",
        "linearGradient",
        "radialGradient",
        "stop",
        "use",
        "solidColor",
    }
)

DISALLOWED_SVG_ELEMENTS = frozenset(
    {
        "image",
        "script",
        "animate",
        "animateColor",
        "animateMotion",
        "animateTransform",
        "set",
        "discard",
        "audio",
        "video",
        "foreignObject",
        "iframe",
        "switch",
        "a",
        "cursor",
        "handler",
        "listener",
        "prefetch",
        "filter",
        "mask",
        "clipPath",
        "pattern",
        "marker",
        "symbol",
    }
)

UNSUPPORTED_ATTRIBUTES = frozenset({"filter", "mask", "clip-path"})

FIXED_ATTRIBUTE_VALUES = {
    "externalResourcesRequired": "false",
    "zoomAndPan": "disable",
    "focusable": "false",
    "snapshotTime": "none",
    "playbackOrder": "all",
    "timelineBegin": "onLoad",
}

COLOR_ATTRIBUTES = frozenset({"fill", "stroke", "stop-color", "solid-color", "color"})
IGNORED_COLORS = frozenset({"none", "inherit", "transparent", "currentcolor"})

URL_RE = re.compile(r"url\(\s*['\"]?([^)'\"]*)", re.IGNORECASE)
CSS_COLOR_RE = re.compile(
    r"(?:fill|stroke|stop-color|solid-color|color)\s*:\s*([^;]+)", re.IGNORECASE
)
CSS_FORBIDDEN_RE = re.compile(
    r"@import|expression\s*\(|javascript:|behavior\s*:", re.IGNORECASE
)
DOCTYPE_RE = re.compile(r"<!DOCTYPE\b", re.IGNORECASE)
ENTITY_RE = re.compile(r"<!ENTITY\b", re.IGNORECASE)
STYLESHEET_PI_RE = re.compile(r"<\?xml-stylesheet\b", re.IGNORECASE)
XML_DECL_RE = re.compile(r"^\s*<\?xml[^>]*\?>", re.IGNORECASE)
NORMALIZED_XML_DECL_RE = re.compile(
    r'^\s*<\?xml\s+version\s*=\s*"(?P<version>1\.0)"\s+'
    r'encoding\s*=\s*"(?P<encoding>UTF-8)"\s*\?>',
    re.IGNORECASE,
)


@dataclass(frozen=True)
class Finding:
    severity: str
    code: str
    message: str
    pointer: str = "svg"

    def format(self) -> str:
        location = f" ({self.pointer})" if self.pointer else ""
        return f"{self.severity} [{self.code}] {self.message}{location}"


class SvgError(Exception):
    """Input SVG is invalid, unsafe, or cannot be converted."""


class SvgEnvironmentError(SvgError):
    """The file or environment cannot be read."""


def split_tag(tag: str) -> Tuple[str, str]:
    if tag.startswith("{"):
        namespace, local = tag[1:].split("}", 1)
        return namespace, local
    return "", tag


def local_name(tag: str) -> str:
    return split_tag(tag)[1]


def read_svg(path: str, *, strip_doctype: bool = False) -> Tuple[ElementTree.Element, bytes]:
    """Read and parse an SVG without DTD/entity/external-stylesheet processing."""
    try:
        raw = Path(path).read_bytes()
    except OSError as exc:
        raise SvgEnvironmentError(f"cannot read {path}: {exc}") from exc
    if len(raw) > MAX_INPUT_BYTES:
        raise SvgError(
            f"{path} is {len(raw)} bytes; refusing inputs over {MAX_INPUT_BYTES} bytes"
        )
    try:
        text = raw.decode("utf-8-sig")
    except UnicodeDecodeError as exc:
        raise SvgError(f"{path} is not UTF-8 encoded: {exc}") from exc
    if DOCTYPE_RE.search(text):
        if not strip_doctype:
            raise SvgError(f"{path} contains a DOCTYPE; remove it for BIMI")
        text = _strip_simple_doctype(path, text)
    root = _parse_text(path, text)
    return root, raw


def parse_svg_bytes(data: bytes, *, source: str = "<generated>") -> ElementTree.Element:
    """Parse already-read SVG bytes with the same security restrictions."""
    if len(data) > MAX_INPUT_BYTES:
        raise SvgError(
            f"{source} is {len(data)} bytes; refusing inputs over {MAX_INPUT_BYTES} bytes"
        )
    try:
        text = data.decode("utf-8-sig")
    except UnicodeDecodeError as exc:
        raise SvgError(f"{source} is not UTF-8 encoded: {exc}") from exc
    return _parse_text(source, text)


def _parse_text(source: str, text: str) -> ElementTree.Element:
    if ENTITY_RE.search(text):
        raise SvgError(f"{source} contains an XML entity declaration; refusing to parse")
    if STYLESHEET_PI_RE.search(text):
        raise SvgError(f"{source} contains an xml-stylesheet processing instruction")
    if DOCTYPE_RE.search(text):
        raise SvgError(f"{source} contains a DOCTYPE; remove it for BIMI")
    try:
        return ElementTree.fromstring(text)
    except ElementTree.ParseError as exc:
        raise SvgError(f"{source} is not well-formed XML: {exc}") from exc


def _strip_simple_doctype(path: str, text: str) -> str:
    match = DOCTYPE_RE.search(text)
    assert match is not None
    subset_start = text.find("[", match.end())
    end = text.find(">", match.end())
    if subset_start != -1 and subset_start < end:
        raise SvgError(f"{path} DOCTYPE has an internal subset; refusing to rewrite it")
    if end == -1:
        raise SvgError(f"{path} has an unterminated DOCTYPE")
    return text[: match.start()] + text[end + 1 :]


def parse_length(value: Optional[str]) -> Optional[Tuple[float, str]]:
    """Return (pixels, unit) for absolute CSS units, or None when relative."""
    if value is None:
        return None
    text = value.strip().lower()
    match = re.fullmatch(r"([0-9]+(?:\.[0-9]+)?)\s*(px|pt|pc|in|cm|mm)?", text)
    if not match:
        return None
    number = float(match.group(1))
    unit = match.group(2) or ""
    factors = {"": 1.0, "px": 1.0, "pt": 96.0 / 72.0, "pc": 16.0, "in": 96.0, "cm": 96.0 / 2.54, "mm": 96.0 / 25.4}
    return number * factors[unit], unit


def parse_view_box(value: Optional[str]) -> Optional[Tuple[float, float, float, float]]:
    if not value:
        return None
    parts = re.split(r"[\s,]+", value.strip())
    if len(parts) != 4:
        return None
    try:
        numbers = tuple(float(part) for part in parts)
    except ValueError:
        return None
    if numbers[2] <= 0 or numbers[3] <= 0:
        return None
    return numbers  # type: ignore[return-value]


def format_number(value: float) -> str:
    return str(int(round(value)))


def element_text(element: ElementTree.Element) -> str:
    return "".join(element.itertext()).strip()


def direct_children(root: ElementTree.Element, name: str) -> List[ElementTree.Element]:
    return [child for child in root if split_tag(child.tag)[1] == name]


def parse_style_declarations(value: str) -> Iterable[Tuple[str, str]]:
    for declaration in value.split(";"):
        if ":" not in declaration:
            continue
        property_name, property_value = declaration.split(":", 1)
        yield property_name.strip().lower(), property_value.strip()


def validate_file_conventions(path: str, raw: bytes) -> List[Finding]:
    """Check file-level rules that cannot be seen in the parsed element tree."""
    findings: List[Finding] = []
    if b"\r" in raw:
        findings.append(
            Finding(
                "error",
                "E070",
                "SVG XML must use LF (0x0A) line endings; CR bytes were found",
                path,
            )
        )

    prefix = raw[:512].decode("utf-8", errors="replace")
    declaration = XML_DECL_RE.match(prefix)
    if declaration and not NORMALIZED_XML_DECL_RE.match(prefix):
        findings.append(
            Finding(
                "warning",
                "W071",
                'XML declaration should be <?xml version="1.0" encoding="UTF-8"?>',
                path,
            )
        )

    suffix = Path(path).suffix.lower()
    if suffix not in (".svg", ".svgz"):
        findings.append(
            Finding(
                "error",
                "E072",
                "BIMI logo file must use the .svg extension (.svgz only for gzip-compressed SVG)",
                path,
            )
        )
    elif suffix == ".svgz":
        findings.append(
            Finding(
                "warning",
                "W072",
                "SVGZ cannot be preflighted as uncompressed bytes; validate the decompressed SVG",
                path,
            )
        )
    return findings


def validate_tree(
    root: ElementTree.Element,
    *,
    byte_size: Optional[int] = None,
    max_bytes: int = DEFAULT_MAX_BYTES,
    profile: str = "generic",
) -> List[Finding]:
    findings: List[Finding] = []
    if byte_size is not None and byte_size > max_bytes:
        findings.append(
            Finding(
                "error",
                "E050",
                f"file is {byte_size} bytes; BIMI SVG files should not exceed {max_bytes} bytes uncompressed",
                "svg",
            )
        )

    namespace, name = split_tag(root.tag)
    if namespace != SVG_NS or name != "svg":
        findings.append(
            Finding("error", "E010", "root element must be <svg> in the SVG namespace", "svg")
        )
        return findings

    _check_root(root, findings, profile)
    _check_title_desc(root, findings)
    _check_elements(root, findings)
    _check_references(root, findings)
    _check_colors(root, findings)
    return findings


def _check_root(
    root: ElementTree.Element, findings: List[Finding], profile: str
) -> None:
    version = root.get("version")
    if version != "1.2":
        findings.append(
            Finding("error", "E011", 'root version must be "1.2" for SVG Tiny PS', "svg")
        )
    base_profile = root.get("baseProfile")
    if base_profile != "tiny-ps":
        findings.append(
            Finding(
                "error",
                "E012",
                'root baseProfile must be "tiny-ps" for SVG Tiny PS',
                "svg",
            )
        )
    for attribute in ("x", "y"):
        if root.get(attribute) is not None:
            findings.append(
                Finding(
                    "error",
                    "E013",
                    f'root {attribute}= is not allowed in SVG Tiny PS; use viewBox positioning',
                    "svg",
                )
            )

    width = parse_length(root.get("width"))
    height = parse_length(root.get("height"))
    view_box = parse_view_box(root.get("viewBox"))
    if root.get("viewBox") is not None and view_box is None:
        findings.append(
            Finding("error", "E014", "viewBox must contain four numbers with positive width and height", "svg")
        )

    if profile == "gmail":
        _check_gmail_dimensions(root, findings)
    else:
        if width is None:
            findings.append(
                Finding(
                    "warning",
                    "W002",
                    "width should be an absolute pixel size for predictable rendering",
                    "svg",
                )
            )
        if height is None:
            findings.append(
                Finding(
                    "warning",
                    "W002",
                    "height should be an absolute pixel size for predictable rendering",
                    "svg",
                )
            )

    _check_square(root, findings, width, height, view_box)
    if not direct_children(root, "desc"):
        findings.append(
            Finding(
                "warning",
                "W011",
                "<desc> is recommended for accessibility and file metadata",
                "svg",
            )
        )


def _check_gmail_dimensions(root: ElementTree.Element, findings: List[Finding]) -> None:
    for attribute, parsed in (("width", parse_length(root.get("width"))), ("height", parse_length(root.get("height")))):
        raw = root.get(attribute)
        if raw is None or parsed is None:
            findings.append(
                Finding(
                    "error",
                    "E060",
                    f'Gmail requires absolute {attribute} in pixels (example: {attribute}="96")',
                    "svg",
                )
            )
            continue
        if parsed[0] < GMAIL_MIN_PIXELS:
            found = format_number(parsed[0])
            findings.append(
                Finding(
                    "error",
                    "E060",
                    f"Gmail requires {attribute} of at least "
                    f"{GMAIL_MIN_PIXELS} pixels; found {found}",
                    "svg",
                )
            )
        elif parsed[1] not in ("", "px"):
            findings.append(
                Finding(
                    "error",
                    "E060",
                    f'Gmail requires {attribute} in absolute pixels, not "{parsed[1]}"',
                    "svg",
                )
            )


def _check_square(
    root: ElementTree.Element,
    findings: List[Finding],
    width: Optional[Tuple[float, str]],
    height: Optional[Tuple[float, str]],
    view_box: Optional[Tuple[float, float, float, float]],
) -> None:
    ratio: Optional[float] = None
    if width and height and height[0] > 0:
        ratio = width[0] / height[0]
    elif view_box and view_box[3] > 0:
        ratio = view_box[2] / view_box[3]
    if ratio is not None and abs(ratio - 1.0) > 0.01:
        findings.append(
            Finding(
                "warning",
                "W003",
                f"artwork is not square (aspect ratio {ratio:.2f}); "
                "receivers crop or pad into square or circular slots",
                "svg",
            )
        )


def _check_title_desc(root: ElementTree.Element, findings: List[Finding]) -> None:
    titles = direct_children(root, "title")
    if not titles:
        findings.append(
            Finding("error", "E020", "a non-empty <title> is required", "svg")
        )
    elif len(titles) > 1:
        findings.append(
            Finding("error", "E020", "<title> must appear exactly once", "svg")
        )
    else:
        text = element_text(titles[0])
        if not text:
            findings.append(Finding("error", "E020", "<title> must not be empty", "svg > title"))
        elif len(text) > 64:
            findings.append(
                Finding(
                    "warning",
                    "W001",
                    f"<title> is {len(text)} characters; keep it at 64 or fewer to limit file size",
                    "svg > title",
                )
            )

    descriptions = direct_children(root, "desc")
    if len(descriptions) > 1:
        findings.append(
            Finding("warning", "W011", "multiple <desc> elements add size; keep one", "svg")
        )
    for description in descriptions:
        if not element_text(description):
            findings.append(Finding("error", "E021", "<desc> must not be empty when present", "svg > desc"))


def _check_elements(root: ElementTree.Element, findings: List[Finding]) -> None:
    def walk(element: ElementTree.Element, path: str, depth: int) -> None:
        if depth > MAX_ELEMENT_DEPTH:
            findings.append(
                Finding(
                    "error",
                    "E033",
                    f"element nesting exceeds {MAX_ELEMENT_DEPTH} levels; simplify the artwork",
                    path,
                )
            )
            return
        namespace, name = split_tag(element.tag)
        current = f"{path} > {name}"

        if name == "metadata" and namespace == SVG_NS:
            if len(element):
                findings.append(
                    Finding(
                        "warning",
                        "W010",
                        "official SVG Tiny PS metadata is text-only; child elements may be rejected by the RNC schema",
                        current,
                    )
                )
            return

        if namespace != SVG_NS:
            if namespace in (SODIPODI_NS, INKSCAPE_NS):
                findings.append(
                    Finding(
                        "warning",
                        "W010",
                        f"editor element <{name}> adds size and is not part of SVG Tiny PS",
                        current,
                    )
                )
                return
            findings.append(
                Finding(
                    "error",
                    "E032",
                    f"element <{name}> is outside the SVG namespace and outside <metadata>",
                    current,
                )
            )
            return

        if name in DISALLOWED_SVG_ELEMENTS:
            findings.append(
                Finding("error", "E030", f"<{name}> is not allowed in SVG Tiny PS", current)
            )
        elif name not in ALLOWED_SVG_ELEMENTS:
            findings.append(
                Finding(
                    "error",
                    "E031",
                    f"<{name}> is not in the offline SVG Tiny PS allowlist; verify against the official RNC schema",
                    current,
                )
            )

        _check_attributes(element, findings, current)
        for child in element:
            walk(child, current, depth + 1)

    for child in root:
        walk(child, "svg", 1)


def _check_attributes(
    element: ElementTree.Element, findings: List[Finding], path: str
) -> None:
    for raw_name, value in element.attrib.items():
        namespace, name = split_tag(raw_name)
        if namespace and namespace not in (XLINK_NS, XML_NS):
            findings.append(
                Finding(
                    "warning",
                    "W010",
                    f"editor-specific attribute {name} adds size and is not part of SVG Tiny PS",
                    path,
                )
            )
            continue
        if namespace == XML_NS:
            continue
        lowered = name.lower()
        if lowered.startswith("on"):
            findings.append(
                Finding("error", "E041", f"event handler attribute {name} is not allowed", path)
            )
            continue
        if name in UNSUPPORTED_ATTRIBUTES:
            findings.append(
                Finding(
                    "error",
                    "E040",
                    f"{name}= is not supported in SVG Tiny PS",
                    path,
                )
            )
            continue
        if name in FIXED_ATTRIBUTE_VALUES:
            if value.strip().lower() != FIXED_ATTRIBUTE_VALUES[name].lower():
                findings.append(
                    Finding(
                        "error",
                        "E044",
                        f'{name}= must be "{FIXED_ATTRIBUTE_VALUES[name]}" when present',
                        path,
                    )
                )
            continue
        if name in ("href", "src"):
            if value.strip() and not value.strip().startswith("#"):
                findings.append(
                    Finding(
                        "error",
                        "E042",
                        f"{name}= must be a local fragment (#id); external references are not allowed",
                        path,
                    )
                )
            continue
        if lowered == "style":
            findings.append(
                Finding(
                    "warning",
                    "W016",
                    "style= is not listed in the SVG PS RNC; "
                    "prefer presentation attributes and verify with the official schema",
                    path,
                )
            )
            _check_css(value, findings, path)
        for reference in URL_RE.findall(value):
            if not reference.strip().startswith("#"):
                findings.append(
                    Finding(
                        "error",
                        "E043",
                        "CSS url() references must point to a local fragment (#id)",
                        path,
                    )
                )
        if "javascript:" in value.lower():
            findings.append(
                Finding("error", "E041", "javascript: URLs are not allowed", path)
            )

    text = element_text(element) if local_name(element.tag) == "style" else ""
    if text:
        _check_css(text, findings, path)


def _check_css(value: str, findings: List[Finding], path: str) -> None:
    if CSS_FORBIDDEN_RE.search(value):
        findings.append(
            Finding("error", "E043", "@import, expression(), and javascript: are not allowed in CSS", path)
        )
    for reference in URL_RE.findall(value):
        if not reference.strip().startswith("#"):
            findings.append(
                Finding("error", "E043", "CSS url() references must point to a local fragment (#id)", path)
            )


def _check_references(root: ElementTree.Element, findings: List[Finding]) -> None:
    identifiers = {
        element.get("id")
        for element in root.iter()
        if element.get("id")
    }
    missing: List[str] = []
    for element in root.iter():
        for name, value in element.attrib.items():
            _, attribute = split_tag(name)
            if attribute not in ("href", "src"):
                continue
            if value.startswith("#") and value[1:] not in identifiers:
                missing.append(value)
        for reference in URL_RE.findall(" ".join(element.attrib.values())):
            reference = reference.strip()
            if reference.startswith("#") and reference[1:] not in identifiers:
                missing.append(reference)
    for reference in sorted(set(missing)):
        findings.append(
            Finding(
                "error",
                "E045",
                f"local reference {reference} does not resolve to an element id",
                "svg",
            )
        )


def _check_colors(root: ElementTree.Element, findings: List[Finding]) -> None:
    colors = set()
    for element in root.iter():
        for name, value in element.attrib.items():
            if split_tag(name)[1] in COLOR_ATTRIBUTES:
                _add_color(colors, value)
            if split_tag(name)[1] == "style":
                for property_name, property_value in parse_style_declarations(value):
                    if property_name in COLOR_ATTRIBUTES:
                        _add_color(colors, property_value)
        if local_name(element.tag) == "style":
            for match in CSS_COLOR_RE.findall(element_text(element)):
                _add_color(colors, match)
    if len(colors) < 2:
        findings.append(
            Finding(
                "warning",
                "W004",
                "SVG Tiny PS expects at least two rendered colors; verify the logo has sufficient contrast",
                "svg",
            )
        )


def _add_color(colors: set, value: str) -> None:
    normalized = value.strip().lower()
    if not normalized or normalized in IGNORED_COLORS or normalized.startswith("url("):
        return
    colors.add(normalized)


def serialize_svg(root: ElementTree.Element) -> bytes:
    ElementTree.register_namespace("", SVG_NS)
    ElementTree.register_namespace("xlink", XLINK_NS)
    data = ElementTree.tostring(
        root, encoding="utf-8", xml_declaration=True, short_empty_elements=True
    )
    return data if data.endswith(b"\n") else data + b"\n"


def errors(findings: Sequence[Finding]) -> List[Finding]:
    return [finding for finding in findings if finding.severity == "error"]


def warnings(findings: Sequence[Finding]) -> List[Finding]:
    return [finding for finding in findings if finding.severity == "warning"]
