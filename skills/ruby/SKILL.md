---
name: ruby
description: "Senior Ruby guidance for the object model, idiomatic syntax, collections, blocks, exceptions, modules, concurrency, gems and Bundler, RSpec/Minitest, RuboCop, and security. Use when writing, reviewing, or maintaining Ruby libraries, scripts, or applications, including the Ruby side of Rails projects."
---

# Ruby

Language and runtime guidance for Ruby. Framework conventions belong to
`rails`; backend web policy belongs to `web-backend`; test strategy belongs to
`testing`.

## Scope and boundaries

- **Owns:** Ruby language semantics, idioms, object model, collections,
  blocks, exceptions, modules, concurrency, gems/Bundler, Ruby testing
  mechanics, RuboCop, and Ruby security.
- **Does not own:** Rails MVC conventions, HTTP API design, database
  administration, or deployment.
- **Detect first.** Read `.ruby-version`, `Gemfile`, `Gemfile.lock`, `.rspec`,
  `Rakefile`, and RuboCop config. Respect the project's Ruby version.

## Operating contract

1. **Version gate.** Do not use syntax or stdlib APIs newer than the target.
2. **Idiomatic Ruby.** Prefer blocks, enumerables, and small objects over
   manual loops and Java-style structure.
3. **Duck typing with clear contracts.** Name methods by intent; isolate
   external boundaries.
4. **Immutable defaults.** Freeze constants and avoid shared mutable state.
5. **Explicit errors.** Raise specific exceptions; rescue narrowly; never
   swallow.
6. **Blocks and resources.** Ensure cleanup with `ensure` or block form APIs.
7. **Thread safety.** Know what is shared; use mutexes or immutable data;
   avoid assuming MRI's GVL makes code race-free.
8. **Gems are supply chain.** Pin, audit, and review.
9. **Test behavior.** RSpec or Minitest per project; factories/fixtures with
   isolation.
10. **Record evidence.** Commands, Ruby version, lint/test results, and what was
    not verified.

## Language and idioms

- Follow the community style guide: two-space indent, `snake_case` methods,
  `CamelCase` classes, `SCREAMING_SNAKE_CASE` constants.
- Prefer `each`/`map`/`select`/`reduce` over manual index loops.
- Use `attr_reader` over public ivars; avoid `attr_accessor` when read-only.
- Use keyword arguments for clarity; be careful with Ruby 2.7/3.x hash semantics.
- Prefer `&.` and guard clauses to deep conditionals; avoid `unless ... else`.
- Use `frozen_string_literal: true` where appropriate (or rely on the project).
- Use `Struct`/`Data` for value objects where the version supports them.
- Prefer modules for shared behavior; avoid deep inheritance.
- Use `public_send` rather than `send` on untrusted input.

## Exceptions

- Raise `ArgumentError`, `KeyError`, or a domain-specific `StandardError`.
- Rescue only what you can handle; re-raise with context or let it bubble.
- Never `rescue Exception`; do not rescue `SystemExit`/`Interrupt`.
- Use `ensure` for cleanup; `retry` only with a bounded policy.
- Avoid using exceptions for normal control flow.

## Collections and blocks

- Know enumerable laziness: `each` returns the receiver, `map` allocates.
- Use `lazy` for large chains only when measured.
- Use `each_with_object`, `filter_map`, `sum`, and `then` where they improve clarity.
- Be careful with `return` inside blocks and procs vs lambdas.
- Avoid mutating a collection while iterating it.

## Concurrency

- Prefer processes/workers for CPU-bound work; threads for I/O with explicit sharing.
- Use `Mutex`, `Queue`, or immutable data for shared state.
- Fiber/async (Falcon, Async gem) only when the stack supports it.
- Bound thread pools and timeouts; handle failures.
- Test concurrency behavior where it matters.

## Gems and Bundler

- Commit `Gemfile.lock` for applications; libraries may keep a range.
- Group development/test gems; avoid pulling runtime gems into development.
- Pin major versions intentionally; read changelogs before upgrades.
- Run `bundle audit` and review new gems (maintainer, license, native extensions).
- Avoid `gem install` into the system for project work; use Bundler.
- Keep binstubs consistent (`bin/`).

## Testing

- Minitest or RSpec per project; do not mix without a reason.
- Unit: pure objects. Integration: real boundaries with isolated data.
- Factories/builders over fixtures for complex graphs; keep them explicit.
- Fixed clocks, deterministic randomness, no sleeps, no external network.
- Cover failures and edge cases, not only happy paths.
- Use SimpleCov for coverage trends, not as a target to game.

## Tooling

- RuboCop with the project's cops; do not disable cops casually.
- `ruby -w` for warnings; `bundle exec` for all project commands.
- Brakeman for Rails security; Bundler Audit for vulnerable gems.
- Rake tasks for project automation where defined.
- CI: install (lockfile) → RuboCop → tests → audit → build.

## Security

- Avoid `eval`, `instance_eval` on untrusted input, and unsafe deserialization
  (`Marshal.load`, YAML unsafe load).
- Use parameterized queries in any database library; never interpolate SQL.
- Validate file paths against traversal; use safe temp files.
- Constant-time comparison for secrets (`BCrypt`, `ActiveSupport::SecurityUtils`).
- Never log secrets or personal data.
- Keep dependencies patched.

## Review checklist

- [ ] Ruby version detected; syntax fits.
- [ ] Idiomatic and readable; no dead or duplicated code.
- [ ] Exceptions specific, rescued narrowly, cleaned up.
- [ ] Shared mutable state and concurrency reviewed.
- [ ] Gems pinned and audited.
- [ ] Tests deterministic, isolated, and covering failures.
- [ ] RuboCop and security scans pass.
- [ ] No unsafe eval/deserialization/SQL interpolation/secrets.

## Anti-patterns

- `rescue => e` with no action.
- Metaprogramming that hides behavior.
- Monkey-patching core classes in application code.
- Threads sharing mutable state without synchronization.
- Unpinned gems or `bundle update` without review.
- `sleep`-based tests.
- `Marshal.load`/unsafe YAML from untrusted data.
- Using Rails helpers as language-level Ruby guidance.

## References

- `references/ruby-tooling-and-testing.md` - Bundler, RuboCop, RSpec/Minitest,
  security, and CI commands.
- `rails` for Rails conventions.
- `web-backend` for server application policy.
- `testing` for test strategy.
