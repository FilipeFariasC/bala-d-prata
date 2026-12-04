# Go Testing

## Table-driven

```go
func TestParse(t *testing.T) {
	tests := []struct {
		name    string
		in      string
		want    int
		wantErr bool
	}{
		{name: "ok", in: "42", want: 42},
		{name: "bad", in: "x", wantErr: true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := Parse(tt.in)
			if tt.wantErr {
				if err == nil { t.Fatal("expected error") }
				return
			}
			if err != nil { t.Fatalf("unexpected error: %v", err) }
			if got != tt.want { t.Fatalf("got %d want %d", got, tt.want) }
		})
	}
}
```

## Practices

- `t.Helper()` in test helpers.
- `t.Cleanup()` for cleanup.
- `t.TempDir()` for temp files.
- Avoid sleeps; use channels/conditions/fake clocks.
- Run with `-race -count=1` when feasible.

## Fuzz

```go
func FuzzParse(f *testing.F) {
	f.Add("42")
	f.Fuzz(func(t *testing.T, s string) { _, _ = Parse(s) })
}
```

## Benchmarks

```go
func BenchmarkParse(b *testing.B) {
	for b.Loop() { _, _ = Parse("42") }
}
```

Use `b.Loop()` on Go 1.24+; older code uses `for i := 0; i < b.N; i++`.
