import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    environment: "jsdom",
    // The scaffold has no tests yet; the first implementation slice adds them.
    passWithNoTests: true,
  },
});
