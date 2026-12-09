#!/bin/sh
# Offline structural check for the design-patterns skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[ -f "$SKILL_DIR/SKILL.md" ] || fail "SKILL.md is missing"

expected_description='description: "Selects, structures, and audits Gang of Four and non-GoF software design patterns decoupled from framework or language implementation details. Use when designing system architecture, refactoring coupled modules, choosing between patterns (Pipes and Filters, CQRS, Repository, Unit of Work, Specification, Circuit Breaker, Transactional Outbox, Saga, Actor Model, ECS, Object Pool, Data Locality, Result/Either, Dependency Injection), or reviewing over-engineered abstractions."'
grep -Fqx "$expected_description" "$SKILL_DIR/SKILL.md" || fail "description does not match the required text"
grep -Fqx 'name: design-patterns' "$SKILL_DIR/SKILL.md" || fail "frontmatter name is wrong"

# Every linked reference must exist.
for reference in $(grep -o 'references/[A-Za-z0-9._-]*\.md' "$SKILL_DIR/SKILL.md" | sort -u); do
  [ -f "$SKILL_DIR/$reference" ] || fail "missing linked reference: $reference"
done

# Every catalog entry must use the same core template.
catalogs='
references/gof-creational.md
references/gof-structural.md
references/gof-behavioral.md
references/enterprise-and-domain.md
references/integration-and-distributed.md
references/concurrency-and-performance.md
'
for catalog in $catalogs; do
  file="$SKILL_DIR/$catalog"
  [ -f "$file" ] || fail "missing catalog: $catalog"
  headings=$(grep -c '^### ' "$file" || true)
  intents=$(grep -c '^\*\*Intent\.\*\*' "$file" || true)
  avoids=$(grep -c '^\*\*Avoid when\.\*\*' "$file" || true)
  boundaries=$(grep -c '^\*\*Boundaries and invariants\.\*\*' "$file" || true)
  comparisons=$(grep -c '^\*\*Comparison\.\*\*' "$file" || true)
  [ "$headings" -gt 0 ] || fail "no pattern entries in $catalog"
  [ "$headings" -eq "$intents" ] || fail "intent count mismatch in $catalog"
  [ "$headings" -eq "$avoids" ] || fail "avoid-when count mismatch in $catalog"
  [ "$headings" -eq "$boundaries" ] || fail "boundaries count mismatch in $catalog"
  [ "$headings" -eq "$comparisons" ] || fail "comparison count mismatch in $catalog"
done

# Every required pattern must have a dedicated entry.
while IFS= read -r pattern; do
  [ -n "$pattern" ] || continue
  grep -R -F -q "### $pattern" "$SKILL_DIR/references/" || fail "missing pattern entry: $pattern"
done <<'PATTERNS'
Abstract Factory
Builder
Factory Method
Prototype
Singleton
Adapter
Bridge
Composite
Decorator
Facade
Flyweight
Proxy
Chain of Responsibility
Command
Interpreter
Iterator
Mediator
Memento
Observer
State
Strategy
Template Method
Visitor
CQRS
Repository
Unit of Work
Specification
Dependency Injection
Active Record
Data Mapper
Identity Map
Lazy Load
Domain Model
Entity
Value Object
Aggregate
Domain Event
Domain Service
Application Service
Bounded Context
Anti-Corruption Layer
Context Map
Published Language
Layered Architecture
Ports and Adapters
Clean Architecture
Onion Architecture
Pipes and Filters
Circuit Breaker
Transactional Outbox
Saga
Message Channel
Point-to-Point Channel
Publish-Subscribe Channel
Message Router
Message Translator
Envelope Wrapper
Correlation Identifier
Idempotent Consumer
Dead Letter Channel
Retry with Backoff
Competing Consumers
Message Bus
Event Bus
API Gateway
Bulkhead
Timeout
Scatter-Gather
Aggregator
Resequencer
Claim Check
Actor Model
ECS
Object Pool
Data Locality
Result/Either
Update Method
Game Loop
Component
Event Queue
Double Buffer
Thread Pool
Spatial Partition
PATTERNS

# Source names must not appear in the skill documents.
documents=$(find "$SKILL_DIR" -type f ! -path '*/scripts/*' | sort)
while IFS= read -r forbidden; do
  [ -n "$forbidden" ] || continue
  for document in $documents; do
    if grep -F -i -q "$forbidden" "$document"; then
      fail "source name must not appear: $forbidden"
    fi
  done
done <<'FORBIDDEN_NAMES'
Head First Design Patterns
Eric Freeman
Elisabeth Robson
Bert Bates
Kathy Sierra
Design Patterns: Elements of Reusable Object-Oriented Software
Erich Gamma
Richard Helm
Ralph Johnson
John Vlissides
Patterns of Enterprise Application Architecture
Martin Fowler
Refactoring to Patterns
Joshua Kerievsky
Enterprise Integration Patterns
Gregor Hohpe
Bobby Woolf
Game Programming Patterns
Robert Nystrom
Domain-Driven Design
Eric Evans
Microservices Patterns
Chris Richardson
Clean Architecture: A Craftsman's Guide
Robert C. Martin
Designing Data-Intensive Applications
Martin Kleppmann
FORBIDDEN_NAMES

printf 'OK: design-patterns skill structure verified\n'
