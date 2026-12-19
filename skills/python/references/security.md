# Security

Baseline hygiene for Python code. Regulated workloads also load `devsecops`
and the privacy rules.

## Input and output

- Validate every external input at the boundary (HTTP, CLI, file, queue, env)
  into typed domain objects before use.
- Encode output for its context; templates escape by default, `markupsafe`
  for HTML, JSON serializers for JSON.
- Never build SQL, shell, or HTML by string concatenation with user data.

## Injection

- **SQL:** parameterized queries only.

```python
cursor.execute("SELECT id FROM orders WHERE customer_id = %s", (customer_id,))
```

  ORMs still need parameterized filters; never `text()` with interpolation.
- **Shell:** `subprocess.run(["cmd", *args], check=True, timeout=30)`; no
  `shell=True`; never interpolate user data into a command string.
- **Code:** no `eval`, `exec`, or `compile` on untrusted input.
- **Templates:** use the engine's sandbox and autoescape; no `|safe` on user
  data.
- **LDAP/XPath/NoSQL:** parameterize with the driver's API.

## Deserialization

- `json` is safe, but validate its shape.
- `yaml.safe_load` only; never `yaml.load` without `SafeLoader`.
- No `pickle`, `shelve`, or `marshal` on untrusted data.
- XML: `defusedxml` (or an equivalent hardened parser) and disable entity
  expansion; avoid `xml.etree` on untrusted input.
- CSV and archives: bound size and entry count, reject absolute or `..` paths
  (zip-slip).

## Files and paths

- Treat user paths as untrusted:

```python
base = Path("/srv/data").resolve()
candidate = (base / user_path).resolve()
if not candidate.is_relative_to(base):
    raise ValueError("path escapes the data directory")
```

- Create temp files with `tempfile` and restrictive permissions.
- Never follow symlinks implicitly; check `is_symlink()` where it matters.

## Secrets

- Load from the environment or a secret manager; never hard-code or commit.
- Never log or include secrets in exception messages.
- Compare secrets with `hmac.compare_digest`.
- Generate tokens with `secrets`, never `random`.
- Hash passwords with a vetted library (argon2, bcrypt, scrypt via `hashlib`),
  never plain SHA-256.
- Redact at the logging formatter and at call sites.

## Network and TLS

- Verify TLS (the default). Never pass `verify=False` or `ssl._create_unverified_context()`.
- Set timeouts on every client call.
- For SSRF-prone features, allowlist hosts and resolve before connecting.
- Expose least-privilege bind addresses; do not default to `0.0.0.0`.

## Authentication and sessions

- Use vetted libraries; do not roll your own crypto.
- Cookies: `HttpOnly`, `Secure`, `SameSite`, scoped domain and path.
- CSRF protection for cookie-authenticated state-changing requests.
- Constant-time comparisons for tokens and signatures.

## Dependencies and supply chain

- Pin and lock dependencies (`uv.lock`); review new ones for maintenance,
  license, and transitive weight.
- Run `pip-audit` in CI; run `bandit` on source.
- No `curl | sh` installs; no executing code from downloads at build time.
- Do not disable certificate or integrity checks to make builds pass.

## Randomness and crypto

- `secrets` for security values; `random` is not cryptographic.
- Use the `hmac` and `hashlib.scrypt` APIs as documented; prefer high-level libraries.

## Anti-patterns

- `shell=True`, `eval`, `pickle.loads`, `yaml.load`, `verify=False`.
- Secrets in code, tests, fixtures, or logs.
- Trusting file extension or `Content-Type` for validation.
- Unbounded decompression or upload size.
- Broad file permissions (`chmod 777`).
- Hand-rolled password hashing or token generation with `random`.
