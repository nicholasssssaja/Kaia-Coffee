import { cpSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";

const url = process.env.SUPABASE_URL;
const key = process.env.SUPABASE_PUBLISHABLE_KEY;
if (!/^https:\/\/[a-z0-9]+\.supabase\.co$/.test(url) || !/^sb_publishable_[\w-]+$/.test(key)) {
  throw new Error("Set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY. Only publishable keys are allowed.");
}

// Copy only the website. SQL, docs and local settings stay out of the deployment.
mkdirSync("dist", { recursive: true });
for (const file of ["index.html", "styles.css", "script.js", "assets"]) {
  cpSync(file, "dist/" + file, { recursive: true });
}
const source = readFileSync("catalog.js", "utf8");
writeFileSync("dist/catalog.js", source
  .replace("__SUPABASE_URL__", url)
  .replace("__SUPABASE_PUBLISHABLE_KEY__", key));
