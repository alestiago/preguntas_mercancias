import path from "node:path";

const root = path.resolve(import.meta.dirname, "../..");

/** @type {import("next").NextConfig} */
export default {
  devIndicators: false,
  experimental: { authInterrupts: true },
  output: process.env.BUILD_STANDALONE === "1" ? "standalone" : undefined,
  outputFileTracingRoot: root,
  turbopack: { root },
};
