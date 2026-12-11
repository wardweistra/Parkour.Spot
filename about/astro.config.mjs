import {defineConfig} from "astro/config";
import sitemap from "@astrojs/sitemap";
import {existsSync, readFileSync} from "node:fs";
import {fileURLToPath} from "node:url";

const outDir = new URL("./dist/", import.meta.url);

/** Pages rendered with `<meta name="robots" content="noindex">` (BaseLayout `noIndex`). */
function isNoIndex(path) {
  const file = fileURLToPath(
    new URL(`.${path.replace(/\/?$/, "/")}index.html`, outDir),
  );
  if (!existsSync(file)) return false;
  return readFileSync(file, "utf8").includes('<meta name="robots" content="noindex"');
}

export default defineConfig({
  site: "https://about.parkour.spot",
  trailingSlash: "never",
  // Astro 7 defaults to JSX whitespace collapsing, which drops spaces between
  // inline elements. Keep the HTML-aware behavior this site was built with.
  compressHTML: true,
  build: {
    format: "directory",
  },
  integrations: [
    sitemap({
      filter: (page) => {
        const path = new URL(page).pathname;
        return path !== "/blog" && !isNoIndex(path);
      },
    }),
  ],
});
