#!/usr/bin/env node
// Build config/diagram-icons.json by scraping public icon catalogs.
// Output contains metadata and remote asset URLs only; icons are never
// downloaded or embedded. Requires network access; run manually, then commit
// the generated catalog (tests validate the committed file offline).

import { writeFileSync, mkdirSync } from "node:fs";
import { join } from "node:path";

const ROOT = new URL("../", import.meta.url).pathname;
const OUTPUT = join(ROOT, "config", "diagram-icons.json");
const D2_BASE = "https://icons.d2lang.com/";
const D2_PAGE = "https://icons.d2lang.com/";
const D2_SOURCE = "https://icons.d2lang.com/";
const MERMAID_FA_DOCS = "https://mermaid.ai/docs/icons/font-awesome";
const MERMAID_AWS_DOCS = "https://mermaid.ai/docs/icons/aws";
const MERMAID_AZURE_DOCS = "https://mermaid.ai/docs/icons/azure";
const MERMAID_GCP_DOCS = "https://mermaid.ai/docs/icons/google-cloud-platform";
const AWS_OFFICIAL = "https://aws.amazon.com/pt/architecture/icons/";
const AZURE_OFFICIAL = "https://learn.microsoft.com/en-us/azure/architecture/icons/";
const GCP_OFFICIAL = "https://cloud.google.com/icons";
const ICONIFY_API = "https://api.iconify.design";

const retrievedAt = new Date().toISOString();

function fail(message) {
  process.stderr.write(`build-icon-catalog: ${message}\n`);
  process.exit(1);
}

async function fetchText(url, label, attempts = 4) {
  let lastError;
  for (let attempt = 1; attempt <= attempts; attempt += 1) {
    try {
      const response = await fetch(url, {
        headers: { "user-agent": "silver-bullet-catalog-builder/0.1" },
      });
      if (response.ok) return response.text();
      // 5xx responses are usually transient; 4xx are not worth retrying.
      if (response.status < 500) {
        fail(`${label}: HTTP ${response.status} for ${url}`);
      }
      lastError = `HTTP ${response.status}`;
    } catch (error) {
      lastError = error.message;
    }
    await new Promise((resolve) => setTimeout(resolve, attempt * 2000));
  }
  fail(`${label}: failed after ${attempts} attempts (${lastError}) for ${url}`);
}

async function fetchJson(url, label) {
  return JSON.parse(await fetchText(url, label));
}

// ---------------------------------------------------------------------------
// Topic tagging. Deterministic keyword rules over icon name, category, and
// pack. Order matters: first matching rule wins as the primary topic.
// ---------------------------------------------------------------------------

const TOPIC_RULES = [
  ["api-gateway", /api gateway|api management|apigee|api endpoint|cloud endpoints|api analytics|api monetization|developer portal|api connections/i],
  ["serverless", /lambda|cloud functions|azure function|aws-fargate|fargate|cloud run|app engine|serverless/i],
  ["firewall", /firewall|waf|web app firewall|security group|network security/i],
  ["load-balancer", /load balanc|elastic load|application gateway|traffic manager|front door|traffic director/i],
  ["server", /\bserver\b|ec2|virtual machine|\bvm\b|vmware|compute engine|elastic compute|lightsail|outposts|elastic beanstalk|cloud9/i],
  ["containers", /container|docker|kubernetes|\beks\b|\bakc\b|\baks\b|\bgke\b|\bekc\b|fargate|registry|bottlerocket|openshift/i],
  ["database", /database|dynamodb|rds|redshift|aurora|neptune|documentdb|elasticsearch|opensearch|timeseries|timestream|bigtable|spanner|firestore|datastore|memorystore|cassandra|sql|keyspace|ledger/i],
  ["storage", /storage|s3|blob|bucket|tape|backup|archive|efs|ebs|fsx|filestore|netapp|datalake|data lake/i],
  ["networking", /vpc|vpn|dns|cdn|route|gateway|network|interconnect|direct connect|expressroute|transit|cloudfront|cloud cdn|cloud dns|cloud nat|virtual network|wavelength|local zones/i],
  ["security", /identity|access management|\biam\b|\biam\b|key vault|kms|secrets|cognito|directory|guardduty|inspector|macie|artifact|cloudhsm|sentinel|security center|defender|detective|policies|shield|certificat|certificate/i],
  ["messaging", /queue|\bsns\b|\bsqs\b|notification|event|pubsub|pub\/sub|kinesis|mq|service bus|kafka|streaming|messaging/i],
  ["observability", /monitor|cloudwatch|x-ray|xray|logging|trace|profiler|debugger|apm|observability|application insights/i],
  ["ai-ml", /\bai\b|machine learning|sagemaker|rekognition|textract|poly|comprehend|translate|lex|automl|vision|speech|language|vertex|dataproc|dialog/i],
  ["analytics", /analytics|athena|quick|emr|glue|data pipeline|dataflow|bigquery|dataprep|data catalog|search/i],
  ["integration", /step function|workflow|orchestrat|integration|connector/i],
  ["management", /management|governance|cloudformation|terraform|control tower|systems manager|resource manager|advisor|budget|cost|billing|explorer/i],
  ["developer-tools", /code build|codebuild|codecommit|codepipeline|codedeploy|codestar|cli|sdk|ide|cloud development|developer tool|studio|workflows/i],
  ["migration", /migration|transfer|datasync|datasync|migrate/i],
  ["iot", /iot|internet of things|freertos|greengrass|device/i],
  ["media", /media|video|elemental|chime/i],
  ["web", /app service|static web|web app|\bweb\b/i],
  ["mobile", /mobile|appstream|device farm|pinpoint/i],
  ["email", /email|\bses\b|workmail/i],
  ["user", /user|people|team|group/i],
  ["dev-ecosystem", /.*/],
];

const LAST_RESORT_TOPIC = "dev-ecosystem";

function primaryTopic(iconName, category, pack) {
  const haystack = `${iconName} ${category ?? ""} ${pack}`;
  for (const [topic, pattern] of TOPIC_RULES) {
    if (topic === LAST_RESORT_TOPIC) continue;
    if (pattern.test(haystack)) return topic;
  }
  return LAST_RESORT_TOPIC;
}

function topicsFor(iconName, category, pack, provider) {
  const topics = new Set([primaryTopic(iconName, category, pack)]);
  const haystack = `${iconName} ${category ?? ""}`;
  for (const [topic, pattern] of TOPIC_RULES) {
    if (topic === LAST_RESORT_TOPIC) continue;
    if (pattern.test(haystack)) topics.add(topic);
  }
  topics.add(provider);
  return [...topics];
}

function tagsFor(iconName, provider, pack) {
  const words = iconName
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .split("-")
    .filter((word) => word.length > 2 && !/^\d+$/.test(word));
  return [...new Set([provider, pack, ...words])].slice(0, 12);
}

function slug(value) {
  return value
    .normalize("NFKD")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 80) || "icon";
}

// ---------------------------------------------------------------------------
// D2 hosted icons (icons.d2lang.com): aws, azure, gcp, plus generic packs.
// ---------------------------------------------------------------------------

const D2_PACK_PROVIDERS = {
  aws: "aws",
  azure: "azure",
  gcp: "gcp",
};

const D2_GENERIC_PACKS = new Set([
  "tech",
  "essentials",
  "infra",
  "dev",
  "social",
  "emotions",
]);

function d2AssetUrl(iconPath) {
  // Verified against the hosted site: spaces must be %20; other characters
  // (commas, ampersands, parentheses) work literally in the path.
  return D2_BASE + iconPath.replace(/ /g, "%20");
}

async function scrapeD2Icons() {
  const html = await fetchText(D2_PAGE, "d2 icons page");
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
  const usedIds = new Set();
  const packs = new Set();
  for (const iconPath of [...rawPaths].sort()) {
    const segments = iconPath.split("/");
    const pack = segments[0];
    packs.add(pack);
    const isCloud = pack in D2_PACK_PROVIDERS;
    const provider = isCloud ? D2_PACK_PROVIDERS[pack] : "d2";
    const category = isCloud && segments.length >= 3 ? segments[1] : "";
    const file = segments[segments.length - 1].replace(/\.svg$/i, "");
    const variant = /light-bg/i.test(file) ? "light-bg" : "default";
    const displayName = file
      .replace(/_?light-bg(\s*copy)?$/i, "")
      .replace(/[-_]+/g, " ")
      .trim();

    const idParts = [pack, category, file.replace(/[^a-z0-9]+/gi, "-")];
    let id = slug(idParts.join("-"));
    while (usedIds.has(id)) id = `${id}-x`;
    usedIds.add(id);

    const topics = topicsFor(displayName, category, pack, provider);
    const usage = { d2: `shape: image; icon: "${d2AssetUrl(iconPath)}"` };
    if (isCloud) {
      usage.d2PackPath = iconPath;
    }

    icons.push({
      id,
      name: displayName,
      tool: "d2",
      pack,
      provider,
      category: category || pack,
      variant,
      assetUrl: d2AssetUrl(iconPath),
      formats: ["svg"],
      topics,
      tags: tagsFor(displayName, provider, pack),
      usage,
    });
  }
  return { icons, packs: [...packs].sort() };
}

// ---------------------------------------------------------------------------
// Mermaid GCP icons: Iconify "gcp" collection (Google Cloud Icons,
// Apache-2.0). Mermaid's `gcp:` codes match these collection names. The full
// collection JSON is fetched from the @iconify-json/gcp npm package via the
// jsDelivr CDN (the Iconify API full-collection endpoint is unreliable).
// ---------------------------------------------------------------------------

const ICONIFY_JSON_CDN = "https://cdn.jsdelivr.net/npm/@iconify-json";
const ICONIFY_RENDER = "https://api.iconify.design";

async function fetchIconifyCollection(prefix) {
  return fetchJson(`${ICONIFY_JSON_CDN}/${prefix}/icons.json`, `iconify-json ${prefix}`);
}

function collectionIconNames(data) {
  return [...Object.keys(data.icons ?? {}), ...Object.keys(data.aliases ?? {})];
}

async function scrapeMermaidGcp() {
  const collection = await fetchIconifyCollection("gcp");
  const names = collectionIconNames(collection).sort();
  if (names.length < 100) {
    fail(`iconify gcp collection: only ${names.length} icons`);
  }
  return names.map((name) => {
    const displayName = name.replace(/[-_]+/g, " ").trim();
    return {
      id: `mermaid-gcp-${slug(name)}`,
      name: displayName,
      tool: "mermaid",
      pack: "gcp",
      provider: "gcp",
      category: "gcp",
      assetUrl: `${ICONIFY_RENDER}/gcp/${name}.svg`,
      formats: ["svg"],
      topics: topicsFor(displayName, "gcp", "gcp", "gcp"),
      tags: tagsFor(displayName, "gcp", "gcp"),
      usage: { mermaid: `icon: "gcp:${name}"`, iconify: `gcp:${name}` },
    };
  });
}

// ---------------------------------------------------------------------------
// Mermaid Font Awesome icons: the docs page enumerates the supported set.
// Asset URLs resolve through Iconify's Font Awesome 6 collections; the
// generator records which collection serves each icon.
// ---------------------------------------------------------------------------

const FA6_CANDIDATES = ["fa6-solid", "fa6-regular", "fa6-brands"];

async function scrapeMermaidFontAwesome() {
  const html = (await fetchText(MERMAID_FA_DOCS, "mermaid font-awesome docs")).replace(/&quot;/g, '"');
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
    const collection = await fetchIconifyCollection(prefix);
    availability[prefix] = new Set(collectionIconNames(collection));
  }

  return [...codes].sort().map((code) => {
    const servingPrefix = FA6_CANDIDATES.find((prefix) => availability[prefix].has(code));
    const displayName = code.replace(/[-_]+/g, " ").trim();
    const entry = {
      id: `mermaid-fa-${slug(code)}`,
      name: displayName,
      tool: "mermaid",
      pack: "fa",
      provider: "font-awesome",
      category: "fa",
      formats: ["svg"],
      topics: topicsFor(displayName, "", "fa", "font-awesome"),
      tags: tagsFor(displayName, "font-awesome", "fa"),
      usage: { mermaid: `icon: "fa:${code}"`, iconify: servingPrefix ? `${servingPrefix}:${code}` : null },
    };
    if (servingPrefix) {
      entry.assetUrl = `${ICONIFY_API}/${servingPrefix}/${code}.svg`;
    }
    return entry;
  });
}

// ---------------------------------------------------------------------------
// Cross-provider concept index: every topic maps to all icon ids carrying it.
// ---------------------------------------------------------------------------

function buildConceptIndex(icons) {
  const index = {};
  for (const icon of icons) {
    for (const topic of icon.topics) {
      (index[topic] ??= []).push(icon.id);
    }
  }
  for (const topic of Object.keys(index)) {
    index[topic].sort();
  }
  return index;
}

// ---------------------------------------------------------------------------

function iconSet(id, description, sourceIds, enumeration, notes) {
  return { id, description, sources: sourceIds, enumeration, notes };
}

async function main() {
  console.error("fetching d2 icons page…");
  const d2 = await scrapeD2Icons();
  console.error(`  ${d2.icons.length} icons across packs: ${d2.packs.join(", ")}`);

  console.error("fetching mermaid gcp collection…");
  const gcpIcons = await scrapeMermaidGcp();
  console.error(`  ${gcpIcons.length} icons`);

  console.error("fetching mermaid font-awesome docs…");
  const faIcons = await scrapeMermaidFontAwesome();
  const faWithAssets = faIcons.filter((icon) => icon.assetUrl).length;
  console.error(`  ${faIcons.length} icons (${faWithAssets} with iconify asset urls)`);

  const icons = [...d2.icons, ...gcpIcons, ...faIcons];

  const catalog = {
    schemaVersion: "1.0.0",
    generatedAt: retrievedAt,
    generator: "scripts/build-icon-catalog.mjs",
    policy: {
      assets: "remote-urls-only",
      iconFilesBundled: false,
      note: "This catalog stores metadata and remote asset URLs only. No icon files are downloaded, embedded, or redistributed by this package.",
    },
    providers: [
      { id: "aws", name: "Amazon Web Services", mermaidPack: "aws", mermaidCodeFormat: "aws:<kebab-case official icon name>, e.g. aws:arch-alexa-for-business" },
      { id: "azure", name: "Microsoft Azure", mermaidPack: "azure", mermaidCodeFormat: "azure:<official azure icon file name kebab-cased>, e.g. azure:10001-icon-service-key-vaults" },
      { id: "gcp", name: "Google Cloud Platform", mermaidPack: "gcp", mermaidCodeFormat: "gcp:<icon name>, e.g. gcp:api" },
      { id: "d2", name: "D2 generic icon packs" },
      { id: "font-awesome", name: "Font Awesome (Font Awesome Free)", mermaidPack: "fa" },
    ],
    sources: [
      {
        id: "d2-icons",
        name: "D2 hosted icon library",
        url: D2_SOURCE,
        retrievedAt,
        license: "various per pack; hosted free of charge by the D2 project for use in diagrams",
        notes: "Hosts the official AWS, Azure, and GCP architecture icon packs plus generic packs (tech, essentials, infra, dev, social, emotions). Cloud provider icons remain governed by each provider's own terms.",
      },
      {
        id: "aws-official",
        name: "AWS Architecture Icons (official)",
        url: AWS_OFFICIAL,
        retrievedAt,
        license: "AWS icon usage terms: use in diagrams and documentation without modification",
        assetPackage: "Asset-Package hosted on d1.awsstatic.com; see the official page for the current download.",
        notes: "Official AWS icon set; the D2-hosted aws pack mirrors these icons with stable per-icon URLs.",
      },
      {
        id: "azure-official",
        name: "Azure Architecture Icons (official)",
        url: AZURE_OFFICIAL,
        retrievedAt,
        license: "Microsoft icon terms: copy, distribute, and display only for permitted uses (diagrams, training, documentation); no modification",
        assetPackage: "https://arch-center.azureedge.net/icons/Azure_Public_Service_Icons_V25.zip",
        notes: "Official Azure icon set zip; the D2-hosted azure pack mirrors these icons with stable per-icon URLs.",
      },
      {
        id: "gcp-official",
        name: "Google Cloud Icons (official)",
        url: GCP_OFFICIAL,
        retrievedAt,
        license: "Google Cloud icon terms apply to the official package",
        notes: "Official GCP icon reference.",
      },
      {
        id: "iconify-gcp",
        name: "Iconify gcp collection (Google Cloud Icons)",
        url: `${ICONIFY_API}/gcp.json`,
        retrievedAt,
        license: "Apache-2.0 (author: Google Cloud)",
        notes: "Machine-readable collection behind Mermaid's gcp pack.",
      },
      {
        id: "iconify-fa6",
        name: "Iconify Font Awesome 6 collections",
        url: `${ICONIFY_API}/collections?prefixes=fa6-solid,fa6-regular,fa6-brands`,
        retrievedAt,
        license: "Font Awesome Free icons are CC BY 4.0; check the Iconify collection metadata for exact terms",
        notes: "Used only to resolve remote asset URLs for Mermaid's fa pack codes.",
      },
      {
        id: "mermaid-docs-fa",
        name: "Mermaid Chart docs — Font Awesome icons",
        url: MERMAID_FA_DOCS,
        retrievedAt,
        license: "documentation reference; icons governed by Font Awesome licensing",
        notes: "Enumerates the 164 Font Awesome icons supported by Mermaid's fa: pack.",
      },
      {
        id: "mermaid-docs-azure",
        name: "Mermaid Chart docs — Azure icons",
        url: MERMAID_AZURE_DOCS,
        retrievedAt,
        license: "documentation reference",
        notes: "Documents the azure:<icon_code> usage format. The full Azure icon list is browsable in the Mermaid Chart visual editor or the official Azure icon reference; codes follow official Azure icon file names (e.g. azure:10001-icon-service-key-vaults).",
      },
      {
        id: "mermaid-docs-aws",
        name: "Mermaid Chart docs — AWS icons",
        url: MERMAID_AWS_DOCS,
        retrievedAt,
        license: "documentation reference",
        notes: "Documents the aws:<icon_code> usage format. The full AWS icon list is browsable in the Mermaid Chart visual editor; codes follow official AWS icon names (e.g. aws:arch-alexa-for-business).",
      },
      {
        id: "mermaid-docs-gcp",
        name: "Mermaid Chart docs — Google Cloud Platform icons",
        url: MERMAID_GCP_DOCS,
        retrievedAt,
        license: "documentation reference",
        notes: "Documents the gcp:<icon_code> usage format (e.g. gcp:api); codes match the Iconify gcp collection.",
      },
    ],
    iconSets: [
      iconSet(
        "d2",
        "D2 hosted icon library (all packs: aws, azure, gcp, tech, essentials, infra, dev, social, emotions)",
        ["d2-icons"],
        "full",
        "Every icon listed at https://icons.d2lang.com/ with a stable remote asset URL.",
      ),
      iconSet(
        "mermaid-gcp",
        "Mermaid gcp icon pack (Google Cloud Icons via Iconify)",
        ["iconify-gcp", "mermaid-docs-gcp", "gcp-official"],
        "full",
        "Mermaid usage: icon: \"gcp:<name>\".",
      ),
      iconSet(
        "mermaid-fa",
        "Mermaid fa icon pack (Font Awesome subset supported by Mermaid Chart)",
        ["mermaid-docs-fa", "iconify-fa6"],
        "full",
        "Mermaid usage: icon: \"fa:<code>\"; asset URLs resolve through Iconify Font Awesome 6 collections.",
      ),
      iconSet(
        "mermaid-aws",
        "Mermaid aws icon pack",
        ["mermaid-docs-aws", "aws-official"],
        "not-publicly-enumerable",
        "Mermaid documents the aws:<code> format but not the full list; browse in the Mermaid Chart visual editor. Use d2 pack AWS icons (asset URLs) for diagram assets.",
      ),
      iconSet(
        "mermaid-azure",
        "Mermaid azure icon pack",
        ["mermaid-docs-azure", "azure-official"],
        "not-publicly-enumerable",
        "Mermaid documents the azure:<code> format but not the full list; browse in the Mermaid Chart visual editor. Use d2 pack Azure icons (asset URLs) for diagram assets.",
      ),
    ],
    icons: [],
    concepts: {},
  };

  catalog.icons = icons;
  catalog.concepts = buildConceptIndex(icons);

  mkdirSync(join(ROOT, "config"), { recursive: true });
  writeFileSync(OUTPUT, `${JSON.stringify(catalog, null, 2)}\n`);

  console.error(`wrote ${OUTPUT}: ${icons.length} icons, ${Object.keys(catalog.concepts).length} topics`);
}

main().catch((error) => fail(error.stack ?? String(error)));
