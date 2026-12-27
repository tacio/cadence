// Time one dashboard page in real Chrome: size, first chart, and the wait after a month filter change.
//
//   npm i puppeteer-core && node bench.mjs <tool folder>/bench.config.mjs [runs]
//
// The config exports { name, url, ready, filter, updated }. ready and updated(month) are expressions that are
// true in the page once it shows that month; filter(page, month) operates the month control like a visitor would.
// Network is held at 20 Mbit/s with 40 ms round trips. Every run starts with an empty cache.
import puppeteer from "puppeteer-core";
import path from "node:path";
import fs from "node:fs";

const file = path.resolve(process.argv[2]);
const runs = Number(process.argv[3] ?? 5);
const config = (await import(file)).default;
const median = (list) => [...list].sort((a, b) => a - b)[Math.floor(list.length / 2)];
const browser = await puppeteer.launch({
  executablePath: process.env.CHROME ?? "/usr/bin/google-chrome",
  args: ["--no-sandbox", "--proxy-bypass-list=<-loopback>", "--proxy-server=direct://"].concat(config.args ?? []),
});
const results = [];
for (let run = 0; run < runs; run++) {
  const context = await browser.createBrowserContext();
  const page = await context.newPage();
  await page.setViewport({ width: 1280, height: 900 });
  const cdp = await page.createCDPSession();
  await cdp.send("Network.enable");
  await cdp.send("Network.setCacheDisabled", { cacheDisabled: true });
  await cdp.send("Network.emulateNetworkConditions", {
    offline: false, latency: 40, downloadThroughput: 20e6 / 8, uploadThroughput: 20e6 / 8,
  });
  let bytes = 0;
  cdp.on("Network.loadingFinished", (e) => (bytes += e.encodedDataLength));
  const start = performance.now();
  await page.goto(config.url, { waitUntil: "commit" }).catch(() => page.goto(config.url));
  await page.waitForFunction(config.ready, { polling: 25, timeout: 120000 });
  const firstChart = performance.now() - start;
  await new Promise((r) => setTimeout(r, 1500));
  const pageBytes = bytes;
  const waits = [];
  for (const month of ["2026-03", "2025-09", "2026-05"]) {
    const t = performance.now();
    await config.filter(page, month);
    await page.waitForFunction(config.updated(month), { polling: 25, timeout: 60000 });
    waits.push(performance.now() - t);
    await new Promise((r) => setTimeout(r, 700));
  }
  if (run === runs - 1) await page.screenshot({ path: path.join(path.dirname(file), "page.png") });
  results.push({ firstChart, filter: median(waits), pageBytes });
  await context.close();
}
await browser.close();
const summary = {
  tool: config.name,
  runs,
  page_mb: +(median(results.map((r) => r.pageBytes)) / 1e6).toFixed(2),
  first_chart_s: +(median(results.map((r) => r.firstChart)) / 1000).toFixed(2),
  filter_s: +(median(results.map((r) => r.filter)) / 1000).toFixed(2),
};
fs.writeFileSync(process.env.OUT ?? path.join(path.dirname(file), "result.json"), JSON.stringify(summary, null, 2) + "\n");
console.log(summary);
