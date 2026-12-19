import { pino } from "pino";

// Defense in depth only: call sites must still never log credentials, tokens,
// cookies, or personal data.
const redactedPaths = [
  "req.headers.authorization",
  "req.headers.cookie",
  "*.password",
  "*.token",
  "*.secret",
];

export function createLogger(level: string) {
  return pino({ level, redact: redactedPaths });
}

export type Logger = ReturnType<typeof createLogger>;
