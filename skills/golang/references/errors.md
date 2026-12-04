# Go Error Handling

## Rules

- Return `error` last.
- Handle immediately: `if err != nil { return ... }`.
- Add context: `fmt.Errorf("open %s: %w", path, err)`.
- Keep messages lowercase, no trailing punctuation.
- Do not log and return the same error unless at top boundary.

## Inspection

```go
if errors.Is(err, fs.ErrNotExist) { ... }
var pathErr *fs.PathError
if errors.As(err, &pathErr) { ... }
```

## Sentinels vs typed errors

- Sentinel: stable branch condition (`ErrNotFound`). Keep few.
- Typed error: needs structured fields.
- Wrap both with `%w` to preserve matching.

## Boundaries

- Translate internal errors to API/CLI/HTTP responses at edges.
- Do not expose internal SQL/filesystem details to untrusted clients.
- Panic/recover only for programmer bugs; recover in server/worker boundary and log stack/trace.

## Patterns

```go
func load(path string) ([]byte, error) {
	b, err := os.ReadFile(path)
	if err != nil {
		return nil, fmt.Errorf("read file %s: %w", path, err)
	}
	return b, nil
}
```

Avoid:
```go
if err != nil {
	log.Printf("error: %v", err) // and then also return err: double log
	return err
}
```
