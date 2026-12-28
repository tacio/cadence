// Small helpers. Text always goes in as text, never as markup.
export function el(tag, props = {}, ...children) {
  const node = document.createElement(tag);
  for (const [k, v] of Object.entries(props)) {
    if (v == null) continue;
    if (k === "class") node.className = v;
    else if (k === "style") node.style.cssText = v;
    else if (k.startsWith("on")) node.addEventListener(k.slice(2), v);
    else node.setAttribute(k, v);
  }
  node.append(...children.filter((c) => c != null));
  return node;
}

export const day = (iso) => new Date(`${iso}T00:00:00Z`);
const format = (options) => {
  const f = new Intl.DateTimeFormat("en-GB", {timeZone: "UTC", ...options});
  return (iso) => f.format(day(iso));
};
export const monthShort = format({month: "short"});
export const monthLong = format({month: "long", year: "numeric"});
export const dayLong = format({weekday: "long", day: "numeric", month: "long", year: "numeric"});

export const count = (n) => Math.round(n).toLocaleString("en-US");
export const percent = (n, digits = 0) => `${(n * 100).toFixed(digits)}%`;
export function compact(n) {
  const a = Math.abs(n);
  if (a >= 1e6) return `${(n / 1e6).toFixed(2)}M`;
  if (a >= 1e3) return `${Math.round(n / 1e3)}K`;
  return `${n}`;
}

// Every chart has its numbers behind this, so nothing depends on hovering or on seeing colour.
export function table(caption, head, rows) {
  return el("details", {class: "numbers"},
    el("summary", {}, "Show the numbers"),
    el("div", {class: "scroll", tabindex: "0", role: "region", "aria-label": caption},
      el("table", {},
        el("caption", {}, caption),
        el("thead", {}, el("tr", {}, ...head.map((h) => el("th", {scope: "col"}, h)))),
        el("tbody", {}, ...rows.map(([first, ...rest]) =>
          el("tr", {}, el("th", {scope: "row"}, first), ...rest.map((c) => el("td", {}, c)))))
      )
    )
  );
}

export function legend(items) {
  return el("ul", {class: "legend"}, ...items.map(([name, color]) =>
    el("li", {}, el("i", {style: `background:${color}`, "aria-hidden": "true"}), name)));
}
