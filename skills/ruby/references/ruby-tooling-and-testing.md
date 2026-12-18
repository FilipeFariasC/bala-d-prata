# Ruby tooling and testing

## Bundler

```sh
bundle install
bundle exec rspec
bundle exec rubocop
bundle audit check --update
bundle outdated
```

- Commit `Gemfile.lock` for applications.
- Use groups (`development`, `test`) and avoid loading development gems in production.
- Prefer `bundle exec` for every project command.
- Review Gemfile changes like code: maintainer, license, native extensions,
  transitive dependencies, and version constraints.
- Use `bundle config set --local path vendor/bundle` only when the project does.

## RuboCop

```sh
bundle exec rubocop
bundle exec rubocop --auto-correct-all   # review every change
```

- Keep the project's `.rubocop.yml`; do not disable cops to make code pass.
- Prefer the `rubocop-rails`, `rubocop-rspec`, and performance cops when the project uses them.
- New code should be clean even if legacy files are excluded.

## RSpec

```ruby
RSpec.describe Cart do
  subject(:cart) { described_class.new }

  it "adds an item" do
    cart.add(item)
    expect(cart.items).to contain_exactly(item)
  end

  it "rejects a negative quantity" do
    expect { cart.add(item, quantity: -1) }.to raise_error(ArgumentError)
  end
end
```

- `describe` the behavior, `context` the conditions, `it` one expectation.
- Prefer `let`/`subject` for setup, factories for complex graphs.
- Avoid shared mutable state between examples.
- Use `travel_to`/`freeze_time` for clocks, not `sleep`.
- Mock only external boundaries; do not mock the object under test.
- Run examples in random order to expose order dependence.
- Use `--profile`/`--fail-fast` locally; keep CI deterministic.

## Minitest

```ruby
class CartTest < Minitest::Test
  def test_adds_item
    cart = Cart.new
    cart.add(item)
    assert_equal [item], cart.items
  end
end
```

- Use fixtures deliberately; avoid global mutable fixtures.
- Prefer plain assertions over implementation coupling.
- Use `minitest/mock` sparingly and restore stubs.

## Other tools

| Tool | Purpose |
|---|---|
| `brakeman` | Rails security static analysis |
| `bundler-audit` | Vulnerable gem check |
| `standardrb` | Alternative style checker if the project uses it |
| `ruby -w` | Warnings during test runs |
| `sorbet`/`rbs`/`steep` | Type checking if the project uses it |
| `simplecov` | Coverage trends |
| `rubocop-rspec` | RSpec style |

## CI order

1. Install Ruby and gems from the lockfile.
2. Lint (`rubocop` / `standardrb`).
3. Type check if configured.
4. Unit and integration tests.
5. Security scans (`brakeman`, `bundler-audit`).
6. Build/package if applicable.

Record exact versions and commands in the change report.
