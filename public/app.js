const output = document.getElementById("time");

async function refresh() {
  const res = await fetch("/api/time");
  const { now } = await res.json();
  output.textContent = new Date(now).toLocaleTimeString();
}

document.getElementById("refresh").addEventListener("click", refresh);
refresh();

const root = document.documentElement;
const toggle = document.getElementById("theme-toggle");

function applyTheme(theme) {
  root.dataset.theme = theme;
  toggle.setAttribute("aria-pressed", String(theme === "dark"));
}

const saved = localStorage.getItem("theme");
applyTheme(
  saved ?? (matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light"),
);

toggle.addEventListener("click", () => {
  const next = root.dataset.theme === "dark" ? "light" : "dark";
  localStorage.setItem("theme", next);
  applyTheme(next);
});
