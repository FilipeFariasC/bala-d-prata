import { describe, expect, it } from "vitest";
import { loadClientConfig } from "./env.js";

describe("loadClientConfig", () => {
  it("falls back to the project title", () => {
    expect(loadClientConfig({}).VITE_APP_TITLE).toBe("__PROJECT_TITLE__");
  });

  it("rejects an empty title", () => {
    expect(() => loadClientConfig({ VITE_APP_TITLE: "" })).toThrow(/Invalid client configuration/);
  });
});
