import { ready, updated } from "../shared.mjs";

export default {
  name: "Apache ECharts, static page",
  url: "http://localhost:8101/",
  ready,
  updated,
  filter: (page, month) => page.select("#month", month),
};
