# Cloudflare CLI (`cf`)

`cf` is the default Cloudflare CLI for this skill: new projects, API resources, and Workers/Pages deploy paths
that use `cloudflare.config.ts`. It provides thousands of generated resource commands and project commands such as
`cf dev`, `cf build`, and `cf deploy`. Keep Wrangler only when a project already defines it as its project tool.
The command surface changes; verify against the installed version and current documentation before relying on a
command or flag.

## Tool boundaries

| Tool | Use for | Do not use for |
|---|---|---|
| `cf` | Default for new projects, account/zone API resources, command discovery, and `cloudflare.config.ts` projects | Replacing an existing Wrangler deploy path without deliberate migration |
| Wrangler | Exception: existing projects using `wrangler.jsonc`/`wrangler.toml` for local Worker development, versions, and deploy | New projects; general account/zone API automation |
| `cloudflared` | Tunnel connectors and WARP routing | General API resource management |
| Terraform/OpenTofu | Declarative infrastructure with reviewed plans, state, and drift detection | Ad-hoc resource changes or secret handling |

Pick one owner per resource and per project deploy path. `cf` can run resource commands alongside an existing
Wrangler project, but `cf` and Wrangler must not both deploy the same Worker. Do not let `cf`, Wrangler, and
Terraform race over DNS, bindings, routes, or security rules.

## Project decision table

| Evidence | Choose | Action |
|---|---|---|
| New project, no Cloudflare config | `cf` | Run `cf init .` or `cf init <name>`, commit `cloudflare.config.ts`, pin `cf`. |
| `cloudflare.config.ts` present | `cf` | Use `cf dev`, `cf build`, `cf deploy`, and `cf previews deploy`. |
| `wrangler.jsonc`/`wrangler.toml` present, no `cf` config | Wrangler for project commands; `cf` for resources | Keep the existing tool. Do not migrate silently. |
| Wrangler config plus `cf` dependency, or both configs | Manual review | Confirm the intended migration owner before changing the deploy path. |
| Only account/zone/resource work | `cf` | Use `cf zones`, `cf dns`, `cf d1`, `cf r2`, `cf kv`, `cf access`, etc. in any project. |

`scripts/detect-cloudflare-stack.sh` reports these signals and a recommended tool. When both configurations exist,
stop and ask; do not resolve the ownership choice by preference.

## Install and pin

```sh
npm install --global cf
cf --version
cf self-update --dry-run
```

- Use a supported Node.js LTS release. Bun is not supported for commands that load `cloudflare.config.ts`.
- `cf` installs two equivalent commands: `cf` and `cloudflare`. Use `cloudflare` when another tool already owns
  `cf` on `PATH`.
- Pin `cf` as a project development dependency and invoke it as `npx cf` in CI so collaborators, agents, and
  pipelines run the same release. Do not use an unpinned `@latest` in a deployment job.
- `cf self-update` detects the installing package manager; preview it with `--dry-run` and pin an explicit version
  when reproducibility matters.

## Authentication and selection

Interactive local use:

```sh
cf auth login
cf auth whoami
```

- On a remote machine, over SSH, or in a container, add `--no-browser` to `cf auth login` and approve the printed
  link from another device.
- Use named profiles for separate accounts or clients: `cf auth create work`, `cf auth activate work`,
  `cf auth list`, `cf auth deactivate`, and `cf auth delete`. Bind a profile to a project directory rather than
  passing `--profile` everywhere.
- `cf` keeps its own credentials and does not reuse a Wrangler login.

Automation and CI:

```sh
export CLOUDFLARE_API_TOKEN=<scoped-token>
export CLOUDFLARE_ACCOUNT_ID=<account-id>
```

- Credential precedence is `CLOUDFLARE_API_TOKEN`, then `--profile`, then `CLOUDFLARE_AUTH_PROFILE`, then the
  directory-bound profile, then the default profile. The token always wins; `cf auth create`, `cf auth activate`,
  `cf auth deactivate`, and `cf auth delete` do not run while it is set.
- Account precedence is `CLOUDFLARE_ACCOUNT_ID`, then `accountId` in `cloudflare.config.ts`, then the only
  accessible account. Non-interactive runs fail when several accounts are available and none is selected.
- Zone-scoped commands accept `--zone` or `-z` with a zone ID or domain name. `--zone` overrides
  `CLOUDFLARE_ZONE_ID`.
- Never use the Global API Key; `cf` does not support it. Scope tokens to the minimum account, zone, and
  permissions; separate human, preview, staging, and production tokens; expire and rotate them.
- Do not commit tokens in `.env`, source, config, shell profiles, or CI logs. Use a secret manager and mask values.

## Project configuration and migration

- New projects start with `cf init .` or `cf init <name>`. Commit the generated `cloudflare.config.ts`, pin `cf`
  as a development dependency, and use `cf dev`/`cf build`/`cf deploy`. Do not scaffold new Cloudflare projects
  with `wrangler init`.
- `cf` project commands read `cloudflare.config.ts`. Keep it versioned, review changes, and set `accountId`,
  bindings, triggers, and modes explicitly. Resolve generated `TODO(@cloudflare)` comments before building.
- Resource commands such as `cf d1 list` or `cf r2 buckets list` work in any directory and do not read a Wrangler
  configuration file. You can adopt `cf` for API tasks without migrating the project.
- `cf dev`, `cf build`, `cf deploy`, and `cf previews deploy` operate on `cloudflare.config.ts`. In a Wrangler
  project without one, `cf init .`, `cf dev`, `cf build`, and `cf deploy` stop in CI rather than configuring
  automatically.
- Migrate deliberately:

  ```sh
  cf migrate --dry-run
  cf migrate
  ```

  `cf migrate` preserves Worker names, bindings, resource IDs, routes, and triggers, and adds `cf` to the project.
  Durable Object migrations, Workflows, Containers, and package scripts may need manual follow-up.
- Wrangler does not read `cloudflare.config.ts`. Keep the Wrangler config while Wrangler commands are still needed,
  and remove it only after the project fully moves.
- Wrangler environments use `--env`; `cf` modes use `--mode`. Build Output is stored under `.cloudflare/output/`.
  Build once and deploy the recorded artifact with `cf deploy --prebuilt`.

## Discover commands

```sh
cf cli search "create a DNS record"
cf schema dns records create
cf dns records create --help
cf docs search "proxy a DNS record"
```

- `cf cli search` runs locally without credentials and returns up to five matches. Quote the whole task.
- `cf schema` describes the API request for generated commands; use `--help` for arguments, options, and project
  commands such as `cf deploy`.
- `cf docs search` queries live Cloudflare documentation and needs network access but no login.
- Never guess generated command names or flags. Keep searches generic: no account IDs, domains, email addresses,
  tokens, or other identifying data.

## Output and scripting

- API results go to standard output as JSON. Progress, selected account/zone, errors, and pagination metadata go to
  standard error.
- Paginated list commands print one page on standard output and a `result_info:` line on standard error. Capture the
  streams separately; never pipe `2>&1` into a JSON parser.
- `--quiet` (`-q`) suppresses `result_info:`. Do not use it when paginating.
- `total_pages` is not universal. Stop on `total_pages`, or derive it from `total_count` and `per_page`; for cursor
  commands, follow the returned cursor and stop when it is absent or empty.
- `--dry-run` prints the request as JSON without sending it and needs no credentials. Use it before mutations and
  when reviewing generated commands.
- Raw content such as R2 objects or model output goes to standard output unchanged. Redirect it to a file instead of
  parsing it as JSON.

## Safe mutation workflow

1. List or get the current resource; confirm account, zone, environment, and owner.
2. Preview with `--dry-run`, then review method, URL, parameters, and body.
3. Test in a sandbox/staging account with non-production data.
4. Require explicit approval for DNS, WAF, Access, billing, deletes, traffic changes, and production deploys.
5. Apply with the narrowest scope; avoid broad tokens and wildcard selectors.
6. Verify the result, logs, and dependent resources; record the command, account/zone, and outcome.
7. Keep a rollback path: previous DNS value, rule version, Worker version, or Terraform state.

Non-interactive destructive commands abort without `--force`, print `Aborted.`, and exit non-zero. `--force` can do
more than skip a prompt; read the command's `--help` before using it. For example, `cf deploy --force` can replace an
active traffic split and proceed despite conflicting remote changes, while `cf workers delete` needs
`--delete-with-references` to delete a Worker that other Workers reference. Never add `--force` just to silence a
prompt in CI.

## Resource examples

| Task | Command (verify current CLI) |
|---|---|
| Find a zone | `cf zones list --name example.com` |
| List DNS records | `cf dns records list --zone example.com --type A` |
| Preview DNS create | `cf dns records create --zone <ZONE_ID> --body '{"type":"A","name":"test","content":"192.0.2.1","proxied":true}' --dry-run` |
| Delete DNS record | `cf dns records delete <RECORD_ID> --zone example.com --force` |
| List D1 databases | `cf d1 list --page 1 --per-page 50` |
| Query D1 | `cf d1 query <DATABASE_ID> --sql "SELECT 1"` |
| List R2 buckets | `cf r2 buckets list` |
| Build a project | `cf build` |
| Check prebuilt deploy | `cf deploy --prebuilt --dry-run` |
| Deploy a preview | `cf previews deploy` |

Use placeholders, not real IDs, in examples and tickets. A dry run does not resolve domain names to zone IDs, so
pass the zone ID when reviewing the exact request path.

## CI/CD

- Add `cf` as a development dependency, commit the lockfile, and run `npx cf` so the pipeline uses the reviewed
  version.
- Build once, check the artifact, then deploy the same Build Output:

  ```sh
  npx cf build
  npx cf deploy --prebuilt --dry-run
  npx cf deploy --prebuilt
  ```

- Provide `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` only to the deploy step. Keep pull-request checks
  credential-free with `--dry-run`.
- Run `cf auth login` only interactively; CI must use tokens. If multiple Workers exist in the Build Output, pass
  `--worker <name>` explicitly.
- Protect production with environment approvals, least-privilege tokens, and a tested rollback procedure.
- Set `CF_SEND_TELEMETRY=false` or `DO_NOT_TRACK=1` when telemetry is not allowed.
- In a Wrangler project without `cloudflare.config.ts`, migrate and commit the result locally before using `cf`
  project commands in CI.
- Store command evidence and the deployed artifact reference without secrets or personal data.

## Local-first and limits

- `cf` is a remote API client, not a full Cloudflare emulator. WAF, bot management, Access, Gateway, cache
  hierarchy, Tiered Cache, Cache Reserve, DNS/TLS, plan limits, and production traffic need a sandbox account and
  real edge validation.
- `--dry-run` works offline for request previews and needs no credentials.
- `--local` works only for supported KV, D1, and R2 operations. Many commands, including `cf d1 query`, return an
  error instead of falling back to the API.
- Use `wrangler dev`, `workerd`, Miniflare, and `vitest-pool-workers` for local Worker behavior. `cf dev` is for the
  `cloudflare.config.ts` project workflow, not proof of production edge behavior.
- Never use production credentials, customer data, or production resources for local tests.

## Security and privacy

- Least privilege: scope tokens by account, zone, and permission; prefer short expiry and IP restrictions; separate
  environments and jobs.
- No secrets in commands, shell history, repository files, CI output, task files, or documentation. Prefer secret
  mounts or environment injection over literal values.
- Treat API output as sensitive: redact account IDs, zone IDs, record values, object keys, and customer data before
  sharing logs or tickets.
- Do not put personal data or production identifiers in `cf cli search`, `cf docs search`, or feedback commands.
- Review destructive operations, `--force` flags, traffic changes, and token scope changes as production changes.
- Enable spending limits or alerts before agent-driven workloads; limits apply to the whole product/account.
- Keep audit evidence: who ran what, in which account/zone, with which token scope, and how it was verified.

## Audit checklist

- [ ] `cf`, Wrangler, `cloudflared`, and Terraform ownership is documented per resource and deploy path.
- [ ] `cf` is pinned; Node LTS and the lockfile are reproducible in CI.
- [ ] Authentication uses scoped tokens or profiles; no Global API Key or committed credentials.
- [ ] Account/zone selection is explicit; non-interactive runs cannot prompt.
- [ ] Commands were discovered with `cf cli search`/`--help`/`cf schema`, not guessed.
- [ ] Mutations use `--dry-run`, sandbox validation, approvals, and a rollback path.
- [ ] `--force` appears only with reviewed intent and least-privilege scope.
- [ ] CI builds once, checks with `--dry-run`, and deploys with secrets only in the deploy step.
- [ ] Scripts separate stdout JSON from stderr metadata and handle pagination defensively.
- [ ] Local tests use Wrangler/`workerd`, not `cf` as a full emulator.
- [ ] Output and telemetry handling exclude secrets and personal data.

## Anti-patterns

- Managing the same DNS record, Worker, binding, or security rule with `cf`, Wrangler, and Terraform without one
  owner.
- Running `cf deploy` in a Wrangler project without `cf migrate`, or migrating a working project without a dry run
  and review.
- `cf auth login` in CI, a Global API Key, or an account-wide token for every environment.
- Mutating production DNS, WAF, Access, billing, or traffic without `--dry-run`, approval, or rollback.
- Adding `--force` to silence prompts; assuming it only skips confirmation.
- Merging stderr into stdout when parsing JSON, assuming one page, or ignoring cursor/`result_info`.
- Searching or logging with real account IDs, domains, tokens, or personal data.
- Treating `--local` as full emulation or expecting `cf` to work offline against Cloudflare.
- Quoting volatile command names, versions, limits, or prices without verifying the installed CLI and current docs.

## References

- [Cloudflare CLI](https://developers.cloudflare.com/cf/)
- [Get started](https://developers.cloudflare.com/cf/get-started/)
- [Manage resources from the command line](https://developers.cloudflare.com/cf/get-started/resources/)
- [`cf` for Wrangler users](https://developers.cloudflare.com/cf/wrangler/)
- [Use `cf` in CI](https://developers.cloudflare.com/cf/ci/)
- [Use `cf` with coding agents](https://developers.cloudflare.com/cf/agents/)
