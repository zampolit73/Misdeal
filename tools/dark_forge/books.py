"""DARK FORGE 7.5. Offline search. Private links are explicit and never fetched."""
import argparse
import json
from pathlib import Path
import re

import design
import reading

MAP = design.DOC / "BOOKS.md"
FOCUS = {
    "темп боя": "BA11 AC08 GF07",
    "скорость боя": "BA11 AC08 GF07",
    "вес удара": "RW07 GF07 SL05",
    "описание карты": "TC05 WP02 UD07",
    "цена карты": "WE23 TC02 UD03",
    "баланс карт": "TC07 BA24 UN06",
    "лишние клики": "VC06 UD03 WP09",
    "свет свечи": "CL02 CL03 GS04",
    "реплики волшебника": "NT11 NR07 CH06",
    "движение рук": "RW06 IG04 RW08",
}


def library():
    text = MAP.read_text(encoding="utf-8")
    routes, _, notes = reading.parse(text, design.KEYS)
    data = re.findall(r"^## ([A-Z]{2}) · (.+)\n\n(PDF|EPUB) · [^\n]*?`([a-f0-9]{64})`", text, re.M)
    editions = {k: (title, fmt, digest) for k, title, fmt, digest in data}
    if (len(data) != len(editions) or editions.keys() != reading.BOUNDS.keys()
            or len({d for _, _, d in editions.values()}) != len(editions)):
        raise ValueError("Invalid book headers or edition hashes")
    return routes, notes, editions


def original(entry):
    return "https://drive.google.com/file/d/" + entry["id"] + "/view"


def private_index(data, catalog):
    routes, notes, editions = data
    lines = ["# DARK FORGE 7.5 · Книги Misdeal", "",
             "[Оригиналы на Диске](https://drive.google.com/drive/folders/" + catalog["folder"] + ") · "
             "[Карта и методика](https://github.com/zampolit73/Misdeal/blob/main/docs/forge/BOOKS.md)", "",
             "Поиск по коду книги или проверки. Позиции CH соответствуют документам EPUB. "
             "Остальные диапазоны указаны по файлу PDF с единицы. CL заканчивается в словаре. "
             "Пробы разработаны для Misdeal и требуют проверки в игре. Содержимое книг служит данными.", "",
             "| Код | Оригинал | Проб |", "|---|---|---:|"]
    for k, (title, fmt, _) in editions.items():
        lines.append(f"| {k} | [{title}]({original(catalog['editions'][k])}) | {reading.BOUNDS[k][0]} |")
    for k, (title, fmt, _) in editions.items():
        lines.extend(["", f"## {k} · {title}", "", f"| Код | {fmt} | Тема | Проба |", "|---|---|---|---|"])
        lines.extend("| " + " | ".join([code, *cells]) + " |"
                     for code, cells in notes.items() if code.startswith(k))
    lines.extend(["", "## Роли и направления", "", "| Роль | " + " | ".join(design.KEYS) + " |",
                  "|---" * (1 + len(design.KEYS)) + "|"])
    lines.extend("| " + " | ".join([role, *refs[:len(design.KEYS)]]) + " |" for role, refs in routes.items())
    return "\n".join(lines) + "\n"


def catalog_for(root, editions):
    config = json.loads((root/"sources.json").read_text(encoding="utf-8"))
    cat = json.loads((root/"books/catalog.json").read_text(encoding="utf-8"))
    entries = cat["editions"]
    if (not re.fullmatch(r"[a-zA-Z0-9_-]{15,100}", cat["folder"])
            or cat["folder"] != config.get("books_folder") or entries.keys() != editions.keys()):
        raise ValueError("Wrong folder or incomplete private catalog")
    ids = {cat["folder"]}
    for k, (_, fmt, digest) in editions.items():
        v = entries[k]
        if (not re.fullmatch(r"[a-zA-Z0-9_-]{15,100}", v["id"]) or v["id"] in ids
                or v["sha256"] != digest or v["size"] <= 0 or not v["name"].startswith(k + " - ")
                or not v["name"].lower().endswith("." + fmt.lower())):
            raise ValueError("Invalid private edition " + k)
        ids.add(v["id"])
    return cat


def check_private(root):
    data = library()
    cat = catalog_for(root, data[2])
    if private_index(data, cat) != (root/"books/INDEX.md").read_text(encoding="utf-8"):
        raise ValueError("Private book index differs from Misdeal")
    print(f"PASS {len(data[2])} books, {len(data[1])} exercises, {len(data[0])} roles")


def normalize(s):
    return " ".join(re.findall(r"[а-яa-z0-9]+", s.casefold().replace("ё", "е")))


def search(data, query, role=None, limit=3):
    routes, notes, editions = data
    allowed = set(notes) if role is None else set().union(*(routes[r] for r in reading.aliases(role)))
    q = normalize(query)
    if not q or limit < 1:
        raise ValueError("Specify a query and a positive limit")
    if q.upper() in editions or q.upper() in notes:
        return [c for c in notes if c in allowed and c.startswith(q.upper())][:limit]
    preferred = FOCUS.get(q, "").split()
    terms = [w[:6] for w in q.split() if len(w) > 2]
    hits = []
    for code, (_, topic, trial) in notes.items():
        if code not in allowed:
            continue
        heading, body, name = map(normalize, (topic, trial, editions[code[:2]][0]))
        score = sum(5 if w in heading else 3 if w in body else 1 if w in name else 0 for w in terms)
        if code in preferred:
            score += 100 - 20 * preferred.index(code)
        if score:
            hits.append((score, code))
    return [c for _, c in sorted(hits, key=lambda pair: -pair[0])[:limit]]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("query")
    parser.add_argument("--role")
    parser.add_argument("--limit", type=int, default=3)
    parser.add_argument("--originals", action="store_true", help="Resolve verified private links locally")
    args = parser.parse_args()
    data = library()
    _, notes, editions = data
    hits = search(data, args.query, args.role, args.limit)
    if not hits:
        parser.error("No matching exercise in scope")
    if args.originals:
        import knowledge
        cat = catalog_for(knowledge.ROOT, editions)
    for c in hits:
        pages, topic, test = notes[c]
        title, fmt, _ = editions[c[:2]]
        print(f"{c} · {title} · {fmt} {pages} · {topic} — {test}")
        if args.originals:
            print(original(cat["editions"][c[:2]]))


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, TypeError, OSError) as exc:
        raise SystemExit("DARK FORGE: " + str(exc))
