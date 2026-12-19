import { defineCloudflareConfig } from "@opennextjs/cloudflare";

// No incremental cache: the same "no cache" choice as the vinext variant.
export default defineCloudflareConfig({});
