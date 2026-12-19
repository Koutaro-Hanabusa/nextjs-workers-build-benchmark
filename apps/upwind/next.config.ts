import { createRequire } from "node:module";

import type { NextConfig } from "next";

const config: NextConfig = {
  adapterPath: createRequire(import.meta.url).resolve("@stayingupwind/adapter"),
  typescript: { ignoreBuildErrors: true },
};

export default config;
