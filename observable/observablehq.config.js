// Observable Framework trial. Builds a static site into docs/observable, which GitHub Pages serves as is.
export default {
  title: "GH Cadence",
  root: "src",
  output: "../docs/observable",
  pages: [],
  sidebar: false,
  toc: false,
  pager: false,
  search: false,
  header: "",
  footer: "",
  style: "style.css",
  globalStylesheets: [], // the default is a Google Fonts sheet; the page ships its own font instead
  head: '<meta name="description" content="Daily, weekly and monthly active users of GitHub, October 2024 to April 2025, from GH Archive.">'
};
