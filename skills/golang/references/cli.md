# Go CLI Pattern

## run() pattern

```go
func main() {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	if err := run(ctx, os.Args[1:], os.Stdout, os.Stderr); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func run(ctx context.Context, args []string, stdout, stderr io.Writer) error {
	fs := flag.NewFlagSet("app", flag.ContinueOnError)
	fs.SetOutput(stderr)
	timeout := fs.Duration("timeout", 30*time.Second, "timeout")
	if err := fs.Parse(args); err != nil {
		return err
	}
	_ = timeout
	_ = ctx
	return nil
}
```

Benefits: testable, no global flag state, explicit IO.

## Rules

- Usage to stderr.
- Output data to stdout.
- Errors to stderr.
- Exit only in `main`.
- Support `-h`.
- Respect context cancellation.
