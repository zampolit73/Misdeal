"""DARK FORGE 7.5. Select a design experiment locally, without changing scope or QA."""
import json
from pathlib import Path
import re
import sys
from urllib.parse import urlsplit


ROOT = Path(__file__).resolve().parents[2]
DOC = ROOT / "docs/forge"
KEYS = "strategy systems tactics learning combat agency roleplay progression clarity story".split()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def load(directory=DOC):
    sources = {}
    urls = set()
    row = re.compile(r"^\| [A-Z]\d+ ").match
    extract_links = re.compile(r"\[([^\]]+)\]\(([^)]+)\)").findall
    for line in (directory / "SOURCES.md").read_text(encoding="utf-8").splitlines():
        if not row(line):
            continue
        _, code, source, status, note, _ = (v.strip() for v in line.split("|"))
        links = extract_links(source)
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
        for field in ("title", "terms", "question", "method", "trial", "edge", "check", "signal", "detail"):
            require(card[field].strip(), "Missing " + field + " for " + key)
        require(re.fullmatch(r"DF-\d{6}", card["df"]), "Invalid DF reference " + key)
        refs = card["refs"]
        require(set("BGIA") <= {r[0] for r in refs[:4]}, "Missing source family " + key)
        require(len(refs) == len(set(refs)) and all(r in sources and not r.startswith("P")
                for r in refs), "Unverified or duplicate source " + key)
        require(card["paths"] and all(p.startswith(("scripts/", "tests/", "docs/"))
                and ".." not in p.split("/") for p in card["paths"]), "Invalid path " + key)
        evidence = card["evidence"]
        require(len(evidence) == len(set(evidence)) == 3 and set(evidence) <= set(refs)
                and not {"B12", "B24"}.intersection(evidence), "Invalid evidence " + key)
        if key in ("learning", "clarity"):
            variant = card["tarot"]
            require({"question", "trial", "edge", "check", "paths"} <= variant.keys()
                    <= {"question", "trial", "edge", "check", "paths", "detail"}
                    and all(v.strip() for k, v in variant.items() if k != "paths")
                    and variant["paths"] and all(p.startswith(("scripts/", "tests/"))
                    and ".." not in p.split("/") for p in variant["paths"]), "Invalid Tarot case")
        used.update(refs)
    require(used == {s for s in sources if not s.startswith("P")}, "Unrouted source")
    return cards, sources


def tokens(text):
    return re.findall(r"[a-zа-я0-9]+", text.casefold().replace("ё", "е"))


def match(term, words):
    # A leading underscore requests a whole token. Other terms are word prefixes.
    if term.startswith("_"):
        return int(term[1:] in words)
    if "_" not in term:
        return int(any(word.startswith(term) for word in words))
    parts = term.split("_")
    for start in range(len(words) - len(parts) + 1):
        if all(words[start+i].startswith(p) for i, p in enumerate(parts)):
            return len(parts) ** 2
    return 0


def choose(cards, query):
    exact = query.strip().casefold()
    for index, card in enumerate(cards, 1):
        if exact in (str(index), card["key"], card["df"].casefold()):
            return [card]
    words = tokens(query)
    initials = {word[0] for word in words}
    initials.add("_")
    ranks = []
    for card in cards:
        score = sum(match(t, words) for t in card["terms"].split() if t[0] in initials)
        if score:
            ranks.append((score, card))
    if not ranks:
        return []
    best = max(n for n, _ in ranks)
    matches = [card for n, card in ranks if n == best]
    if len(matches) == 1 and "tarot" in matches[0] and {"таро", "tarot"}.intersection(words):
        card = matches[0]
        return [dict(card, **card["tarot"], case="tarot")]
    return matches


def render(card, sources, full=False, *, emit=print):
    emit(card["key"], "·", card["title"], "·", card["df"])
    emit(card["question"])
    if full:
        emit(card["method"])
    emit("Проба —", card["trial"])
    emit("Граница —", card["edge"])
    emit("Проверка —", card["check"])
    emit("Разбор —", card["signal"], "[" + " ".join(card["evidence"]) + "]")
    emit(" · ".join(card["paths"]))
    if full:
        emit(card["detail"])
        for code in card["refs"]:
            title, url, status, note = sources[code]
            emit(f"{code} [{status}] {title} — {note}\n  {url}")
    else:
        emit("docs/forge/SOURCES.md ·", " ".join(card["refs"][:4]))


def brief(query, role):
    """Studio equivalent of a single role query, without touching process stdout."""
    import reading
    lines = []

    def emit(*parts):
        lines.append(" ".join(map(str, parts)))

    if query is None:
        reading.select(DOC / "BOOKS.md", KEYS, role, [], False, emit=emit)
    else:
        cards, sources = load()
        matches = choose(cards, query)
        require(len(matches) == 1, "Choose one unambiguous design topic")
        card = matches[0]
        reading.select(DOC / "BOOKS.md", KEYS, role, [card["key"]], False, emit=emit)
        render(card, sources, emit=emit)
    return "\n".join(lines) + "\n"


def argument_parser():
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("query", nargs="*", help="Topic in Russian/English, key, DF-ID or number")
    parser.add_argument("--also", action="append", default=[], metavar="TOPIC",
                        help="Resolve another related question in this invocation (repeatable)")
    parser.add_argument("--full", action="store_true", help="Include case and linked reading")
    parser.add_argument("--refs", action="store_true", help="Verify private snapshot and read all three DF rows")
    parser.add_argument("--root", type=Path, help="Private snapshot with --refs")
    parser.add_argument("--list", action="store_true", help="List the ten disciplines")
    parser.add_argument("--role", help="One role or comma-separated aliases, e.g. designer,qa")
    parser.add_argument("--book", help="Filter roles by one or more editions, e.g. --role ui --book TC,BA")
    return parser


def arguments(argv):
    # Skip argparse startup for the common quoted topic and option pairs.
    # Leave all other syntax and every usage error to the normal parser.
    if len(argv) == 2 and argv[0] == "--role" and not argv[1].startswith("-"):
        from types import SimpleNamespace
        return SimpleNamespace(query=[], also=[], role=argv[1], full=False,
                               list=False, refs=False, root=None, book=None)
    if (len(argv) % 2 and all(not v.startswith("-") for v in argv[::2])
            and all(k in ("--also", "--role") for k in argv[1::2])):
        from types import SimpleNamespace
        args = SimpleNamespace(query=argv[:1], also=[], role=None, full=False,
                               list=False, refs=False, root=None, book=None)
        for option, value in zip(argv[1::2], argv[2::2]):
            if option == "--also":
                args.also.append(value)
            else:
                args.role = value
        return args
    return argument_parser().parse_args(argv)


def main():
    args = arguments(sys.argv[1:])
    if args.book is not None and (args.role is None or args.query or args.full):
        argument_parser().error("--book requires --role without a topic or --full")
    if args.role is not None:
        import reading
        if args.list:
            argument_parser().error("--role cannot be used with --list")
        if not args.query:
            if args.refs or args.also or args.root:
                argument_parser().error("A role brief cannot use --refs, --root or --also without a topic")
            reading.select(DOC / "BOOKS.md", KEYS, args.role, [], args.full, book=args.book)
            return
    cards, sources = load()
    if args.list:
        if args.also:
            argument_parser().error("--also requires a query, not --list")
        for n, c in enumerate(cards, 1):
            print(n, c["key"], "·", c["title"])
        return
    # Resolve the entire request before printing any scenario. No cross-run cache.
    unique = {}
    for topic in [" ".join(args.query), *args.also]:
        selected = choose(cards, topic)
        if not selected:
            argument_parser().error(f"No match for {topic!r}. Use --list and an explicit key.")
        if len(selected) > 1:
            argument_parser().error(f"Multiple matches for {topic!r}. Select one key: " +
                         ", ".join(c["key"] for c in selected))
        card = selected[0]
        unique[card["key"], card.get("case")] = card
    if args.role is not None:
        reading.select(DOC / "BOOKS.md", KEYS, args.role,
                       [c["key"] for c in unique.values()], args.full)
    for card in unique.values():
        render(card, sources, args.full)
    if args.refs:
        import knowledge

        root = args.root or knowledge.ROOT
        knowledge.configure(root)
        first, *rest = dict.fromkeys(c["df"] for c in unique.values())
        knowledge.find(root, first, 3, also=rest)


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError) as exc:
        sys.exit("DARK FORGE: " + str(exc))
