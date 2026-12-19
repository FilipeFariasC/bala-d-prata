import Fastify from "fastify";
import { describe, expect, it } from "vitest";
import { registerHealthRoute } from "../src/http/health.js";

describe("GET /healthz", () => {
  it("reports liveness without exposing configuration", async () => {
    const app = Fastify();
    registerHealthRoute(app);

    const response = await app.inject({ method: "GET", url: "/healthz" });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual({ status: "ok" });
    await app.close();
  });
});
