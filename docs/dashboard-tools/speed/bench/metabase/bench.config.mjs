import { ready, updated } from "../shared.mjs";

export default {
  name: "Metabase",
  url: `http://localhost:8106/public/dashboard/${process.env.METABASE_LINK}`,
  ready,
  updated,
  filter: async (page, month) => {
    await page.click('[data-testid="parameter-value-widget-target"]');
    await page.locator(`[data-testid="${month}-filter-value"]`).click();
    await page.locator("button ::-p-text(filter)").setTimeout(3000).click();
  },
};
