import { ready, updated } from "../shared.mjs";

export default {
  name: "Plotly Dash",
  url: "http://localhost:8102/",
  ready,
  updated,
  filter: async (page, month) => {
    await page.click("#month");
    await page.locator(`.dash-dropdown-options ::-p-text(${month})`).click();
  },
};
