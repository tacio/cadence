import { ready, updated } from "../shared.mjs";

// Run once against `dct serve --no-cache` (every month is new to the server) and once with the default cache.
const cached = process.env.DCT_CACHE === "on";
export default {
  name: cached ? "dbt Charts, month seen before" : "dbt Charts, month not seen before",
  url: `http://localhost:${cached ? 8114 : 8104}/charts/kpis/`,
  ready,
  updated,
  filter: async (page, month) => {
    await page.locator('[role="combobox"], .dbt-select-trigger, .dbt-select button').click();
    await page.locator(`.dbt-select-option[data-value="${month}"]`).click();
  },
};
