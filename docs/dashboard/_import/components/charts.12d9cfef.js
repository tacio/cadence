import * as Plot from "../../_node/@observablehq/plot@0.6.19/index.eb8ec293.js";
import {compact, count, day, dayLong, el, legend, monthLong, monthShort, percent, table} from "./dom.b8d9f43f.js";

// One picture to a screen reader: its label, with the numbers in the table below it.
function plot(options) {
  const svg = Plot.plot(options);
  svg.setAttribute("role", "img");
  for (const g of svg.querySelectorAll("g[aria-label]")) g.removeAttribute("aria-label");
  return svg;
}

const nextMonth = (iso) => {
  const d = day(iso);
  return new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + 1, 1));
};
const base = {marginTop: 24, marginBottom: 30, style: {fontFamily: "inherit", fontSize: "13px", background: "none", fontVariantNumeric: "normal", overflow: "visible"}};
const millions = (n) => (n === 0 ? "0" : `${n / 1e6}M`);
const tip = {fill: "var(--ground)", stroke: "var(--line)", fontSize: 13, lineHeight: 1.35, textPadding: 10};

// The four tiles: the chosen month and its change against the month before.
export function tiles(monthly, month) {
  const i = monthly.findIndex((d) => d.month === month);
  const now = monthly[i], before = monthly[i - 1];
  const tile = (name, key, show, note) => {
    const change = before && now[key] / before[key] - 1;
    const text = !before ? "First month shown"
      : Math.abs(change) < 0.0005 ? `Same as ${monthShort(before.month)}`
      : `${change > 0 ? "▲" : "▼"} ${percent(Math.abs(change), 1)} from ${monthShort(before.month)}`;
    return el("div", {}, el("dt", {}, name), el("dd", {class: "value"}, show(now[key])), el("dd", {class: "change"}, text), el("dd", {class: "note"}, note));
  };
  return el("dl", {class: "tiles"},
    tile("Monthly active users", "mau", compact, "Active in the 28 days to month end"),
    tile("Daily active users", "dau", compact, "Average day of the month"),
    tile("Stickiness", "stickiness", (n) => percent(n, 1), "Share of monthly users active on a day"),
    tile("Quick ratio", "quick", (n) => n.toFixed(2), "Users gained for each one lost"));
}

export function reach(daily, month, width) {
  const series = [["Monthly", "mau", "var(--c1)"], ["Weekly", "wau", "var(--c2)"], ["Daily", "dau", "var(--c3)"]];
  const rows = daily.map((d) => ({...d, day: day(d.date)}));
  const last = rows.at(-1);
  return plot({
    ...base, width, height: Math.min(420, Math.max(300, width * 0.42)), marginLeft: 36, marginRight: 66,
    ariaLabel: "Line chart of monthly, weekly and daily active users",
    x: {type: "utc", label: null, ticks: [...new Set(daily.map((d) => d.date.slice(0, 7)))].map((m) => day(`${m}-01`)), tickFormat: (d) => monthShort(d.toISOString().slice(0, 10)), tickSize: 0},
    y: {domain: [0, 7e6], ticks: 7, tickFormat: millions, label: null, tickSize: 0},
    marks: [
      Plot.rectY([{}], {x1: day(month), x2: nextMonth(month), y1: 0, y2: 7e6, fill: "var(--wash)"}),
      Plot.gridY({stroke: "var(--line)", strokeOpacity: 1, ticks: 7}),
      ...series.map(([, key, color]) => Plot.lineY(rows, {x: "day", y: key, stroke: color, strokeWidth: 2, strokeLinejoin: "round"})),
      ...series.map(([name, key]) => Plot.text([last], {x: "day", y: key, text: [name], textAnchor: "start", dx: 10, fill: "var(--ink)", fontWeight: 600})),
      Plot.ruleX(rows, Plot.pointerX({x: "day", stroke: "var(--soft)"})),
      Plot.tip(rows, Plot.pointerX({x: "day", y: "mau", ...tip,
        title: (d) => `${dayLong(d.date)}\n${count(d.mau)} monthly\n${count(d.wau)} weekly\n${count(d.dau)} daily`}))
    ]
  });
}

export function reachTable(daily) {
  return table("Active users per day", ["Day", "Monthly", "Weekly", "Daily"], daily.map((d) => [dayLong(d.date), count(d.mau), count(d.wau), count(d.dau)]));
}

const states = [
  ["retained", "Retained", "var(--c1)"],
  ["resurrected", "Resurrected", "var(--c2)"],
  ["new", "New", "var(--c3)"],
  ["churned", "Churned", "var(--c4)"]
];
export const lifecycleLegend = () => legend(states.map(([, name, color]) => [name, color]));

export function lifecycle(rows, month, width) {
  const color = Object.fromEntries(states.map(([k, , c]) => [k, c]));
  const months = [...new Set(rows.map((d) => d.month))].sort();
  const find = (m, s) => rows.find((d) => d.month === m && d.state === s).users;
  const step = (width - 46) / months.length;
  const height = Math.min(440, Math.max(320, width * 0.5));
  return plot({
    ...base, width, height, marginLeft: 40, marginRight: 6,
    ariaLabel: "Stacked bars of retained, resurrected and new users above zero, and churned users below zero, per month",
    x: {type: "band", domain: months, label: null, tickFormat: monthShort, tickSize: 0, padding: Math.max(0.3, 1 - 56 / step)},
    y: {domain: [-4e6, 8e6], ticks: [-4e6, -2e6, 0, 2e6, 4e6, 6e6, 8e6], tickFormat: (n) => millions(Math.abs(n)), label: null, tickSize: 0},
    marks: [
      Plot.gridY({stroke: "var(--line)", strokeOpacity: 1, ticks: [-4e6, -2e6, 2e6, 4e6, 6e6, 8e6]}),
      Plot.barY(rows, {x: "month", y: "users", fill: (d) => color[d.state], order: states.map(([k]) => k), z: "state",
        fillOpacity: (d) => (d.month === month ? 1 : 0.42), insetTop: 1, insetBottom: 1}),
      Plot.ruleY([0], {stroke: "var(--soft)"}),
      Plot.tip(months, Plot.pointerX({x: (m) => m, y: 0, ...tip, title: (m) =>
        [monthLong(m), ...states.map(([k, name]) => `${count(Math.abs(find(m, k)))} ${name.toLowerCase()}`)].join("\n")}))
    ]
  });
}

export function lifecycleTable(rows) {
  const months = [...new Set(rows.map((d) => d.month))].sort();
  return table("Users per lifecycle state", ["Month", ...states.map(([, n]) => n)],
    months.map((m) => [monthLong(m), ...states.map(([k]) => count(Math.abs(rows.find((d) => d.month === m && d.state === k).users)))]));
}

// A real table: the numbers are in the cells, so it needs no separate "Show the numbers".
export function retention(rows, month) {
  const months = [...new Set(rows.map((d) => d.month))].sort().filter((m) => rows.some((d) => d.month === m && d.after === 1));
  const max = Math.max(...rows.map((d) => d.after));
  const after = Array.from({length: max}, (_, i) => i + 1);
  return el("div", {class: "scroll", tabindex: "0", role: "region", "aria-label": "Retention by month joined"},
    el("table", {class: "heat"},
      el("thead", {}, el("tr", {}, el("th", {scope: "col"}, "Joined"), ...after.map((n) => el("th", {scope: "col"}, n === 1 ? "1 month" : `${n}`)))),
      el("tbody", {}, ...months.map((m) => el("tr", {class: m === month ? "on" : null},
        el("th", {scope: "row"}, monthShort(m)),
        ...after.map((n) => {
          const d = rows.find((r) => r.month === m && r.after === n);
          if (!d) return el("td", {class: "none"});
          const l = d.rate >= 0.2 ? 4 : d.rate >= 0.15 ? 3 : d.rate >= 0.12 ? 2 : d.rate >= 0.11 ? 1 : 0;
          return el("td", {class: `h${l}`, title: `${count(d.rate * d.size)} of ${count(d.size)} users`}, percent(d.rate));
        }))))));
}

export function depth(rows, month, width) {
  const now = rows.filter((d) => d.month === month);
  const step = (width - 42) / 28;
  return plot({
    ...base, width, height: 320, marginLeft: 36, marginRight: 6, marginBottom: 44,
    ariaLabel: `Bars of ${monthLong(month)} monthly users by the number of days they were active, 1 to 28`,
    x: {type: "band", domain: now.map((d) => d.days), label: null, ticks: [1, 7, 14, 21, 28], tickSize: 0, padding: Math.max(0.15, 1 - 24 / step)},
    y: {domain: [0, 0.5], ticks: 5, tickFormat: (n) => percent(n), label: null, tickSize: 0},
    marks: [
      Plot.gridY({stroke: "var(--line)", strokeOpacity: 1, ticks: 5}),
      Plot.barY(now, {x: "days", y: "share", fill: "var(--c1)", ry2: 0, rx: Math.min(3, step / 5)}),
      Plot.text(now.slice(0, 1), {x: "days", y: "share", text: (d) => `${percent(d.share)} came on one day only`, textAnchor: "start", dx: step / 2 + 4, dy: 8, fontWeight: 600, fontSize: 15, fill: "var(--ink)"}),
      Plot.axisX([1, 7, 14, 21, 28], {tickSize: 0, label: "Days active, out of 28", labelAnchor: "center", labelArrow: "none", labelOffset: 40}),
      Plot.tip(now, Plot.pointerX({x: "days", y: "share", ...tip, title: (d) => `${count(d.users)} users\nActive on ${d.days} of 28 days\n${percent(d.share, 1)} of monthly users`}))
    ]
  });
}

export function depthTable(rows, month) {
  return table(`Monthly users by days active, ${monthLong(month)}`, ["Days active", "Users", "Share"],
    rows.filter((d) => d.month === month).map((d) => [`${d.days}`, count(d.users), percent(d.share, 1)]));
}

// Two bars, one for accounts and one for events, split the same way.
export function bots(rows, month) {
  const now = rows.filter((d) => d.month === month);
  const bar = (name, key, unit) => {
    const total = now.reduce((s, d) => s + d[key], 0);
    const bot = now.filter((d) => d.bot).reduce((s, d) => s + d[key], 0) / total;
    const share = percent(bot, bot < 0.01 ? 1 : 0);
    return el("div", {class: "split"},
      el("p", {}, el("b", {}, share), ` of ${name} are bots`),
      el("div", {class: "bar", role: "img", "aria-label": `${share} bots, the rest human, of ${compact(total)} ${unit}`},
        el("i", {class: "bot", style: `flex:${bot}`}), el("i", {class: "human", style: `flex:${1 - bot}`})),
      el("p", {class: "note"}, `${compact(total)} ${unit} in ${monthLong(month)}`));
  };
  return el("div", {}, bar("accounts", "accounts", "accounts"), bar("events", "events", "events"),
    legend([["Bots", "var(--c4)"], ["Humans", "var(--c1)"]]));
}

export function botsTable(rows, month) {
  const names = {human: "Human", "[bot] login": "Login ends in [bot]", "bot-like login": "Bot-like login", "known bot list": "Known bot list", "over 500 events in a day": "Over 500 events in a day"};
  return table(`Accounts and events, ${monthLong(month)}`, ["Account type", "Accounts", "Events"],
    rows.filter((d) => d.month === month).sort((a, b) => b.events - a.events).map((d) => [names[d.type] ?? d.type, count(d.accounts), count(d.events)]));
}
