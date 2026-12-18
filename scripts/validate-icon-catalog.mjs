#!/usr/bin/env node
// Offline validation for config/diagram-icons.json. No network access.
// Wired into scripts/test-package.sh so package checks always cover the
// committed catalog.

import { readFileSync } from "node:fs";
import { join } from "node:path";

const ROOT = new URL("../", import.meta.url).pathname;
const CATALOG = join(ROOT, "config", "diagram-icons.json");

// Topics that must exist with a selected candidate. Includes the user-facing
// concepts and concrete services that have several icons across tools.
const REQUIRED_TOPICS = [
  "api-gateway",
  "serverless",
  "firewall",
  "load-balancer",
  "server",
  "aws",
  "azure",
  "gcp",
  "aws-lambda",
  "aws-api-gateway",
  "azure-functions",
  "gcp-cloud-functions",
];

// Mermaid codes must be documented: gcp names come from the Iconify gcp
// collection and fa codes from the Mermaid docs table. aws:/azure: codes can
// not be verified, so no icon may use them.
const MERMAID_CODE_PATTERN = /^(gcp|fa):[a-z0-9-]+$/;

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

if (catalog.schemaVersion !== "2.0.0") {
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
if (!catalog.policy?.usableOnly) {
  fail("policy.usableOnly must document the usable-reference rule");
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

// --- draw.io libraries ------------------------------------------------------

const drawioIds = new Set();
for (const library of catalog.drawioLibraries ?? []) {
  if (!library.id || drawioIds.has(library.id)) fail(`draw.io set id missing or duplicated: ${library.id}`);
  drawioIds.add(library.id);
  if (!isHttpsUrl(library.pageUrl)) fail(`draw.io set ${library.id}: pageUrl is not https`);
  if (library.libraryUrl !== null && !isHttpsUrl(library.libraryUrl)) {
    fail(`draw.io set ${library.id}: libraryUrl must be an https URL or null`);
  }
  if (library.openInDrawio !== null && !isHttpsUrl(library.openInDrawio)) {
    fail(`draw.io set ${library.id}: openInDrawio must be an https URL or null`);
  }
  if (!library.license) fail(`draw.io set ${library.id}: missing license`);
}
if ((catalog.drawioLibraries ?? []).length < 1000) {
  fail(`expected at least 1000 draw.io sets, found ${catalog.drawioLibraries.length}`);
}

// --- icons ------------------------------------------------------------------

const iconsById = new Map();
let mermaidGcp = 0;
let mermaidFa = 0;
let d2Usage = 0;
let drawioUsage = 0;
const providerCounts = {};

for (const icon of catalog.icons ?? []) {
  if (!icon.id || iconsById.has(icon.id)) fail(`icon id missing or duplicated: ${icon.id ?? "(none)"}`);
  iconsById.set(icon.id, icon);
  if (!icon.name) fail(`${icon.id}: missing name`);
  if (!icon.provider) fail(`${icon.id}: missing provider`);
  providerCounts[icon.provider] = (providerCounts[icon.provider] ?? 0) + 1;
  if (!Array.isArray(icon.topics) || icon.topics.length === 0) fail(`${icon.id}: no topics`);
  if (!Array.isArray(icon.tags) || icon.tags.length === 0) fail(`${icon.id}: no tags`);
  for (const topic of icon.topics ?? []) {
    if (typeof topic !== "string" || topic !== topic.toLowerCase()) {
      fail(`${icon.id}: topic not lowercase: ${topic}`);
    }
  }

  if (icon.assetUrl !== undefined && !isHttpsUrl(icon.assetUrl)) {
    fail(`${icon.id}: assetUrl must be an https URL`);
  }
  if (icon.accessibility?.usable !== true) {
    fail(`${icon.id}: accessibility.usable must be true (only usable references ship)`);
  }
  const reference = icon.accessibility?.reference;
  if (reference !== "url" && reference !== "code") {
    fail(`${icon.id}: accessibility.reference must be url or code`);
  }

  if (icon.tool === "d2") {
    if (!icon.usage?.d2) fail(`${icon.id}: d2 icon without usage.d2`);
    else d2Usage += 1;
  } else if (icon.tool === "mermaid") {
    const code = icon.usage?.mermaid;
    if (!code) {
      fail(`${icon.id}: mermaid icon without usage.mermaid`);
    } else if (!MERMAID_CODE_PATTERN.test(code.replace(/^icon: "/, "").replace(/"$/, ""))) {
      fail(`${icon.id}: unverifiable mermaid code: ${code}`);
    } else if (code.includes("gcp:")) {
      mermaidGcp += 1;
    } else if (code.includes("fa:")) {
      mermaidFa += 1;
    }
  } else if (icon.tool === "drawio") {
    if (!icon.usage?.drawioLibrary || !icon.usage?.drawioAsset) {
      fail(`${icon.id}: drawio icon without usage.drawioLibrary/drawioAsset`);
    } else {
      drawioUsage += 1;
    }
  } else {
    fail(`${icon.id}: unknown tool: ${icon.tool}`);
  }

  // A URL reference must carry an asset URL; a code reference must carry a code.
  if (reference === "url" && !isHttpsUrl(icon.assetUrl)) {
    fail(`${icon.id}: url reference without https assetUrl`);
  }
}

if (iconsById.size < 1000) {
  fail(`catalog has only ${iconsById.size} icons`);
}
if (mermaidGcp !== 221) fail(`expected 221 mermaid gcp icons, found ${mermaidGcp}`);
if (mermaidFa !== 164) fail(`expected 164 mermaid font-awesome icons, found ${mermaidFa}`);
if (d2Usage !== (catalog.icons ?? []).filter((icon) => icon.tool === "d2").length) {
  fail("some d2 icons are missing usage.d2");
}
if (drawioUsage === 0) fail("no usable draw.io icons");
if (!(catalog.icons ?? []).some((icon) => icon.usage?.iconify === "gcp:api")) {
  fail("mermaid gcp pack is missing the documented gcp:api icon");
}
for (const [provider, minimum] of [["aws", 500], ["azure", 200], ["gcp", 300]]) {
  if ((providerCounts[provider] ?? 0) < minimum) {
    fail(`provider ${provider}: expected at least ${minimum} icons, found ${providerCounts[provider] ?? 0}`);
  }
}

// --- topics -----------------------------------------------------------------

const topics = catalog.topics ?? {};
for (const [key, topic] of Object.entries(topics)) {
  if (topic.strategy !== "first-accessible") fail(`topic ${key}: strategy must be first-accessible`);
  if (!Array.isArray(topic.candidates) || topic.candidates.length === 0) {
    fail(`topic ${key}: no candidates`);
    continue;
  }
  const seen = new Set();
  for (const candidate of topic.candidates) {
    if (seen.has(candidate.iconId)) fail(`topic ${key}: duplicate candidate ${candidate.iconId}`);
    seen.add(candidate.iconId);
    if (!iconsById.has(candidate.iconId)) fail(`topic ${key}: unknown icon ${candidate.iconId}`);
    if (candidate.via === "url") {
      if (!isHttpsUrl(candidate.assetUrl)) fail(`topic ${key}: ${candidate.iconId} has no accessible URL`);
    } else if (candidate.via === "code") {
      const code = (candidate.code ?? "").replace(/^icon: "/, "").replace(/"$/, "");
      if (!MERMAID_CODE_PATTERN.test(code)) {
        fail(`topic ${key}: ${candidate.iconId} has an unverifiable code`);
      }
    } else {
      fail(`topic ${key}: ${candidate.iconId} has no usable reference`);
    }
  }
  if (topic.selected !== topic.candidates[0].iconId) {
    fail(`topic ${key}: selected must be the first candidate`);
  }
}

for (const key of REQUIRED_TOPICS) {
  if (!topics[key]) fail(`required topic missing: ${key}`);
  else if (!topics[key].selected) fail(`required topic has no selected icon: ${key}`);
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
    `${Object.keys(topics).length} topics, ${catalog.drawioLibraries.length} draw.io sets, ` +
    `${catalog.sources.length} sources`,
);
