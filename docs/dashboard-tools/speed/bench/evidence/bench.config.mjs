import { ready, updated } from "../shared.mjs";

export default {
  name: "Evidence",
  url: "http://localhost:8105/",
  ready,
  updated,
  filter: async (page, month) => {
    await page.click("button#month");
    await page.locator(`[role="option"] ::-p-text(${month})`).click();
  },
};
