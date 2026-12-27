"""Enough of Markdown for the pages in docs/: headings, paragraphs, lists, tables, code, links, pictures, emphasis."""


def escape(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def anchor(heading):
    return "".join([c for c in heading.lower().replace(" ", "-") if c.isalnum() or c in "-_"])


def inline(s, link):
    """A line's worth of text. link(target) says where a link leads."""
    out, i = "", 0
    while i < len(s):
        c = s[i]
        end = s.find("`", i + 1) if c == "`" else s.find("**", i + 2) if s.startswith("**", i) else s.find("*", i + 1) if c == "*" else -1
        if c == "`" and end > 0:
            out += f"<code>{escape(s[i + 1:end])}</code>"
            i = end + 1
        elif s.startswith("**", i) and end > 0:
            out += f"<b>{inline(s[i + 2:end], link)}</b>"
            i = end + 2
        elif c == "*" and end > 0 and s[i + 1] != " ":
            out += f"<em>{inline(s[i + 1:end], link)}</em>"
            i = end + 1
        elif c == "\\" and i + 1 < len(s) and s[i + 1] in "*`[|\\_":
            out += s[i + 1]
            i += 2
        elif (c == "[" or s.startswith("![", i)) and "](" in s[i:]:
            picture = c == "!"
            start = i + 1 + picture
            # the bracket that closes this one, past any inside it
            depth, j = 1, start
            while j < len(s) and depth:
                depth += (s[j] == "[") - (s[j] == "]")
                j += 1
            if not s.startswith("(", j):
                out += c
                i += 1
                continue
            end = s.index(")", j)
            words, target = s[start:j - 1], s[j + 1:end]
            out += (f'<img src="{link(target)}" alt="{escape(words)}" loading="lazy">' if picture
                    else f'<a href="{link(target)}">{inline(words, link)}</a>')
            i = end + 1
        elif s.startswith("&lt;", i):
            out += "&lt;"
            i += 4
        else:
            out += escape(c)
            i += 1
    return out


def cells(line):
    """A row of a table. A bar in code, or after a backslash, is not an edge."""
    out, now, code, i = [], "", False, 0
    line = line.strip().strip("|")
    while i < len(line):
        c = line[i]
        if c == "`":
            code = not code
        if c == "|" and not code:
            out.append(now.strip())
            now = ""
        else:
            now += c
        i += 1
    return out + [now.strip()]


def numbered(line):
    """Is it an item of a list with numbers, as `1. this` is?"""
    n, dot, _ = line.partition(". ")
    return bool(dot) and n.isdigit() and len(n) < 3


def html(source, link):
    """A page of Markdown, as HTML."""
    lines, out, i = source.split("\n"), [], 0
    seen = {}
    while i < len(lines):
        line = lines[i]
        if not line.strip() or line.startswith("<!--"):
            i += 1
        elif line.startswith("```"):
            j = i + 1
            while lines[j] != "```":
                j += 1
            kind = line[3:] or "text"
            out.append(f'<pre class="listing {kind}" tabindex="0">{escape(chr(10).join(lines[i + 1:j]))}</pre>')
            i = j + 1
        elif line.startswith("    "):
            j = i
            while j < len(lines) and (lines[j].startswith("    ") or not lines[j].strip()):
                j += 1
            out.append(f'<pre class="listing" tabindex="0">{escape(chr(10).join([x[4:] for x in lines[i:j]]).rstrip())}</pre>')
            i = j
        elif line.startswith("#"):
            marks, _, words = line.partition(" ")
            name = anchor(words)
            seen[name] = seen.get(name, -1) + 1
            name += f"-{seen[name]}" if seen[name] else ""
            out.append(f'<h{len(marks)} id="{name}">{inline(words, link)}</h{len(marks)}>')
            i += 1
        elif line.startswith("|"):
            j = i
            while j < len(lines) and lines[j].startswith("|"):
                j += 1
            head = cells(lines[i])
            rows = ["".join([f"<td>{inline(c, link)}</td>" for c in cells(r)]) for r in lines[i + 2:j]]
            top = "<thead><tr>" + "".join([f"<th>{inline(c, link)}</th>" for c in head]) + "</tr></thead>" if any(head) else ""
            out.append('<div class="scroll"><table>' + top + "<tbody>" + "".join([f"<tr>{r}</tr>" for r in rows]) + "</tbody></table></div>")
            i = j
        elif line.startswith("- ") or numbered(line):
            items, tag = [], "ul" if line.startswith("- ") else "ol"
            while i < len(lines) and (lines[i].startswith("- ") or numbered(lines[i]) or (lines[i].startswith("  ") and lines[i].strip())):
                if lines[i].startswith("  "):
                    items[-1] += " " + lines[i].strip()
                else:
                    items.append(lines[i].partition(" ")[2])
                i += 1
            out.append(f"<{tag}>" + "".join([f"<li>{inline(x, link)}</li>" for x in items]) + f"</{tag}>")
        else:
            words = []
            while i < len(lines) and lines[i].strip() and lines[i][:2] not in ("- ", "# ", "##", "``") and not lines[i].startswith("|"):
                words.append(lines[i])
                i += 1
            out.append(f"<p>{inline(' '.join(words), link)}</p>")
    return "\n".join(out)
