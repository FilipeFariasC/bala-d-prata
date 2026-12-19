import Fastify from "fastify";
import { loadEnvironment } from "./config/env.js";
import { registerHealthRoute } from "./http/health.js";
import { registerSecurityHeaders } from "./http/security-headers.js";
import { createLogger } from "./observability/logger.js";

const environment = loadEnvironment();
const app = Fastify({
  loggerInstance: createLogger(environment.LOG_LEVEL),
});

registerSecurityHeaders(app, {
  secureTransport: environment.NODE_ENV === "production",
});
registerHealthRoute(app);

try {
  await app.listen({ host: environment.HOST, port: environment.PORT });
} catch (error) {
  app.log.error(error);
  process.exitCode = 1;
}
