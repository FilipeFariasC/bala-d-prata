#!/usr/bin/env node
// Offline validation for config/diagram-icons.json. No network access.
// Wired into scripts/test-package.sh so package checks always cover the
// committed catalog.

import { readFileSync } from "node:fs";
import { join } from "node:path";

const ROOT = new URL("../", import.meta.url).pathname;
const CATALOG = join(ROOT, "config", "diagram-icons.json");

const REQUIRED_TOPICS = [
  "api-gateway",
  "serverless",
  "firewall",
  "load-balancer",
  "server",
  "aws",
  "azure",
  "gcp",
];

const problems = [];
function fail(message) {
  problems.push(message);
}

function isHttpsUrl(value) {
  return typeof value === "string" && value.startsWith("https://");
}

function isIsoDate(value) {
  return typeof value === "string" && !Number.isNaN(Date.parse(value));
}

// --- parse -----------------------------------------------------------------

let catalog;
try {
  catalog = JSON.parse(readFileSync(CATALOG, "utf8"));
} catch (error) {
  console.error(`FAIL: cannot parse ${CATALOG}: ${error.message}`);
  process.exit(1);
}

// --- header and policy ------------------------------------------------------

if (catalog.schemaVersion !== "1.0.0") {
  fail(`unexpected schemaVersion: ${catalog.schemaVersion}`);
}
if (!isIsoDate(catalog.generatedAt)) {
  fail("generatedAt is not a date");
}
if (catalog.policy?.assets !== "remote-urls-only") {
  fail("policy.assets must be remote-urls-only");
}
if (catalog.policy?.iconFilesBundled !== false) {
  fail("policy.iconFilesBundled must be false");
}

// --- sources ----------------------------------------------------------------

const sourceIds = new Set();
for (const source of catalog.sources ?? []) {
  if (!source.id || sourceIds.has(source.id)) fail(`source id missing or duplicated: ${source.id}`);
  sourceIds.add(source.id);
  if (!isHttpsUrl(source.url)) fail(`source ${source.id}: url is not https`);
  if (!isIsoDate(source.retrievedAt)) fail(`source ${source.id}: retrievedAt is not a date`);
  if (!source.license) fail(`source ${source.id}: missing license`);
}

// --- icon sets --------------------------------------------------------------

const setIds = new Set();
for (const set of catalog.iconSets ?? []) {
  if (!set.id || setIds.has(set.id)) fail(`icon set id missing or duplicated: ${set.id}`);
  setIds.add(set.id);
  if (!Array.isArray(set.sources) || set.sources.some((id) => !sourceIds.has(id))) {
    fail(`icon set ${set.id}: unknown source reference`);
  }
}

// --- icons ------------------------------------------------------------------

const ids = new Set();
let cloudCounts = { aws: 0, azure: 0, gcp: 0 };
let mermaidGcp = 0;
let mermaidFa = 0;
let d2Usage = 0;

for (const icon of catalog.icons ?? []) {
  if (!icon.id || ids.has(icon.id)) fail(`icon id missing or duplicated: ${icon.id ?? "(none)"}`);
  ids.add(icon.id);
  if (!icon.name) fail(`${icon.id}: missing name`);
  if (!icon.provider) fail(`${icon.id}: missing provider`);
  if (!isHttpsUrl(icon.assetUrl)) fail(`${icon.id}: assetUrl must be an https URL`);
  if (!Array.isArray(icon.topics) || icon.topics.length === 0) fail(`${icon.id}: no topics`);
  if (!Array.isArray(icon.tags) || icon.tags.length === 0) fail(`${icon.id}: no tags`);
  for (const topic of icon.topics ?? []) {
    if (typeof topic !== "string" || topic !== topic.toLowerCase()) {
      fail(`${icon.id}: topic not lowercase: ${topic}`);
    }
  }
  for (const topic of icon.topics ?? []) {
    if (topic in cloudCounts) cloudCounts[topic] += 1;
  }
  if (icon.tool === "mermaid") {
    if (!icon.usage?.mermaid) fail(`${icon.id}: mermaid icon without usage.mermaid`);
    else if (icon.usage.mermaid.startsWith('icon: "gcp:')) mermaidGcp += 1;
    else if (icon.usage.mermaid.startsWith('icon: "fa:')) mermaidFa += 1;
  }
  if (icon.tool === "d2" && icon.usage?.d2) d2Usage += 1;
}

if ((catalog.icons ?? []).length < 1000) {
  fail(`catalog has only ${catalog.icons.length} icons`);
}

// The Mermaid docs cross-check: gcp:api is the documented example code and the
// Font Awesome count is documented as 164 supported icons.
if (mermaidGcp !== 221) fail(`expected 221 mermaid gcp icons, found ${mermaidGcp}`);
if (mermaidFa !== 164) fail(`expected 164 mermaid font-awesome icons, found ${mermaidFa}`);
if (!(catalog.icons ?? []).some((icon) => icon.usage?.iconify === "gcp:api")) {
  fail("mermaid gcp pack is missing the documented gcp:api icon");
}
if (d2Usage !== (catalog.icons ?? []).filter((icon) => icon.tool === "d2").length) {
  fail("some d2 icons are missing usage.d2");
}

for (const [provider, minimum] of [["aws", 500], ["azure", 200], ["gcp", 300]]) {
  if (cloudCounts[provider] < minimum) {
    fail(`provider ${provider}: expected at least ${minimum} icons, found ${cloudCounts[provider]}`);
  }
}

// --- concepts ----------------------------------------------------------------

for (const topic of REQUIRED_TOPICS) {
  const count = catalog.concepts?.[topic]?.length ?? 0;
  if (count === 0) fail(`required topic has no icons: ${topic}`);
}

// --- policy: nothing local ---------------------------------------------------

const serialized = JSON.stringify(catalog);
for (const forbidden of ["file://", "data:image"]) {
  if (serialized.includes(forbidden)) fail(`catalog must not contain local/embedded assets: ${forbidden}`);
}

// --- report ------------------------------------------------------------------

if (problems.length > 0) {
  for (const problem of problems) {
    console.error(`FAIL: ${problem}`);
  }
  process.exit(1);
}

console.error(
  `OK: icon catalog valid — ${catalog.icons.length} icons, ` +
    `${Object.keys(catalog.concepts).length} topics, sources: ${catalog.sources.length}`,
);
