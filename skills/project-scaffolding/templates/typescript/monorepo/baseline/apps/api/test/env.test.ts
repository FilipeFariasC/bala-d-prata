import { describe, expect, it } from "vitest";
import { loadEnvironment } from "../src/config/env.js";

describe("loadEnvironment", () => {
  it("applies safe development defaults", () => {
    const environment = loadEnvironment({});
    expect(environment).toEqual({
      NODE_ENV: "development",
      HOST: "127.0.0.1",
      PORT: 3000,
      LOG_LEVEL: "info",
    });
  });

  it("rejects an invalid port", () => {
    expect(() => loadEnvironment({ PORT: "not-a-port" })).toThrow(/Invalid environment/);
  });
});
