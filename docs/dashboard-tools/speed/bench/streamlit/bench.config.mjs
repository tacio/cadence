import { ready, updated } from "../shared.mjs";

export default {
  name: "Streamlit",
  url: "http://localhost:8113/",
  ready,
  updated,
  filter: async (page, month) => {
    await page.click('[data-testid="stSelectbox"] input');
    await page.keyboard.type(month);
    await page.keyboard.press("Enter");
  },
};
