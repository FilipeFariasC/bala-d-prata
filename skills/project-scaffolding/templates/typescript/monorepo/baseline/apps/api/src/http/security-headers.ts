import type { FastifyInstance } from "fastify";

const contentSecurityPolicy = [
  "base-uri 'self'",
  "default-src 'self'",
  "form-action 'self'",
  "frame-ancestors 'none'",
  "img-src 'self' data:",
  "object-src 'none'",
  "script-src 'self'",
  "style-src 'self'",
].join("; ");

export type SecurityHeaderOptions = {
  secureTransport: boolean;
};

export function registerSecurityHeaders(
  app: FastifyInstance,
  { secureTransport }: SecurityHeaderOptions,
): void {
  app.addHook("onSend", async (_request, reply, payload) => {
    reply.header("Content-Security-Policy", contentSecurityPolicy);
    reply.header("Referrer-Policy", "no-referrer");
    reply.header("X-Content-Type-Options", "nosniff");
    reply.header("X-Frame-Options", "DENY");
    if (secureTransport) {
      reply.header("Strict-Transport-Security", "max-age=31536000; includeSubDomains");
    }
    return payload;
  });
}
