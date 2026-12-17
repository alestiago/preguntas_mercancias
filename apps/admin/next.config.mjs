import path from "node:path";

/** @type {import("next").NextConfig} */
export default {
  devIndicators: false,
  // Share the Inter files already bundled with the Flutter UI kit.
  turbopack: { root: path.resolve(import.meta.dirname, "../..") },
};
