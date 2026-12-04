# Root Cause Analysis

## Goals

- Explain what happened, why it happened, why it was not prevented/detected earlier, and how to prevent recurrence.
- Produce corrective actions, not blame.

## Concepts

- **Trigger:** immediate event that surfaced the incident (deploy, traffic spike, cert expiry, node failure).
- **Root cause:** underlying condition that made the incident possible (missing limit, unsafe migration, single point of failure).
- **Contributing factors:** conditions that increased likelihood, impact, or recovery time (missing alert, stale runbook, no rollback).

"Human error" is not a terminal cause; ask what system allowed it.

## Methods

- **Timeline:** factual ordered events with timestamps, source, and confidence.
- **Change correlation:** deploys, config, infra, dependency, traffic, certificate, DNS, schema changes.
- **5 Whys:** iterate until systemic cause/control gap; avoid single linear blame chain.
- **Fault tree:** map possible causes and eliminate with evidence.
- **Hypothesis testing:** state hypothesis, expected signal, observed signal, conclusion.

## Evidence standard

- Every key claim linked to evidence: log line, metric, trace, event, deploy ID, command output.
- Mark unknowns explicitly.
- Distinguish correlation from causation.

## Corrective actions

| Quality | Bad | Good |
|---|---|---|
| Specific | "Improve monitoring" | "Add alert for p95 latency > 2s for 5m on /checkout; owner SRE; due 2026-12-10" |
| Preventive | "Be careful next time" | "Add migration lock timeout and CI check for destructive DDL" |
| Verifiable | "Should be fixed" | "Regression test + load test + alert fires in staging" |

Track actions to closure. Include detection, mitigation, and prevention actions.