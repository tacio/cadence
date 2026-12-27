// The average DAU tile shows the same number in every tool, so it tells when a page shows the right month.
import fs from "node:fs";

const rows = fs
  .readFileSync(new URL("./data/daily.csv", import.meta.url), "utf8")
  .trim()
  .split("\n")
  .slice(1)
  .map((line) => line.split(","));

function average(month) {
  const dau = rows.filter((r) => r[1] === month).map((r) => Number(r[2]));
  return Math.round(dau.reduce((a, b) => a + b, 0) / dau.length);
}

// True when the number is on the page and a chart is drawn. Thousands separators are ignored.
export const updated = (month) => `(() => {
  const numbers = document.body.innerText.replace(/[^0-9\\n]/g, "").split("\\n");
  return numbers.includes("${average(month)}") && !!document.querySelector("svg path, canvas");
})()`;

export const ready = updated("2026-06");
