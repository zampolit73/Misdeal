"""DARK FORGE 7.0. Select a design experiment locally, without changing scope or QA."""
import argparse
import json
from pathlib import Path
import re
import sys
from urllib.parse import urlsplit

import knowledge

ROOT = Path(__file__).resolve().parents[2]
DOC = ROOT / "docs/forge"
KEYS = "strategy systems tactics learning combat agency roleplay progression clarity story".split()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def load(directory=DOC):
    sources = {}
    urls = set()
    for line in (directory / "SOURCES.md").read_text(encoding="utf-8").splitlines():
        if not re.match(r"^\| [A-Z]\d+ ", line):
            continue
        _, code, source, status, note, _ = (v.strip() for v in line.split("|"))
        links = re.findall(r"\[([^\]]+)\]\(([^)]+)\)", source)
        require(links and code not in sources and status and note, "Invalid source " + code)
        for _, url in links:
            parsed = urlsplit(url)
            require(parsed.scheme == "https" and parsed.hostname and not parsed.username
                    and url not in urls, "Invalid or duplicate URL " + code)
            urls.add(url)
        sources[code] = (links[0][0], links[0][1], status, note)
    cards = json.loads((directory / "design.json").read_text(encoding="utf-8"))
    require([c["key"] for c in cards] == KEYS, "Unexpected disciplines or order")
    used = set()
    for card in cards:
        key = card["key"]
        for field in ("title", "terms", "question", "method", "trial", "edge", "check"):
            require(card[field].strip(), "Missing " + field + " for " + key)
        require(re.fullmatch(r"DF-\d{6}", card["df"]), "Invalid DF reference " + key)
        refs = card["refs"]
        require(set("BGIA") <= {r[0] for r in refs[:4]}, "Missing source family " + key)
        require(len(refs) == len(set(refs)) and all(r in sources and not r.startswith("P")
                for r in refs), "Unverified or duplicate source " + key)
        require(card["paths"] and all(p.startswith(("scripts/", "tests/", "docs/"))
                and ".." not in p.split("/") for p in card["paths"]), "Invalid path " + key)
        used.update(refs)
    require(used == {s for s in sources if not s.startswith("P")}, "Unrouted source")
    return cards, sources


def tokens(text):
    return re.findall(r"[a-zа-я0-9]+", text.casefold().replace("ё", "е"))


def match(term, words):
    # A leading underscore requests a whole token. Other terms are word prefixes.
    if term.startswith("_"):
        return int(term[1:] in words)
    parts = term.split("_")
    for start in range(len(words) - len(parts) + 1):
        if all(words[start+i].startswith(p) for i, p in enumerate(parts)):
            return len(parts) ** 2
    return 0


def choose(cards, query):
    words = tokens(query)
    ranks = []
    for index, card in enumerate(cards, 1):
        if query.strip().casefold() in (str(index), card["key"], card["df"].casefold()):
            return [card]
        score = sum(match(t, words) for t in card["terms"].split())
        if score:
            ranks.append((score, card))
    if not ranks:
        return []
    best = max(n for n, _ in ranks)
    return [card for n, card in ranks if n == best]


def render(card, sources, full=False):
    print(card["key"], "·", card["title"], "·", card["df"])
    print(card["question"])
    if full:
        print(card["method"])
    print("Проба —", card["trial"])
    print("Граница —", card["edge"])
    print("Проверка —", card["check"])
    print(" · ".join(card["paths"]))
    if full:
        for code in card["refs"]:
            title, url, status, note = sources[code]
            print(f"{code} [{status}] {title} — {note}\n  {url}")
    else:
        print("docs/forge/SOURCES.md ·", " ".join(card["refs"][:4]))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("query", nargs="*", help="Topic in Russian/English, key, DF-ID or number")
    parser.add_argument("--full", action="store_true", help="Include case and linked reading")
    parser.add_argument("--refs", action="store_true", help="Verify private snapshot and read all three DF rows")
    parser.add_argument("--root", type=Path, default=knowledge.ROOT, help="Private snapshot with --refs")
    parser.add_argument("--list", action="store_true", help="List the ten disciplines")
    args = parser.parse_args()
    cards, sources = load()
    if args.list:
        for n, c in enumerate(cards, 1):
            print(n, c["key"], "·", c["title"])
        return
    selected = choose(cards, " ".join(args.query))
    if not selected:
        parser.error("No match. Use --list and an explicit key for a design task.")
    if len(selected) > 1:
        parser.error("Multiple matches. Select one key: " + ", ".join(c["key"] for c in selected))
    card = selected[0]
    render(card, sources, args.full)
    if args.refs:
        knowledge.configure(args.root)
        knowledge.find(args.root, card["df"], 3)


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError) as exc:
        sys.exit("DARK FORGE: " + str(exc))
