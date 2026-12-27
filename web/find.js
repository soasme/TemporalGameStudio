// The reference: type a part of a name, and only what has it is left.
const article = document.querySelector("article"), list = article.querySelector("ul");
const box = Object.assign(document.createElement("input"), { type: "search", id: "find", placeholder: "Find a name, such as circle", autocomplete: "off" });
box.setAttribute("aria-label", "Find a name in the reference");
list.before(box);
const groups = [];   // a heading, and what is under it until the next
for (const e of [...article.children].slice([...article.children].indexOf(list) + 1)) {
  if (e.matches("h2, h3")) groups.push([e]);
  else groups.at(-1)?.push(e);
}
box.oninput = () => {
  const want = box.value.trim().toLowerCase();
  for (const [head, ...rest] of groups) {
    const show = !want || (head.matches("h3") && head.textContent.toLowerCase().includes(want));
    for (const e of [head, ...rest]) e.hidden = !show;
  }
  list.hidden = !!want;
};
