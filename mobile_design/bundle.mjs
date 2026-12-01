import { mkdir, readFile, writeFile } from "node:fs/promises";

const dist = new URL("./dist/", import.meta.url);
const destination = new URL("../assets/mobile/", import.meta.url);
const fonts = new URL("./src/fonts/", import.meta.url);
const html = await readFile(new URL("index.html", dist), "utf8");
const script = html.match(/<script type="module"[^>]* src="([^"]+)"[^>]*><\/script>/);
const stylesheet = html.match(/<link rel="stylesheet"[^>]* href="([^"]+)"[^>]*>/);

if (!script || !stylesheet) throw new Error("Expected one script and stylesheet in the Vite build");

const [javascript, css, dmSansLicense, instrumentSerifLicense] = await Promise.all([
  readFile(new URL(script[1], dist), "utf8"),
  readFile(new URL(stylesheet[1], dist), "utf8"),
  readFile(new URL("dmsans-OFL.txt", fonts), "utf8"),
  readFile(new URL("instrumentserif-OFL.txt", fonts), "utf8"),
]);
const policy =
  "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; font-src data:; img-src data:; base-uri 'none'; form-action 'none'";
const bundle = html
  .replace(
    "<title>",
    `<meta http-equiv="Content-Security-Policy" content="${policy}" />\n    <title>`,
  )
  .replace(
    script[0],
    () => `<script type="module">${javascript.replaceAll(/<\/script/gi, "<\\/script")}</script>`,
  )
  .replace(stylesheet[0], () => `<style>${css}</style>`);

await mkdir(destination, { recursive: true });
await Promise.all([
  writeFile(new URL("index.html", destination), bundle),
  writeFile(new URL("font-licenses.txt", destination), `${dmSansLicense}\n\n${instrumentSerifLicense}`),
]);
