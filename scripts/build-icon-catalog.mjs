#!/usr/bin/env node
// Build config/diagram-icons.json by scraping public icon catalogs.
//
// The output contains metadata, codes, and remote URLs only. Icon files are
// never downloaded into the repository or embedded in the catalog.
//
// Sources:
//   - https://icons.d2lang.com/          D2 hosted icon library
//   - https://icons.diagrams.net/        Draw.io / diagrams.net icon libraries
//   - https://mermaid.ai/docs/icons/     Mermaid Chart icon pack docs
//   - https://api.iconify.design/        Iconify render API (asset URLs)
//   - https://cdn.jsdelivr.net/npm/@iconify-json/  Iconify collection JSON
//
// Requires network access. Run manually with `npm run catalog`, review the
// diff, and commit the generated catalog. Offline validation lives in
// scripts/validate-icon-catalog.mjs.
//
// Fetch caching (dev convenience; never committed): responses are cached in
// ${TMPDIR:-/tmp}/opencode/icon-catalog-cache keyed by URL. Set
// ICON_CATALOG_NO_CACHE=1 to bypass. Accessibility checks are never cached.

import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const ROOT = new URL("../", import.meta.url).pathname;
const OUTPUT = join(ROOT, "config", "diagram-icons.json");
const CACHE_DIR = join(tmpdir(), "opencode", "icon-catalog-cache");
const CACHE_ENABLED = process.env.ICON_CATALOG_NO_CACHE !== "1";

const retrievedAt = new Date().toISOString();

const URLS = {
  d2Icons: "https://icons.d2lang.com/",
  drawio: "https://icons.diagrams.net/",
  mermaidFa: "https://mermaid.ai/docs/icons/font-awesome",
  mermaidAws: "https://mermaid.ai/docs/icons/aws",
  mermaidAzure: "https://mermaid.ai/docs/icons/azure",
  mermaidGcp: "https://mermaid.ai/docs/icons/google-cloud-platform",
  iconifyApi: "https://api.iconify.design",
  iconifyJson: "https://cdn.jsdelivr.net/npm/@iconify-json",
  awsOfficial: "https://aws.amazon.com/pt/architecture/icons/",
  azureOfficial: "https://learn.microsoft.com/en-us/azure/architecture/icons/",
  gcpOfficial: "https://cloud.google.com/icons",
};

const USER_AGENT = "silver-bullet-catalog-builder/0.2";

function fail(message) {
  process.stderr.write(`build-icon-catalog: ${message}\n`);
  process.exit(1);
}

function log(message) {
  process.stderr.write(`${message}\n`);
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function sha1(value) {
  return createHash("sha1").update(value).digest("hex");
}

// ---------------------------------------------------------------------------
// HTTP with caching and bounded concurrency.
// ---------------------------------------------------------------------------

async function fetchText(url, label, { attempts = 3, timeoutMs = 60000 } = {}) {
  const cacheFile = join(CACHE_DIR, sha1(url));
  if (CACHE_ENABLED && existsSync(cacheFile)) {
    return readFileSync(cacheFile, "utf8");
  }
  let lastError;
  for (let attempt = 1; attempt <= attempts; attempt += 1) {
    try {
      const response = await fetch(url, {
        headers: { "user-agent": USER_AGENT },
        signal: AbortSignal.timeout(timeoutMs),
      });
      if (response.ok) {
        const text = await response.text();
        if (CACHE_ENABLED) {
          mkdirSync(CACHE_DIR, { recursive: true });
          writeFileSync(cacheFile, text);
        }
        return text;
      }
      // 5xx and 429 are usually transient; 4xx is not worth retrying.
      if (response.status < 500 && response.status !== 429) {
        fail(`${label}: HTTP ${response.status} for ${url}`);
      }
      lastError = `HTTP ${response.status}`;
      if (response.status === 429) {
        const retryAfter = Number(response.headers.get("retry-after"));
        await sleep(Number.isFinite(retryAfter) && retryAfter > 0 ? retryAfter * 1000 : attempt * 8000);
        continue;
      }
    } catch (error) {
      lastError = error.message;
    }
    await sleep(attempt * 1500);
  }
  fail(`${label}: failed after ${attempts} attempts (${lastError}) for ${url}`);
}

async function fetchJson(url, label, options) {
  return JSON.parse(await fetchText(url, label, options));
}

// Check whether a URL is reachable. HEAD first; GET with a range request as a
// fallback for servers that reject HEAD. Results are cached by URL for the run.
const urlChecks = new Map();

function checkUrl(url) {
  if (!urlChecks.has(url)) {
    urlChecks.set(url, performUrlCheck(url));
  }
  return urlChecks.get(url);
}

async function performUrlCheck(url) {
  const attempt = async (method) => {
    const response = await fetch(url, {
      method,
      headers: { "user-agent": USER_AGENT, ...(method === "GET" ? { range: "bytes=0-0" } : {}) },
      signal: AbortSignal.timeout(30000),
    });
    if (method === "GET") {
      await response.body?.cancel();
    }
    return response;
  };
  let lastError;
  for (let round = 1; round <= 6; round += 1) {
    try {
      let response = await attempt("HEAD");
      if ([403, 405, 501].includes(response.status)) {
        response = await attempt("GET");
      }
      if (response.ok || response.status === 206) {
        return { status: "accessible", httpStatus: response.status };
      }
      if (response.status === 404 || response.status === 410) {
        return { status: "unreachable", httpStatus: response.status };
      }
      // 429 and 5xx are throttling or transient errors: back off and retry.
      lastError = `HTTP ${response.status}`;
      const retryAfter = Number(response.headers.get("retry-after"));
      const backoffMs =
        Number.isFinite(retryAfter) && retryAfter > 0
          ? Math.min(retryAfter * 1000, 60000)
          : Math.min(2000 * 2 ** (round - 1), 30000) + Math.floor(Math.random() * 1000);
      await sleep(backoffMs);
    } catch (error) {
      lastError = error.message;
      await sleep(round * 1000);
    }
  }
  return { status: "transient-failure", httpStatus: null, error: lastError };
}

async function mapPool(items, limit, fn) {
  const results = new Array(items.length);
  let next = 0;
  async function worker() {
    while (next < items.length) {
      const index = next;
      next += 1;
      results[index] = await fn(items[index], index);
    }
  }
  await Promise.all(Array.from({ length: Math.min(limit, items.length) }, worker));
  return results;
}

// ---------------------------------------------------------------------------
// Shared helpers: slugs, display names, topic tagging.
// ---------------------------------------------------------------------------

function slug(value) {
  return (
    value
      .normalize("NFKD")
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "")
      .slice(0, 80) || "icon"
  );
}

function displayName(fileName) {
  return fileName
    .replace(/\.svg$/i, "")
    .replace(/_?light-bg(\s*copy)?$/i, "")
    .replace(/[-_]+/g, " ")
    .trim();
}

// Concept tagging rules over icon name, category, and pack. First match is the
// primary topic; every match is included.
const TOPIC_RULES = [
  ["api-gateway", /api gateway|api management|apigee|api endpoint|cloud endpoints|api analytics|api monetization|developer portal|api connections|api apps/i],
  ["serverless", /lambda|cloud functions|azure function|fargate|cloud run|app engine|serverless/i],
  ["firewall", /firewall|waf|web app firewall|security group|network security/i],
  ["load-balancer", /load balanc|elastic load|application gateway|traffic manager|front door|traffic director|app gateway/i],
  ["server", /\bserver\b|ec2|virtual machine|\bvm\b|vmware|compute engine|elastic compute|lightsail|outposts|elastic beanstalk|cloud9/i],
  ["containers", /container|docker|kubernetes|\beks\b|\bakc\b|\baks\b|\bgke\b|\bekc\b|fargate|registry|bottlerocket|openshift/i],
  ["database", /database|dynamodb|rds|redshift|aurora|neptune|documentdb|elasticsearch|opensearch|timestream|bigtable|spanner|firestore|datastore|memorystore|cassandra|sql|keyspace|ledger/i],
  ["storage", /storage|s3|blob|bucket|tape|backup|archive|efs|ebs|fsx|filestore|netapp|data ?lake/i],
  ["networking", /vpc|vpn|dns|cdn|route|gateway|network|interconnect|direct connect|expressroute|transit|cloudfront|cloud cdn|cloud nat|virtual network|wavelength|local zones|endpoint/i],
  ["security", /identity|access management|\biam\b|key vault|kms|secrets|cognito|directory|guardduty|inspector|macie|artifact|cloudhsm|sentinel|security center|defender|detective|policies|shield|certificat|key/i],
  ["messaging", /queue|\bsns\b|\bsqs\b|notification|event|pubsub|pub\/sub|kinesis|\bmq\b|service bus|kafka|messaging/i],
  ["observability", /monitor|cloudwatch|x-ray|xray|logging|trace|profiler|debugger|apm|observability|application insights/i],
  ["ai-ml", /\bai\b|machine learning|sagemaker|rekognition|textract|comprehend|translate|lex|automl|vision|speech|language|vertex|dataproc|dialog flow/i],
  ["analytics", /analytics|athena|quick ?sight|\bemr\b|glue|data pipeline|dataflow|bigquery|dataprep|data catalog|search/i],
  ["integration", /step function|workflow|orchestrat|integration|connector/i],
  ["management", /management|governance|cloudformation|terraform|control tower|systems manager|resource manager|advisor|budget|cost|billing|explorer/i],
  ["developer-tools", /code build|codebuild|codecommit|codepipeline|codedeploy|codestar|\bcli\b|\bsdk\b|\bide\b|cloud development|developer tool|studio|code/i],
  ["migration", /migration|transfer|datasync|migrate/i],
  ["iot", /iot|internet of things|freertos|greengrass/i],
  ["media", /media|video|elemental|chime/i],
  ["web", /app service|static web|web app|webjobs/i],
  ["mobile", /mobile|appstream|device farm|pinpoint/i],
  ["email", /email|\bses\b|workmail/i],
  ["user", /\buser|\bpeople\b|\bteam\b|\bgroup\b/i],
];

const FALLBACK_TOPIC = "dev-ecosystem";

const CONCEPT_LABELS = {
  "api-gateway": "API Gateway",
  "load-balancer": "Load Balancer",
  "ai-ml": "AI/ML",
  "developer-tools": "Developer Tools",
  "dev-ecosystem": "Developer Ecosystem",
};

const PROVIDER_NAMES = {
  aws: "AWS",
  azure: "Azure",
  gcp: "GCP",
  d2: "D2",
  drawio: "Draw.io",
  "font-awesome": "Font Awesome",
};

const PROVIDER_PREFIX = {
  aws: /^(Amazon|AWS)\s+/i,
  azure: /^(Azure|Microsoft)\s+/i,
  gcp: /^Google\s+/i,
};

const SERVICE_PROVIDERS = new Set(["aws", "azure", "gcp"]);

function conceptTopicsFor(name, category, pack) {
  const haystack = `${name} ${category ?? ""} ${pack}`;
  const topics = [];
  for (const [topic, pattern] of TOPIC_RULES) {
    if (pattern.test(haystack)) topics.push(topic);
  }
  return topics.length > 0 ? topics : [FALLBACK_TOPIC];
}

function serviceKeyFor(name, provider) {
  if (!SERVICE_PROVIDERS.has(provider)) return null;
  const cleaned = name
    .replace(/\([^)]*\)/g, " ")
    .replace(PROVIDER_PREFIX[provider] ?? /^$/, "")
    .trim();
  if (!cleaned) return null;
  return `${provider}-${slug(cleaned)}`;
}

function tagsFor(name, provider, pack) {
  const words = name
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .split("-")
    .filter((word) => word.length > 2 && !/^\d+$/.test(word));
  return [...new Set([provider, pack, ...words])].slice(0, 12);
}

// ---------------------------------------------------------------------------
// D2 hosted icons (https://icons.d2lang.com/).
// ---------------------------------------------------------------------------

const D2_PACK_PROVIDERS = { aws: "aws", azure: "azure", gcp: "gcp" };

function d2AssetUrl(iconPath) {
  // Verified against the hosted site: spaces must be %20; commas, ampersands,
  // and parentheses work literally in the path.
  return URLS.d2Icons + iconPath.replace(/ /g, "%20");
}

async function scrapeD2Icons() {
  const html = await fetchText(URLS.d2Icons, "d2 icons page", { timeoutMs: 120000 });
  const rawPaths = new Set();
  const clickPattern = /clickIcon\("([^"]+)"\)/g;
  let match;
  while ((match = clickPattern.exec(html)) !== null) {
    rawPaths.add(decodeURIComponent(match[1]));
  }
  if (rawPaths.size < 100) {
    fail(`d2 icons page: only ${rawPaths.size} icons found; page structure changed?`);
  }

  const icons = [];
  const packs = new Set();
  for (const iconPath of [...rawPaths].sort()) {
    const segments = iconPath.split("/");
    const pack = segments[0];
    packs.add(pack);
    const isCloud = pack in D2_PACK_PROVIDERS;
    const provider = isCloud ? D2_PACK_PROVIDERS[pack] : "d2";
    const category = isCloud && segments.length >= 3 ? segments[1] : pack;
    const name = displayName(segments[segments.length - 1]);
    const variant = /light-bg/i.test(segments[segments.length - 1]) ? "light-bg" : "default";

    icons.push({
      id: slug([pack, category, name, variant === "light-bg" ? "light" : ""].join(" ")),
      name,
      tool: "d2",
      pack,
      provider,
      category,
      variant,
      assetUrl: d2AssetUrl(iconPath),
      formats: ["svg"],
      topics: conceptTopicsFor(name, category, pack),
      tags: tagsFor(name, provider, pack),
      usage: { d2: `icon: "${d2AssetUrl(iconPath)}"`, d2PackPath: iconPath },
    });
  }
  return { icons, packs: [...packs].sort() };
}

// ---------------------------------------------------------------------------
// Mermaid icon packs.
// Mermaid codes are the usable reference (verified against the docs table or
// the Iconify collection). Asset URLs go through the Iconify render API.
// ---------------------------------------------------------------------------

async function fetchIconifyCollection(prefix) {
  const data = await fetchJson(`${URLS.iconifyJson}/${prefix}/icons.json`, `iconify-json ${prefix}`);
  return [...Object.keys(data.icons ?? {}), ...Object.keys(data.aliases ?? {})].sort();
}

async function scrapeMermaidGcp() {
  const names = await fetchIconifyCollection("gcp");
  if (names.length < 100) {
    fail(`iconify gcp collection: only ${names.length} icons`);
  }
  return names.map((name) => ({
    id: `mermaid-gcp-${slug(name)}`,
    name: name.replace(/[-_]+/g, " ").trim(),
    tool: "mermaid",
    pack: "gcp",
    provider: "gcp",
    category: "gcp",
    assetUrl: `${URLS.iconifyApi}/gcp/${name}.svg`,
    formats: ["svg"],
    topics: conceptTopicsFor(name, "gcp", "gcp"),
    tags: tagsFor(name, "gcp", "gcp"),
    usage: { mermaid: `icon: "gcp:${name}"`, iconify: `gcp:${name}` },
    codeVerified: true,
  }));
}

const FA6_CANDIDATES = ["fa6-solid", "fa6-regular", "fa6-brands"];

async function scrapeMermaidFontAwesome() {
  const html = (await fetchText(URLS.mermaidFa, "mermaid font-awesome docs")).replace(/&quot;/g, '"');
  const codes = new Set();
  const codePattern = /"fa:([a-z0-9-]+)"/g;
  let match;
  while ((match = codePattern.exec(html)) !== null) {
    if (match[1] !== "icon_code") codes.add(match[1]);
  }
  if (codes.size < 100) {
    fail(`mermaid font-awesome docs: only ${codes.size} icon codes found`);
  }

  const availability = {};
  for (const prefix of FA6_CANDIDATES) {
    availability[prefix] = new Set(await fetchIconifyCollection(prefix));
  }

  return [...codes].sort().map((code) => {
    const servingPrefix = FA6_CANDIDATES.find((prefix) => availability[prefix].has(code));
    return {
      id: `mermaid-fa-${slug(code)}`,
      name: code.replace(/[-_]+/g, " ").trim(),
      tool: "mermaid",
      pack: "fa",
      provider: "font-awesome",
      category: "fa",
      assetUrl: servingPrefix ? `${URLS.iconifyApi}/${servingPrefix}/${code}.svg` : null,
      formats: ["svg"],
      topics: conceptTopicsFor(code, "", "fa"),
      tags: tagsFor(code, "font-awesome", "fa"),
      usage: { mermaid: `icon: "fa:${code}"`, iconify: servingPrefix ? `${servingPrefix}:${code}` : null },
      codeVerified: true,
    };
  });
}

// ---------------------------------------------------------------------------
// Draw.io icon libraries (https://icons.diagrams.net/).
// Every set is indexed with its library URL; per-icon entries are scraped from
// the library XML for architecture-relevant sets only (see selection rule).
// ---------------------------------------------------------------------------

// Per-icon entries are scraped only for these sets: cloud, architecture,
// integration, network security, and device libraries. Social, emoji, weather,
// and generic fun sets stay in the catalog at set level only. Chosen from the
// full index at https://icons.diagrams.net/ and reviewed explicitly.
const DRAWIO_ICON_SET_SLUGS = new Set([
  // Azure
  "azure",
  "azure-additional-or-support",
  "azure-integration-services",
  "azure-illustrations",
  // Architecture, integration, and infrastructure
  "integration",
  "infrastructure",
  "generic",
  "others",
  "devices",
  "iot-devices",
  "kubernetes",
  "servers",
  "databases",
  // Networking
  "networking-icons-1",
  "internet-networking-and-communication-glyph-24",
  // Fortinet network security
  "fortinet-cloud",
  "fortinet-v2-secure-networking",
  "fortinet-v2-devices-and-verticals",
  "fortinet-v2-security-operations",
  "fortinet-generic-technology",
  "fortinet-generic-devices",
  "fortinet-generic-products",
  "fortinet-connector-devops_api",
  "fortinet-ot-and-iot",
  "fortinet-v2-ot-aware-security-fabric",
]);

function parseDrawioIndex(html) {
  const sets = [];
  let family = null;
  const token = /<h2>([^<]+)<\/h2>|<li><a href="\/sets\/([^"]+)">([^<]+)<\/a> <span class="n">(\d+)<\/span><\/li>/g;
  let match;
  while ((match = token.exec(html)) !== null) {
    if (match[1] !== undefined) {
      family = decodeEntities(match[1]);
      continue;
    }
    sets.push({
      slug: match[2],
      name: decodeEntities(match[3]),
      iconCount: Number(match[4]),
      family,
    });
  }
  if (sets.length < 1000) {
    fail(`draw.io index: only ${sets.length} sets found; page structure changed?`);
  }
  return sets;
}

function decodeEntities(value) {
  return value
    .replace(/&amp;/g, "&")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">");
}

function parseDrawioSetPage(html, setSlug) {
  const title = /<h1[^>]*>([^<]+)<\/h1>/.exec(html)?.[1]?.trim() ?? setSlug;
  const meta = /<div class="meta">([\s\S]*?)<\/div>/.exec(html)?.[1] ?? "";
  const iconCount = Number(/<b>(\d+)<\/b>\s*icons?/.exec(meta)?.[1] ?? 0);
  const license = /License:\s*<b>([^<]+)<\/b>/.exec(meta)?.[1]?.trim() ?? null;
  const author = /By <a href="([^"]+)"[^>]*>([^<]+)<\/a>/.exec(meta);
  const family = /Family:\s*([^<]+)</.exec(meta)?.[1]?.trim() ?? null;
  const libraryUrl = new RegExp(`https://icons\\.diagrams\\.net/libs/${setSlug}/[^"]+?/library\\.xml`).exec(html)?.[0] ?? null;
  return {
    title: decodeEntities(title),
    iconCount,
    license,
    author: author ? { name: decodeEntities(author[2]), url: author[1] } : null,
    family,
    libraryUrl,
  };
}

function parseDrawioLibrary(xml) {
  const start = xml.indexOf("<mxlibrary");
  if (start === -1) {
    fail("draw.io library: missing mxlibrary element");
  }
  const tagEnd = xml.indexOf(">", start);
  const jsonStart = xml.indexOf("[", tagEnd);
  const jsonEnd = xml.lastIndexOf("]");
  if (jsonStart === -1 || jsonEnd === -1) {
    fail("draw.io library: missing JSON payload");
  }
  const entries = JSON.parse(xml.slice(jsonStart, jsonEnd + 1));
  return entries
    .map((entry) => {
      const image = /image=([^;&"]+)/.exec(entry.xml ?? "")?.[1];
      return entry.title && image ? { title: entry.title, assetUrl: image } : null;
    })
    .filter(Boolean);
}

function drawioProviderFor(setName, title) {
  const haystack = `${setName} ${title}`;
  if (/\baws\b|amazon/i.test(haystack)) return "aws";
  if (/azure|microsoft/i.test(haystack)) return "azure";
  if (/google cloud|\bgcp\b/i.test(haystack)) return "gcp";
  return "drawio";
}

async function scrapeDrawioIcons() {
  const indexHtml = await fetchText(URLS.drawio, "draw.io index");
  const sets = parseDrawioIndex(indexHtml);
  log(`  draw.io index: ${sets.length} sets`);

  const setPages = await mapPool(sets, 3, async (set) => {
    const html = await fetchText(`${URLS.drawio}sets/${set.slug}`, `draw.io set ${set.slug}`);
    const parsed = parseDrawioSetPage(html, set.slug);
    return {
      ...set,
      ...parsed,
      iconCount: parsed.iconCount || set.iconCount,
      family: parsed.family ?? set.family,
      pageUrl: `${URLS.drawio}sets/${set.slug}`,
    };
  });

  const selected = setPages.filter((set) => DRAWIO_ICON_SET_SLUGS.has(set.slug));
  log(`  draw.io sets with per-icon entries: ${selected.length} of ${setPages.length}`);

  const selectedIcons = [];
  for (const set of selected) {
    if (!set.libraryUrl) {
      log(`  warning: ${set.title}: no library URL, skipped`);
      continue;
    }
    const xml = await fetchText(set.libraryUrl, `draw.io library ${set.slug}`, { attempts: 6 });
    const entries = parseDrawioLibrary(xml);
    for (const entry of entries) {
      const provider = drawioProviderFor(set.title, entry.title);
      selectedIcons.push({
        id: `drawio-${slug(set.slug)}-${slug(entry.title)}`,
        name: entry.title,
        tool: "drawio",
        pack: set.slug,
        provider,
        category: set.family ?? "drawio",
        assetUrl: entry.assetUrl,
        libraryUrl: set.libraryUrl,
        formats: ["svg"],
        topics: conceptTopicsFor(entry.title, set.title, set.slug),
        tags: tagsFor(entry.title, provider, set.slug),
        usage: {
          drawioLibrary: set.libraryUrl,
          drawioOpen: `https://app.diagrams.net/?splash=0&clibs=U${encodeURIComponent(set.libraryUrl)}`,
          drawioAsset: entry.assetUrl,
        },
      });
    }
  }
  log(`  draw.io per-icon entries: ${selectedIcons.length}`);

  return { sets: setPages, icons: selectedIcons };
}

// ---------------------------------------------------------------------------
// Accessibility: every kept reference must be an accessible URL or a
// documented code.
// ---------------------------------------------------------------------------

async function annotateAccessibility(icons, libraryUrls) {
  const assetUrls = [...new Set(icons.map((icon) => icon.assetUrl).filter(Boolean))];
  const allUrls = [...new Set([...assetUrls, ...libraryUrls])];
  log(`  checking ${assetUrls.length} asset URLs and ${libraryUrls.length} library URLs…`);

  // icons.diagrams.net and api.iconify.design throttle bursts (429), so their
  // checks run with low concurrency; d2lang is a static CDN and can take more.
  const HOST_LIMITS = {
    "icons.diagrams.net": 2,
    "icons.d2lang.com": 12,
    "api.iconify.design": 2,
  };
  const byOrigin = new Map();
  for (const url of allUrls) {
    const origin = new URL(url).origin;
    if (!byOrigin.has(origin)) byOrigin.set(origin, []);
    byOrigin.get(origin).push(url);
  }

  const results = new Map();
  let checked = 0;
  const reportProgress = () => {
    checked += 1;
    if (checked % 250 === 0) log(`    checked ${checked}/${allUrls.length} URLs…`);
  };
  await Promise.all(
    [...byOrigin].map(([origin, urls]) =>
      mapPool(urls, HOST_LIMITS[origin] ?? 6, async (url) => {
        results.set(url, await checkUrl(url));
        reportProgress();
      }),
    ),
  );

  const kept = [];
  let excluded = 0;
  let excludedLibrary = 0;
  let excludedAsset = 0;
  for (const icon of icons) {
    const asset = icon.assetUrl ? results.get(icon.assetUrl) : null;
    const library = icon.libraryUrl ? results.get(icon.libraryUrl) : null;
    const assetOk = asset?.status === "accessible";
    const libraryOk = library ? library.status === "accessible" : true;
    const usable = icon.codeVerified ? libraryOk : assetOk && libraryOk;
    const accessibility = {
      reference: icon.codeVerified ? "code" : "url",
      usable,
      assetStatus: asset?.status ?? "none",
      assetHttpStatus: asset?.httpStatus ?? null,
      checkedAt: retrievedAt,
    };
    if (!usable) {
      excluded += 1;
      if (!libraryOk) excludedLibrary += 1;
      else excludedAsset += 1;
      continue;
    }
    if (!assetOk) {
      // Keep the documented code; do not carry an unusable asset link.
      delete icon.assetUrl;
      if (icon.usage) delete icon.usage.iconify;
    }
    icon.accessibility = accessibility;
    kept.push(icon);
  }
  return {
    kept,
    excluded,
    excludedLibrary,
    excludedAsset,
    urlsChecked: allUrls.length,
    libraryResults: new Map(libraryUrls.map((url) => [url, results.get(url)])),
  };
}

// ---------------------------------------------------------------------------
// Topics: every topic (concept, provider, or service) becomes an ordered list
// of usable icon candidates. The first candidate is the one used.
// ---------------------------------------------------------------------------

const TOOL_RANK = { d2: 0, mermaid: 1, drawio: 2 };

function rankCandidate(topicKey, topicProvider, keyword) {
  return (icon) => {
    const providerMatch = topicProvider ? (icon.provider === topicProvider ? 0 : 1) : 0;
    const nameMatch = keyword && icon.name.toLowerCase().includes(keyword) ? 0 : 1;
    const tool = TOOL_RANK[icon.tool] ?? 9;
    const variant = icon.variant === "light-bg" ? 1 : 0;
    return [providerMatch, nameMatch, tool, variant];
  };
}

function compareRanks(a, b, idA, idB) {
  for (let index = 0; index < a.length; index += 1) {
    if (a[index] !== b[index]) return a[index] - b[index];
  }
  return idA.localeCompare(idB);
}

function buildTopics(icons, serviceLabels) {
  const byTopic = new Map();
  for (const icon of icons) {
    for (const topic of icon.topics) {
      if (!byTopic.has(topic)) byTopic.set(topic, []);
      byTopic.get(topic).push(icon);
    }
  }

  const topics = {};
  for (const key of [...byTopic.keys()].sort()) {
    const service = serviceLabels.get(key);
    const isProvider = key in PROVIDER_NAMES && !service;
    const provider = isProvider ? key : service?.provider ?? null;
    const keyword = service ? key.slice(service.provider.length + 1).replace(/-/g, " ") : key.replace(/-/g, " ");
    const rank = rankCandidate(key, provider, keyword);

    const candidates = byTopic
      .get(key)
      .slice()
      .sort((a, b) => compareRanks(rank(a), rank(b), a.id, b.id))
      .map((icon) => {
        const candidate = {
          iconId: icon.id,
          tool: icon.tool,
          provider: icon.provider,
          via: icon.accessibility.reference,
          assetUrl: icon.assetUrl ?? null,
          code: icon.usage?.mermaid ?? null,
          libraryUrl: icon.usage?.drawioLibrary ?? null,
        };
        return candidate;
      });

    topics[key] = {
      label: isProvider
        ? PROVIDER_NAMES[key]
        : service?.label ?? CONCEPT_LABELS[key] ?? key.replace(/-/g, " ").replace(/^\w/, (c) => c.toUpperCase()),
      kind: isProvider ? "provider" : service ? "service" : "concept",
      provider,
      strategy: "first-accessible",
      selected: candidates[0]?.iconId ?? null,
      candidates,
    };
  }
  return topics;
}

// ---------------------------------------------------------------------------
// Sources and icon-set metadata.
// ---------------------------------------------------------------------------

function buildSources() {
  const base = (id, name, url, license, notes, extra = {}) => ({
    id,
    name,
    url,
    retrievedAt,
    license,
    notes,
    ...extra,
  });
  return [
    base("d2-icons", "D2 hosted icon library", URLS.d2Icons,
      "various per pack; hosted free of charge by the D2 project for use in diagrams",
      "Hosts the official AWS, Azure, and GCP architecture icon packs plus generic packs (tech, essentials, infra, dev, social, emotions). Cloud provider icons remain governed by each provider's own terms."),
    base("drawio-icons", "Draw.io extra icon sets (icons.diagrams.net)", URLS.drawio,
      "per set; each library.xml header records the set license and author",
      "Extra icon libraries for diagrams.net / draw.io. Every set is listed with its library URL; per-icon asset URLs are scraped from the library XML."),
    base("aws-official", "AWS Architecture Icons (official)", URLS.awsOfficial,
      "AWS icon usage terms: use in diagrams and documentation without modification",
      "Official AWS icon set; the D2-hosted aws pack mirrors these icons with stable per-icon URLs.",
      { assetPackage: "Asset-Package hosted on d1.awsstatic.com; see the official page for the current download." }),
    base("azure-official", "Azure Architecture Icons (official)", URLS.azureOfficial,
      "Microsoft icon terms: copy, distribute, and display only for permitted uses (diagrams, training, documentation); no modification",
      "Official Azure icon set zip; the D2-hosted azure pack mirrors these icons with stable per-icon URLs.",
      { assetPackage: "https://arch-center.azureedge.net/icons/Azure_Public_Service_Icons_V25.zip" }),
    base("gcp-official", "Google Cloud Icons (official)", URLS.gcpOfficial,
      "Google Cloud icon terms apply to the official package",
      "Official GCP icon reference."),
    base("iconify-gcp", "Iconify gcp collection (Google Cloud Icons)", `${URLS.iconifyJson}/gcp/icons.json`,
      "Apache-2.0 (author: Google Cloud)",
      "Machine-readable collection behind Mermaid's gcp pack."),
    base("iconify-fa6", "Iconify Font Awesome 6 collections", `${URLS.iconifyJson}/fa6-solid/icons.json`,
      "Font Awesome Free icons are CC BY 4.0; check the Iconify collection metadata for exact terms",
      "Used only to resolve remote asset URLs for Mermaid's fa pack codes."),
    base("mermaid-docs-fa", "Mermaid Chart docs — Font Awesome icons", URLS.mermaidFa,
      "documentation reference; icons governed by Font Awesome licensing",
      "Enumerates the 164 Font Awesome icons supported by Mermaid's fa: pack."),
    base("mermaid-docs-aws", "Mermaid Chart docs — AWS icons", URLS.mermaidAws,
      "documentation reference",
      "Documents the aws:<icon_code> usage format. The full AWS icon list is browsable in the Mermaid Chart visual editor; codes follow official AWS icon names."),
    base("mermaid-docs-azure", "Mermaid Chart docs — Azure icons", URLS.mermaidAzure,
      "documentation reference",
      "Documents the azure:<icon_code> usage format. The full Azure icon list is browsable in the Mermaid Chart visual editor; codes follow official Azure icon file names."),
    base("mermaid-docs-gcp", "Mermaid Chart docs — Google Cloud Platform icons", URLS.mermaidGcp,
      "documentation reference",
      "Documents the gcp:<icon_code> usage format; codes match the Iconify gcp collection."),
  ];
}

function buildIconSets() {
  const set = (id, description, sources, enumeration, notes, documentedExample) => {
    const entry = { id, description, sources, enumeration, notes };
    if (documentedExample) entry.documentedExample = documentedExample;
    return entry;
  };
  return [
    set("d2", "D2 hosted icon library (aws, azure, gcp, tech, essentials, infra, dev, social, emotions)",
      ["d2-icons"], "full", "Every icon listed at https://icons.d2lang.com/ with a verified remote asset URL."),
    set("drawio", "Draw.io extra icon sets",
      ["drawio-icons"], "sets-full-icons-selective",
      "All sets are indexed with library URLs. Per-icon asset URLs are included for sets matching the architecture pattern in scripts/build-icon-catalog.mjs."),
    set("mermaid-gcp", "Mermaid gcp icon pack (Google Cloud Icons via Iconify)",
      ["iconify-gcp", "mermaid-docs-gcp", "gcp-official"], "full", 'Mermaid usage: icon: "gcp:<name>".'),
    set("mermaid-fa", "Mermaid fa icon pack (Font Awesome subset supported by Mermaid Chart)",
      ["mermaid-docs-fa", "iconify-fa6"], "full", 'Mermaid usage: icon: "fa:<code>".'),
    set("mermaid-aws", "Mermaid aws icon pack",
      ["mermaid-docs-aws", "aws-official"], "not-publicly-enumerable",
      "Mermaid documents the aws:<code> format but not the full list, so individual codes cannot be verified and are not included. Use the d2 AWS pack or the draw.io AWS sets for diagram assets.",
      "aws:arch-alexa-for-business"),
    set("mermaid-azure", "Mermaid azure icon pack",
      ["mermaid-docs-azure", "azure-official"], "not-publicly-enumerable",
      "Mermaid documents the azure:<code> format but not the full list, so individual codes cannot be verified and are not included. Use the d2 Azure pack or the draw.io Azure sets for diagram assets.",
      "azure:10001-icon-service-key-vaults"),
  ];
}

// ---------------------------------------------------------------------------
// Main.
// ---------------------------------------------------------------------------

async function main() {
  log("fetching d2 icons page…");
  const d2 = await scrapeD2Icons();
  log(`  ${d2.icons.length} d2 icons across packs: ${d2.packs.join(", ")}`);

  log("fetching mermaid gcp collection…");
  const gcp = await scrapeMermaidGcp();
  log(`  ${gcp.length} mermaid gcp icons`);

  log("fetching mermaid font-awesome docs…");
  const fa = await scrapeMermaidFontAwesome();
  log(`  ${fa.length} mermaid fa icons`);

  log("fetching draw.io icon sets…");
  const drawio = await scrapeDrawioIcons();

  const all = [...d2.icons, ...gcp, ...fa, ...drawio.icons];

  // Guarantee unique ids before anything indexes them.
  const seenIds = new Set();
  for (const icon of all) {
    let id = icon.id;
    while (seenIds.has(id)) id = `${id}-x`;
    icon.id = id;
    seenIds.add(id);
  }

  // Service labels: best-ranked icon name per service topic.
  const serviceLabels = new Map();
  for (const icon of all) {
    const key = serviceKeyFor(icon.name, icon.provider);
    if (key && !serviceLabels.has(key)) {
      serviceLabels.set(key, { provider: icon.provider, label: icon.name });
    }
  }

  log("checking references…");
  const libraryUrls = [...new Set(drawio.sets.map((set) => set.libraryUrl).filter(Boolean))];
  const { kept, excluded, excludedLibrary, excludedAsset, urlsChecked, libraryResults } =
    await annotateAccessibility(all, libraryUrls);
  log(
    `  ${kept.length} usable icons, ${excluded} excluded ` +
      `(${excludedLibrary} by library URL, ${excludedAsset} by asset URL)`,
  );

  // Attach provider, service, and concept topics to every usable icon.
  for (const icon of kept) {
    const topics = new Set(icon.topics);
    topics.add(icon.provider);
    const serviceKey = serviceKeyFor(icon.name, icon.provider);
    if (serviceKey) topics.add(serviceKey);
    icon.topics = [...topics];
  }

  const topics = buildTopics(kept, serviceLabels);

  const drawioLibraries = drawio.sets.map((set) => {
    const library = set.libraryUrl ? libraryResults.get(set.libraryUrl) : null;
    const libraryOk = library?.status === "accessible";
    return {
      id: set.slug,
      name: set.title,
      family: set.family,
      iconCount: set.iconCount,
      license: set.license,
      author: set.author,
      pageUrl: set.pageUrl,
      libraryUrl: libraryOk ? set.libraryUrl : null,
      openInDrawio: libraryOk
        ? `https://app.diagrams.net/?splash=0&clibs=U${encodeURIComponent(set.libraryUrl)}`
        : null,
      libraryAccessibility: library?.status ?? "not-listed",
    };
  });

  const catalog = {
    schemaVersion: "2.0.0",
    generatedAt: retrievedAt,
    generator: "scripts/build-icon-catalog.mjs",
    policy: {
      assets: "remote-urls-only",
      iconFilesBundled: false,
      usableOnly:
        "Every tool reference is an accessible URL (verified at generation time) or a documented code. Inaccessible references are excluded.",
      note: "This catalog stores metadata, codes, and remote URLs only. No icon files are downloaded, embedded, or redistributed by this package.",
    },
    providers: [
      { id: "aws", name: "Amazon Web Services", mermaidPack: "aws" },
      { id: "azure", name: "Microsoft Azure", mermaidPack: "azure" },
      { id: "gcp", name: "Google Cloud Platform", mermaidPack: "gcp" },
      { id: "d2", name: "D2 generic icon packs" },
      { id: "font-awesome", name: "Font Awesome (Font Awesome Free)", mermaidPack: "fa" },
      { id: "drawio", name: "Draw.io generic icon libraries" },
    ],
    sources: buildSources(),
    iconSets: buildIconSets(),
    accessibility: {
      checkedAt: retrievedAt,
      urlsChecked,
      iconsKept: kept.length,
      iconsExcluded: excluded,
    },
    topics,
    icons: kept
      .map((icon) => {
        const entry = {
          id: icon.id,
          name: icon.name,
          tool: icon.tool,
          pack: icon.pack,
          provider: icon.provider,
          category: icon.category,
          topics: icon.topics,
          tags: icon.tags,
          usage: icon.usage,
          accessibility: icon.accessibility,
        };
        if (icon.variant) entry.variant = icon.variant;
        if (icon.assetUrl) entry.assetUrl = icon.assetUrl;
        if (icon.formats) entry.formats = icon.formats;
        return entry;
      })
      .sort((a, b) => a.id.localeCompare(b.id)),
    drawioLibraries,
  };

  mkdirSync(join(ROOT, "config"), { recursive: true });
  writeFileSync(OUTPUT, `${JSON.stringify(catalog, null, 2)}\n`);
  log(`wrote ${OUTPUT}: ${kept.length} icons, ${Object.keys(topics).length} topics, ${drawioLibraries.length} draw.io sets`);
}

main().catch((error) => fail(error.stack ?? String(error)));
