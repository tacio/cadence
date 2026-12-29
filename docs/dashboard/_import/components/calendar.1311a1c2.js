import {count, day, dayLong, el, monthLong, monthShort, table} from "./dom.b8d9f43f.js";

// The month filter: real radio buttons, so arrow keys and screen readers work.
export function monthPicker(months) {
  const group = el("fieldset", {class: "picker"});
  const inputs = months.map((m) => {
    const input = el("input", {type: "radio", name: "month", id: `m-${m}`, value: m});
    group.append(input, el("label", {for: `m-${m}`, title: monthLong(m)}, monthShort(m)));
    return input;
  });
  group.setAttribute("role", "radiogroup");
  group.setAttribute("aria-label", "Month");
  group.pick = (m) => {
    inputs.find((i) => i.value === m).checked = true;
    group.value = m;
    group.dispatchEvent(new Event("input", {bubbles: true}));
  };
  group.addEventListener("change", (e) => group.pick(e.target.value));
  inputs.at(-1).checked = true;
  group.value = months.at(-1);
  return group;
}

// Five equal steps between round numbers, like the contribution graph on a GitHub profile.
const steps = [500e3, 600e3, 700e3, 800e3];
const level = (n) => steps.filter((s) => n >= s).length;

// One square per day, weeks as columns and Monday on top, so weekends form a band along the bottom.
export function calendar(daily, picker) {
  const first = (day(daily[0].date).getUTCDay() + 6) % 7;
  const column = (i) => Math.floor((i + first) / 7) + 1;
  const weeks = column(daily.length - 1);

  const readout = el("p", {class: "readout"});
  const rest = () => {
    const top = daily.reduce((a, b) => (b.dau > a.dau ? b : a));
    readout.replaceChildren("Busiest day: ", el("b", {}, count(top.dau)), ` on ${dayLong(top.date)}`);
  };
  rest();

  const cells = daily.map((d, i) =>
    el("i", {"data-i": i, class: `l${level(d.dau)}`, style: `grid-area:${((i + first) % 7) + 2}/${column(i) + 1}`}));
  const labels = [...new Set(daily.map((d) => d.date.slice(0, 7)))].map((m) => {
    const inMonth = daily.map((d, i) => (d.date.startsWith(m) ? i : -1)).filter((i) => i >= 0);
    // A label starts in the first week that begins in the month, so two months never share a column.
    const start = column(inMonth[0]) + (inMonth[0] && (inMonth[0] + first) % 7 ? 1 : 0);
    return el("span", {"data-m": `${m}-01`, style: `grid-area:1/${start + 1}/2/${column(inMonth.at(-1)) + 2}`}, monthShort(`${m}-01`));
  });
  const names = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"].map((n, i) =>
    el("span", {class: "weekday", style: `grid-area:${i + 2}/1`}, n));

  const grid = el("div", {
    class: "calendar",
    style: `--weeks:${weeks}`,
    role: "img",
    "aria-label": "Calendar of daily active users from October 2024 to April 2025. Saturdays and Sundays are clearly paler than weekdays, and the last two weeks of December are the quietest."
  }, ...labels, ...names, ...cells);

  const over = (e) => {
    const cell = document.elementFromPoint(e.clientX, e.clientY)?.closest?.("[data-i]");
    if (!cell || !grid.contains(cell)) return;
    const d = daily[cell.dataset.i];
    readout.replaceChildren(el("b", {}, count(d.dau)), ` active users on ${dayLong(d.date)}`);
  };
  grid.addEventListener("pointermove", over);
  grid.addEventListener("pointerdown", over);
  grid.addEventListener("pointerleave", rest);
  grid.addEventListener("click", (e) => {
    const i = e.target.dataset?.i;
    const m = i ? `${daily[i].date.slice(0, 7)}-01` : e.target.dataset?.m;
    if (m) picker.pick(m);
  });

  const mark = () => labels.forEach((l) => l.classList.toggle("on", l.dataset.m === picker.value));
  picker.addEventListener("input", mark);
  mark();

  const scale = el("p", {class: "scale"}, "Under 500K",
    ...[0, 1, 2, 3, 4].map((l) => el("i", {class: `l${l}`, "aria-hidden": "true"})), "Over 800K");
  return el("figure", {}, grid, el("figcaption", {}, readout, scale));
}

export function calendarTable(daily) {
  return table("Daily active users", ["Day", "Users"], daily.map((d) => [dayLong(d.date), count(d.dau)]));
}
