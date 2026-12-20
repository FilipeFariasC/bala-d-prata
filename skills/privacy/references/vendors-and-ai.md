# Vendors, Transfers, and AI Boundaries

## Processor inventory

For every third party touching personal data (SDKs, tags, pixels, APIs,
support tools, AI providers):

- Purpose and data categories shared.
- Role: processor or independent controller.
- Location and transfer mechanism.
- Contract/DPA: security controls, breach notification, deletion/audit
  rights, subprocessor flow-down.
- Retention policy and deletion verification evidence.

Minimize what is shared: pseudonymize/tokenize first, share aggregates,
and avoid raw exports.

## Consent-gated third parties

- Non-essential SDKs/tags load only after consent resolution; consent state
  precedes network calls.
- Honor opt-outs across sessions/devices where applicable; document what a
  signal can and cannot guarantee.
- Identifier minimization: hash/truncate at source, avoid enriching third
  parties with first-party context they don't need.

## AI/LLM boundaries

- **No raw personal data in prompts, agent memory, fine-tuning sets,
  evaluation sets, or vector stores** without a documented basis and
  retention decision; prefer pseudonymized or synthetic equivalents.
- Redact/transform before third-party model calls: apply the
  observability-grade redaction layer to prompt builders and tool outputs.
- Record per provider: training-on-inputs policy, retention window,
  zero-retention options, regional processing, and logged-in/training
  opt-outs; verify settings, don't assume.
- Embeddings inherit the personal nature of their inputs; apply tenant and
  residency constraints to vector stores; plan deletion paths for vectors
  and derived caches.
- Agent/automation contexts: secrets and personal data stay in the
  operating environment; transcripts and tool outputs are observability
  surfaces subject to redaction and TTLs.
- DSRs apply to model-derived artifacts: erasure must reach fine-tuned
  models (retrain/refresh cadence), embeddings, caches, and provider-held
  logs per contract.

## Transfers

- Cross-border flows documented with mechanism and transfer impact
  assessment where required; supplementary measures recorded.
- Data localization constraints are enforced in IaC/policy, with drift
  detection for region changes.

## Verification

- [ ] Processor inventory current; DPAs and deletion rights in place.
- [ ] Consent gating precedes third-party calls; opt-outs honored.
- [ ] AI providers' retention/training policies verified and recorded.
- [ ] Prompt/telemetry redaction tested; embeddings scoped and deletable.
