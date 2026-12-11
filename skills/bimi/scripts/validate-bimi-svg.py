#!/usr/bin/env python3
"""Offline preflight validator for BIMI SVG Tiny PS artwork.

Checks the SVG Tiny PS structure, common security restrictions, file-level
conventions (LF endings, normalized XML declaration, .svg extension), size,
and optional Gmail dimension requirements. It does not replace the BIMI
Group's current RNC schema or mailbox-provider validators, and it does not
fetch URLs.

Usage:
  validate-bimi-svg.py [--profile generic|gmail] [--max-bytes N]
                       [--json] [--warnings-as-errors] FILE

Exit codes:
  0 valid, 1 invalid, 2 usage/environment error.
"""

from __future__ import annotations

import argparse
import json
import sys

from _bimi_svg import (
    DEFAULT_MAX_BYTES,
    Finding,
    SvgEnvironmentError,
    SvgError,
    errors,
    read_svg,
    validate_file_conventions,
    validate_tree,
    warnings,
)


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Offline BIMI SVG Tiny PS preflight validator.",
        epilog=(
            "This is not a certification. Validate with the current BIMI Group "
            "RNC schema and provider tools before publishing."
        ),
    )
    parser.add_argument("file", help="SVG file to validate")
    parser.add_argument(
        "--profile",
        choices=("generic", "gmail"),
        default="generic",
        help="generic checks (default) or Gmail's additional dimension rules",
    )
    parser.add_argument(
        "--max-bytes",
        type=int,
        default=DEFAULT_MAX_BYTES,
        help=f"maximum uncompressed size in bytes (default: {DEFAULT_MAX_BYTES})",
    )
    parser.add_argument("--json", action="store_true", help="emit machine-readable JSON")
    parser.add_argument(
        "--warnings-as-errors",
        action="store_true",
        help="treat warnings as failures",
    )
    return parser


def emit_parse_error(args: argparse.Namespace, exc: SvgError, *, exit_code: int) -> int:
    if args.json:
        print(
            json.dumps(
                {
                    "file": args.file,
                    "valid": False,
                    "findings": [Finding("error", "E001", str(exc), args.file).__dict__],
                },
                indent=2,
            )
        )
    else:
        print(f"BIMI SVG preflight: {args.file}")
        print(f"  error [E001] {exc}")
        print("Result: INVALID (1 error, 0 warnings)")
    return exit_code


def main(argv: list[str]) -> int:
    args = build_parser().parse_args(argv)
    if args.max_bytes <= 0:
        print("Error: --max-bytes must be positive", file=sys.stderr)
        return 2

    try:
        root, raw = read_svg(args.file)
    except SvgEnvironmentError as exc:
        return emit_parse_error(args, exc, exit_code=2)
    except SvgError as exc:
        return emit_parse_error(args, exc, exit_code=1)

    findings = validate_file_conventions(args.file, raw)
    findings.extend(
        validate_tree(root, byte_size=len(raw), max_bytes=args.max_bytes, profile=args.profile)
    )
    error_count = len(errors(findings))
    warning_count = len(warnings(findings))
    failed = error_count > 0 or (args.warnings_as_errors and warning_count > 0)
    valid = not failed

    if args.json:
        print(
            json.dumps(
                {
                    "file": args.file,
                    "valid": valid,
                    "profile": args.profile,
                    "bytes": len(raw),
                    "errors": error_count,
                    "warnings": warning_count,
                    "findings": [finding.__dict__ for finding in findings],
                },
                indent=2,
            )
        )
    else:
        print(f"BIMI SVG preflight: {args.file}")
        for finding in findings:
            print(f"  {finding.format()}")
        verdict = "VALID" if valid else "INVALID"
        print(f"Result: {verdict} ({error_count} errors, {warning_count} warnings)")
        if not failed:
            print("Note: preflight only; confirm with the current BIMI Group RNC schema and provider validators.")
    return 0 if valid else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
