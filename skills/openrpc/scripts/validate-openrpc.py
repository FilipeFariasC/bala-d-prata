#!/usr/bin/env python3
"""Offline structural validator for OpenRPC 1.x documents.

No third-party dependencies and no network access. This validates document
structure, not every JSON Schema constraint against data, and does not fetch
external references.

Usage:
  validate-openrpc.py [--strict] [--require-discovery] [--warnings-as-errors] openrpc.json

Exit codes:
  0 valid, 1 invalid, 2 usage/environment error.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from typing import Any, Dict, List, Optional, Tuple
from urllib.parse import urlparse

OPENRPC_VERSION_RE = re.compile(r"^1\.[0-9]+\.[0-9]+(?:[-+][0-9A-Za-z.-]+)?$")
PARAM_STRUCTURES = {"by-name", "by-position", "either"}
CONTENT_DESCRIPTOR_COMPONENTS = {
    "schemas",
    "links",
    "errors",
    "examples",
    "examplePairings",
    "contentDescriptors",
    "tags",
}
ROOT_FIELDS = {
    "openrpc",
    "info",
    "externalDocs",
    "servers",
    "methods",
    "components",
    "$schema",
}


class DocumentError(Exception):
    """Raised when document cannot be read/parsed."""


class InvalidJsonError(DocumentError):
    """Raised for malformed JSON syntax."""


def parse_json(path: str) -> Tuple[Any, List[str]]:
    duplicate_keys: List[str] = []

    def hook(pairs: List[Tuple[str, Any]]) -> Dict[str, Any]:
        result: Dict[str, Any] = {}
        for key, value in pairs:
            if key in result:
                duplicate_keys.append(key)
            result[key] = value
        return result

    try:
        with open(path, "r", encoding="utf-8") as handle:
            document = json.load(handle, object_pairs_hook=hook)
    except OSError as exc:
        raise DocumentError(f"cannot read {path}: {exc}") from exc
    except json.JSONDecodeError as exc:
        raise InvalidJsonError(
            f"invalid JSON at line {exc.lineno}, column {exc.colno}: {exc.msg}"
        ) from exc
    return document, duplicate_keys


def join_path(prefix: str, part: Any) -> str:
    if isinstance(part, int):
        return f"{prefix}[{part}]"
    if "." in part or "[" in part:
        return f"{prefix}['{part}']"
    return f"{prefix}.{part}"


def is_str(value: Any) -> bool:
    return isinstance(value, str)


def is_nonempty_str(value: Any) -> bool:
    return isinstance(value, str) and bool(value.strip())


def is_bool(value: Any) -> bool:
    return isinstance(value, bool)


def is_int(value: Any) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def resolve_local_ref(root: Any, reference: str) -> Optional[Any]:
    if not reference.startswith("#/"):
        return None
    pointer = reference[2:]
    if not pointer:
        return root
    current = root
    for raw_token in pointer.split("/"):
        token = raw_token.replace("~1", "/").replace("~0", "~")
        if isinstance(current, list):
            if not token.isdigit():
                return None
            index = int(token)
            if index < 0 or index >= len(current):
                return None
            current = current[index]
        elif isinstance(current, dict):
            if token not in current:
                return None
            current = current[token]
        else:
            return None
    return current


class Validator:
    def __init__(self, root: Any, strict: bool) -> None:
        self.root = root
        self.strict = strict
        self.errors: List[str] = []
        self.warnings: List[str] = []
        self.method_names: set = set()
        self.error_codes: set = set()

    def error(self, pointer: str, message: str) -> None:
        self.errors.append(f"{pointer}: {message}")

    def warning(self, pointer: str, message: str) -> None:
        self.warnings.append(f"{pointer}: {message}")

    def check_unknown_fields(
        self,
        value: Any,
        pointer: str,
        allowed: set,
        context: str,
    ) -> None:
        if not isinstance(value, dict):
            return
        for key in value:
            if key.startswith("x-"):
                continue
            if key not in allowed:
                message = f"unsupported {context} field: {key}"
                if self.strict:
                    self.error(pointer, message)
                else:
                    self.warning(pointer, message)

    def check_string(
        self,
        value: Any,
        pointer: str,
        required: bool = False,
        allow_empty: bool = False,
        field: str = "value",
    ) -> bool:
        if value is None:
            if required:
                self.error(pointer, f"missing required {field}")
            return False
        if not is_str(value):
            self.error(pointer, f"{field} must be a string")
            return False
        if not allow_empty and not is_nonempty_str(value):
            self.error(pointer, f"{field} must be a non-empty string")
            return False
        return True

    def check_url(self, value: Any, pointer: str, required: bool = True) -> None:
        if value is None and not required:
            return
        if not self.check_string(value, pointer, required=required, field="url"):
            return
        parsed = urlparse(value)
        if not parsed.scheme or not parsed.netloc:
            self.error(pointer, "url must be an absolute HTTP(S) URL")

    def check_bool(
        self, value: Any, pointer: str, required: bool = False, field: str = "value"
    ) -> bool:
        if value is None:
            if required:
                self.error(pointer, f"missing required {field}")
            return False
        if not is_bool(value):
            self.error(pointer, f"{field} must be a boolean")
            return False
        return True

    def check_schema(self, value: Any, pointer: str) -> None:
        if is_bool(value):
            return
        if not isinstance(value, dict):
            self.error(pointer, "schema must be an object or boolean")
            return
        if "$ref" in value:
            self.check_ref(value.get("$ref"), join_path(pointer, "$ref"))
        if "type" in value:
            schema_type = value["type"]
            if is_str(schema_type):
                return
            if isinstance(schema_type, list) and all(is_str(item) for item in schema_type):
                return
            self.error(join_path(pointer, "type"), "type must be a string or string array")
        if "properties" in value and not isinstance(value["properties"], dict):
            self.error(join_path(pointer, "properties"), "properties must be an object")
        if "required" in value:
            required_fields = value["required"]
            if not isinstance(required_fields, list) or not all(
                is_str(item) for item in required_fields
            ):
                self.error(
                    join_path(pointer, "required"),
                    "required must be an array of strings",
                )

    def check_ref(self, value: Any, pointer: str) -> bool:
        if not self.check_string(value, pointer, required=True, field="$ref"):
            return False
        if not value.startswith("#/"):
            parsed = urlparse(value)
            if not parsed.scheme or not parsed.netloc:
                self.warning(
                    pointer,
                    "non-local $ref is not fetched by offline validator",
                )
            return True
        target = resolve_local_ref(self.root, value)
        if target is None:
            self.error(pointer, f"unresolved within-document reference: {value}")
            return False
        return True

    def check_ref_or_object(
        self,
        value: Any,
        pointer: str,
        object_validator: Any,
        object_label: str,
    ) -> None:
        if not isinstance(value, dict):
            self.error(pointer, f"{object_label} or reference expected")
            return
        if "$ref" in value:
            self.check_ref(value.get("$ref"), join_path(pointer, "$ref"))
            return
        object_validator(value, pointer)

    def check_content_descriptor(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "content descriptor must be an object")
            return
        self.check_string(value.get("name"), join_path(pointer, "name"), required=True, field="name")
        if "schema" not in value:
            self.error(join_path(pointer, "schema"), "missing required schema")
        else:
            self.check_schema(value["schema"], join_path(pointer, "schema"))
        if "required" in value and not is_bool(value["required"]):
            self.error(join_path(pointer, "required"), "required must be a boolean")
        if "deprecated" in value and not is_bool(value["deprecated"]):
            self.error(join_path(pointer, "deprecated"), "deprecated must be a boolean")
        self.check_unknown_fields(
            value,
            pointer,
            {"name", "description", "summary", "schema", "required", "deprecated"},
            "content descriptor",
        )

    def check_error_object(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "error must be an object")
            return
        code = value.get("code")
        if not is_int(code):
            self.error(join_path(pointer, "code"), "code must be an integer")
        elif code in self.error_codes:
            self.error(join_path(pointer, "code"), f"duplicate error code: {code}")
        elif -32768 <= code <= -32000:
            self.warning(
                join_path(pointer, "code"),
                "error code is in the reserved JSON-RPC range",
            )
        if is_int(code):
            self.error_codes.add(code)
        self.check_string(value.get("message"), join_path(pointer, "message"), required=True, field="message")
        self.check_unknown_fields(value, pointer, {"code", "message", "data"}, "error")

    def check_server(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "server must be an object")
            return
        self.check_url(value.get("url"), join_path(pointer, "url"), required=True)
        if "variables" in value:
            variables = value["variables"]
            if not isinstance(variables, dict):
                self.error(join_path(pointer, "variables"), "variables must be an object")
            else:
                for key, variable in variables.items():
                    variable_pointer = join_path(join_path(pointer, "variables"), key)
                    if not isinstance(variable, dict):
                        self.error(variable_pointer, "server variable must be an object")
                        continue
                    if "default" not in variable or not is_str(variable.get("default")):
                        self.error(
                            join_path(variable_pointer, "default"),
                            "server variable default must be a string",
                        )

    def check_info(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "info must be an object")
            return
        self.check_string(value.get("title"), join_path(pointer, "title"), required=True, field="title")
        self.check_string(value.get("version"), join_path(pointer, "version"), required=True, field="version")
        if "description" in value:
            self.check_string(value.get("description"), join_path(pointer, "description"), field="description")
        if "termsOfService" in value:
            self.check_url(value.get("termsOfService"), join_path(pointer, "termsOfService"), required=False)
        allowed = {"title", "description", "termsOfService", "version", "contact", "license"}
        self.check_unknown_fields(value, pointer, allowed, "info")

    def check_tag(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "tag must be an object")
            return
        if "$ref" in value:
            self.check_ref(value.get("$ref"), join_path(pointer, "$ref"))
            return
        self.check_string(value.get("name"), join_path(pointer, "name"), required=True, field="name")

    def check_example(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "example must be an object")
            return
        if "$ref" in value:
            self.check_ref(value.get("$ref"), join_path(pointer, "$ref"))
            return
        self.check_string(value.get("name"), join_path(pointer, "name"), required=True, field="name")
        if "value" not in value:
            self.error(join_path(pointer, "value"), "missing required example value")

    def check_example_pairing(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "example pairing must be an object")
            return
        if "$ref" in value:
            self.check_ref(value.get("$ref"), join_path(pointer, "$ref"))
            return
        self.check_string(value.get("name"), join_path(pointer, "name"), required=True, field="name")
        params = value.get("params")
        if not isinstance(params, list):
            self.error(join_path(pointer, "params"), "params must be an array")
        else:
            for index, example in enumerate(params):
                self.check_example(example, join_path(pointer, f"params[{index}]"))
        if "result" in value:
            self.check_example(value["result"], join_path(pointer, "result"))

    def check_link(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "link must be an object")
            return
        if "$ref" in value:
            self.check_ref(value.get("$ref"), join_path(pointer, "$ref"))
            return
        self.check_string(value.get("method"), join_path(pointer, "method"), field="method")
        if "server" in value:
            self.check_server(value["server"], join_path(pointer, "server"))

    def check_parameter(self, value: Any, pointer: str, name_registry: Dict[str, bool]) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "parameter must be an object")
            return
        if "$ref" in value:
            reference_pointer = join_path(pointer, "$ref")
            if self.check_ref(value.get("$ref"), reference_pointer):
                target = resolve_local_ref(self.root, value.get("$ref"))
                if isinstance(target, dict) and is_nonempty_str(target.get("name")):
                    name = target["name"]
                    required = bool(target.get("required", False))
                    if name in name_registry and name_registry[name] != required:
                        self.error(
                            join_path(pointer, "name"),
                            f"parameter {name} repeated with different required state",
                        )
                    elif name in name_registry:
                        self.error(join_path(pointer, "name"), f"duplicate parameter name: {name}")
                    else:
                        name_registry[name] = required
            return

        self.check_content_descriptor(value, pointer)
        name = value.get("name")
        if not is_nonempty_str(name):
            return
        required = bool(value.get("required", False))
        if name in name_registry:
            self.error(join_path(pointer, "name"), f"duplicate parameter name: {name}")
        else:
            name_registry[name] = required

    def check_method(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "method must be an object")
            return
        name = value.get("name")
        if not self.check_string(name, join_path(pointer, "name"), required=True, field="name"):
            return
        if name in self.method_names:
            self.error(join_path(pointer, "name"), f"duplicate method name: {name}")
        else:
            self.method_names.add(name)

        param_structure = value.get("paramStructure")
        if param_structure is not None and param_structure not in PARAM_STRUCTURES:
            self.error(
                join_path(pointer, "paramStructure"),
                "paramStructure must be by-name, by-position, or either",
            )

        params = value.get("params")
        if not isinstance(params, list):
            self.error(join_path(pointer, "params"), "params must be an array")
        else:
            names: Dict[str, bool] = {}
            seen_optional = False
            for index, parameter in enumerate(params):
                parameter_pointer = join_path(pointer, f"params[{index}]")
                self.check_parameter(parameter, parameter_pointer, names)
                if isinstance(parameter, dict) and not parameter.get("required", False):
                    seen_optional = True
                elif isinstance(parameter, dict) and parameter.get("required", False) and seen_optional:
                    self.error(
                        parameter_pointer,
                        "required parameter follows an optional parameter",
                    )

        if "result" in value:
            self.check_ref_or_object(
                value["result"],
                join_path(pointer, "result"),
                self.check_content_descriptor,
                "content descriptor",
            )

        errors = value.get("errors")
        if errors is not None:
            if not isinstance(errors, list):
                self.error(join_path(pointer, "errors"), "errors must be an array")
            else:
                for index, error in enumerate(errors):
                    self.check_ref_or_object(
                        error,
                        join_path(pointer, f"errors[{index}]"),
                        self.check_error_object,
                        "error object",
                    )

        if "servers" in value:
            servers = value["servers"]
            if not isinstance(servers, list):
                self.error(join_path(pointer, "servers"), "servers must be an array")
            else:
                for index, server in enumerate(servers):
                    self.check_server(server, join_path(pointer, f"servers[{index}]"))

        if "tags" in value:
            tags = value["tags"]
            if not isinstance(tags, list):
                self.error(join_path(pointer, "tags"), "tags must be an array")
            else:
                for index, tag in enumerate(tags):
                    self.check_ref_or_object(tag, join_path(pointer, f"tags[{index}]"), self.check_tag, "tag")

        if "examples" in value:
            examples = value["examples"]
            if not isinstance(examples, list):
                self.error(join_path(pointer, "examples"), "examples must be an array")
            else:
                for index, example in enumerate(examples):
                    self.check_ref_or_object(
                        example,
                        join_path(pointer, f"examples[{index}]"),
                        self.check_example_pairing,
                        "example pairing",
                    )

        if "links" in value:
            links = value["links"]
            if not isinstance(links, list):
                self.error(join_path(pointer, "links"), "links must be an array")
            else:
                for index, link in enumerate(links):
                    self.check_ref_or_object(
                        link,
                        join_path(pointer, f"links[{index}]"),
                        self.check_link,
                        "link",
                    )

        if "deprecated" in value and not is_bool(value["deprecated"]):
            self.error(join_path(pointer, "deprecated"), "deprecated must be a boolean")

        allowed = {
            "name",
            "description",
            "summary",
            "servers",
            "tags",
            "paramStructure",
            "params",
            "result",
            "errors",
            "links",
            "examples",
            "deprecated",
            "externalDocs",
        }
        self.check_unknown_fields(value, pointer, allowed, "method")

    def check_components(self, value: Any, pointer: str) -> None:
        if not isinstance(value, dict):
            self.error(pointer, "components must be an object")
            return
        self.check_unknown_fields(value, pointer, CONTENT_DESCRIPTOR_COMPONENTS, "components")
        for key in CONTENT_DESCRIPTOR_COMPONENTS:
            if key not in value:
                continue
            section = value[key]
            section_pointer = join_path(pointer, key)
            if not isinstance(section, dict):
                self.error(section_pointer, f"components.{key} must be an object")
                continue
            for name, item in section.items():
                item_pointer = join_path(section_pointer, name)
                if key == "schemas":
                    self.check_schema(item, item_pointer)
                elif key == "errors":
                    self.check_error_object(item, item_pointer)
                elif key == "contentDescriptors":
                    self.check_content_descriptor(item, item_pointer)
                elif key == "tags":
                    self.check_tag(item, item_pointer)
                elif key == "links":
                    self.check_link(item, item_pointer)
                elif key == "examplePairings":
                    self.check_example_pairing(item, item_pointer)
                elif key == "examples":
                    self.check_example(item, item_pointer)

    def validate(self) -> None:
        if not isinstance(self.root, dict):
            self.error("$", "OpenRPC document root must be an object")
            return
        self.check_unknown_fields(self.root, "$", ROOT_FIELDS, "root")

        version = self.root.get("openrpc")
        if not self.check_string(version, "$.openrpc", required=True, field="openrpc version"):
            pass
        elif not OPENRPC_VERSION_RE.match(version):
            self.error("$.openrpc", f"unsupported OpenRPC version: {version}; expected 1.x semantic version")

        info = self.root.get("info")
        if info is None:
            self.error("$.info", "missing required info object")
        else:
            self.check_info(info, "$.info")

        methods = self.root.get("methods")
        if methods is None:
            self.error("$.methods", "missing required methods array")
        elif not isinstance(methods, list):
            self.error("$.methods", "methods must be an array")
        else:
            for index, method in enumerate(methods):
                self.check_ref_or_object(
                    method,
                    f"$.methods[{index}]",
                    self.check_method,
                    "method object",
                )

        servers = self.root.get("servers")
        if servers is not None:
            if not isinstance(servers, list):
                self.error("$.servers", "servers must be an array")
            else:
                for index, server in enumerate(servers):
                    self.check_server(server, f"$.servers[{index}]")

        if "externalDocs" in self.root:
            docs = self.root["externalDocs"]
            docs_pointer = "$.externalDocs"
            if not isinstance(docs, dict):
                self.error(docs_pointer, "externalDocs must be an object")
            else:
                self.check_url(docs.get("url"), join_path(docs_pointer, "url"), required=True)

        if "components" in self.root:
            self.check_components(self.root["components"], "$.components")

        if "$schema" in self.root and not is_str(self.root["$schema"]):
            self.error("$.$schema", "$schema must be a string")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Offline structural validator for OpenRPC 1.x documents."
    )
    parser.add_argument("document", help="OpenRPC JSON document")
    parser.add_argument("--strict", action="store_true", help="treat unsupported fields as errors")
    parser.add_argument(
        "--require-discovery",
        action="store_true",
        help="require an rpc.discover method",
    )
    parser.add_argument(
        "--warnings-as-errors",
        action="store_true",
        help="fail when structural warnings are present",
    )
    args = parser.parse_args()

    try:
        document, duplicate_keys = parse_json(args.document)
    except InvalidJsonError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1
    except DocumentError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

    validator = Validator(document, args.strict)
    validator.validate()

    if duplicate_keys:
        unique_duplicates = ", ".join(sorted(set(duplicate_keys)))
        validator.errors.append(f"duplicate JSON object keys: {unique_duplicates}")

    if args.require_discovery:
        methods = document.get("methods") if isinstance(document, dict) else None
        names: List[str] = []
        if isinstance(methods, list):
            for method in methods:
                if isinstance(method, dict) and method.get("name") == "rpc.discover":
                    names.append(method["name"])
        if not names:
            validator.errors.append("required rpc.discover method is absent")

    for warning in validator.warnings:
        print(f"WARN: {warning}")

    if validator.warnings and args.warnings_as_errors:
        validator.errors.extend(f"warning promoted: {warning}" for warning in validator.warnings)

    if validator.errors:
        for error in validator.errors:
            print(f"ERROR: {error}")
        print(f"Invalid OpenRPC document: {args.document}")
        return 1

    print(f"Valid OpenRPC document: {args.document}")
    if validator.warnings:
        print(f"Warnings: {len(validator.warnings)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
