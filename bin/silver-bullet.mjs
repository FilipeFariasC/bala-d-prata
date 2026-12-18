#!/usr/bin/env node

import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { join } from "node:path";

const packageRoot = fileURLToPath(new URL("../", import.meta.url));
const packageJson = JSON.parse(readFileSync(join(packageRoot, "package.json"), "utf8"));
const cliPath = join(packageRoot, "install.sh");
const args = process.argv.slice(2);

function usage() {
  process.stdout.write(`Usage: silver-bullet <command> [options]

Install Bala D. Prata OpenCode artifacts.

Commands:
  init [options]       Install into ./.opencode in the current project.
  install [options]    Pass through to the canonical installer.
  uninstall [options]  Remove manifest-owned artifacts from the selected scope.
  clean [options]      Remove manifest-owned dangling symlinks.
  check                Run offline repository/package checks.
  help                 Show this help.

Options are passed through to install.sh. \`init\` defaults to --project and
--copy. Use --link only when you understand where the symlink will point.

Examples:
  silver-bullet init
  silver-bullet install --global
  silver-bullet uninstall --project
  npx @filipefariasc/silver-bullet init
`);
}

function fail(message) {
  process.stderr.write(`silver-bullet: ${message}\n`);
  process.exit(2);
}

function runInstaller(argv) {
  const result = spawnSync("sh", [cliPath, ...argv], { stdio: "inherit" });
  process.exit(result.status ?? 1);
}

function hasFlag(argv, ...flags) {
  return argv.some((arg) => flags.includes(arg));
}

function runChecks() {
  const script = join(packageRoot, "scripts", "test-package.sh");
  const result = spawnSync("sh", [script], { stdio: "inherit" });
  process.exit(result.status ?? 1);
}

if (!args.length || args[0] === "-h" || args[0] === "--help" || args[0] === "help") {
  usage();
  process.exit(0);
}

const [command, ...rest] = args;

switch (command) {
  case "--version":
  case "-V":
    process.stdout.write(`${packageJson.version}\n`);
    process.exit(0);
    break;
  case "init": {
    if (hasFlag(rest, "--global")) {
      fail("init installs into the current project; use install --global instead");
    }
    if (!hasFlag(rest, "--copy", "--link")) {
      rest.unshift("--copy");
    }
    if (!hasFlag(rest, "--project")) {
      rest.unshift("--project");
    }
    runInstaller(rest);
    break;
  }
  case "install": {
    if (!hasFlag(rest, "--copy", "--link")) {
      rest.unshift("--copy");
    }
    runInstaller(rest);
    break;
  }
  case "uninstall":
    runInstaller(["--uninstall", ...rest]);
    break;
  case "clean":
    runInstaller(["--clean", ...rest]);
    break;
  case "check":
    runChecks();
    break;
  default:
    fail(`unknown command: ${command}. Run silver-bullet help.`);
}
