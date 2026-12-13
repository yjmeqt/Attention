import { cloudflareTest } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";

export default defineConfig({
  plugins: [
    cloudflareTest({
      wrangler: { configPath: "./wrangler.jsonc" },
      // Tests run with uploads on, whatever the deployed switch says; most upload without an assertion, and test/attest.test.ts checks "require" itself.
      miniflare: { bindings: { IMAGE_KEY: "test-key", ATTEST_MODE: "log", UPLOADS_ENABLED: "true" } },
    }),
  ],
});
