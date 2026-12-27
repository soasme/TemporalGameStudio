// The page of all recipes: type a word, and only what has it is left.
const box = document.getElementById("seek"), cards = [...document.querySelectorAll(".card")], parts = [...document.querySelectorAll("main section")];
const words = cards.map((c) => c.textContent.toLowerCase());
function seek() {
  const want = box.value.trim().toLowerCase().split(/\s+/).filter(Boolean);
  cards.forEach((c, i) => (c.hidden = !want.every((w) => words[i].includes(w))));
  for (const p of parts) p.hidden = !p.querySelector(".card:not([hidden])");
  document.getElementById("none").hidden = cards.some((c) => !c.hidden);
  document.querySelector(".chapters").hidden = want.length > 0;
  history.replaceState(null, "", want.length ? `?q=${encodeURIComponent(box.value.trim())}` : location.pathname + location.hash);
}
box.oninput = seek;
box.onkeydown = (e) => { if (e.key === "Enter") cards.find((c) => !c.hidden)?.click(); };
document.getElementById("any").onclick = () => { location.href = cards[Math.floor(Math.random() * cards.length)].href; };
const asked = new URLSearchParams(location.search).get("q");
if (asked) { box.value = asked; seek(); }
