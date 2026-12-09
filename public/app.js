const output = document.getElementById("time");

async function refresh() {
  const res = await fetch("/api/time");
  const { now } = await res.json();
  output.textContent = new Date(now).toLocaleTimeString();
}

document.getElementById("refresh").addEventListener("click", refresh);
refresh();
