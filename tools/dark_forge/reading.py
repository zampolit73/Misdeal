"""Read the local edition of BOOKS.md only when a role was requested."""
from shared import ROLES

# Ordinals are one-based PDF pages or spine positions in the CH EPUB.
ALIASES = "designer artist developer ui producer animator qa audio inspector orchestrator director character environment vfx".split()
BOUNDS = {"SH": (35, 19, 548), "SY": (17, 9, 463), "NO": (7, 31, 314),
          "NI": (17, 37, 364), "HO": (17, 15, 299),
          "KO": (12, 14, 215), "RO": (18, 18, 243),
          "BA": (38, 40, 833), "AD": (17, 14, 422), "SE": (12, 28, 423),
          "KR": (12, 25, 200), "WE": (36, 3, 169)}
ADDITIONS = {
    "SL": (8, 12, 175), "VC": (8, 27, 407), "TC": (9, 18, 163),
    "GF": (12, 14, 377), "UN": (10, 8, 145), "ME": (16, 7, 496),
    "IG": (12, 7, 227), "CL": (11, 5, 214), "GS": (13, 9, 362),
    "RW": (13, 5, 393), "UD": (13, 14, 273), "WP": (10, 13, 272),
    "ST": (10, 7, 488), "AC": (10, 14, 281), "CH": (10, 6, 36),
    "TR": (11, 7, 432), "NR": (10, 7, 306), "NT": (12, 11, 328),
}
BOUNDS.update(ADDITIONS)
EXPECTED = {f"{book}{n:02d}": (book, n)
            for book, (size, _, _) in BOUNDS.items() for n in range(1, size + 1)}


def load(path, keys):
    return parse(path.read_text(encoding="utf-8"), keys)


def parse(text, keys):
    routes, tips, notes = {}, {}, {}
    expected = EXPECTED.keys()
    folders = dict(zip(ALIASES, ROLES))
    header = False
    for line in text.splitlines():
        if not line.startswith("| "):
            continue
        if not line.endswith(" |") or " |  " in line or "  |" in line or "\t" in line:
            raise ValueError("Invalid book table delimiter")
        code, *cells = line[2:-2].split(" | ")
        if code == "Роль":
            if header or cells[:-1] != keys:
                raise ValueError("Unexpected discipline order")
            header = True
        elif code in folders and len(cells) == 2:
            if code in tips or cells[0] != folders[code] or not cells[1]:
                raise ValueError("Invalid role tip " + code)
            tips[code] = cells[1]
        elif code in folders:
            refs = cells[:-1] + cells[-1].split()
            if (code in routes or len(cells) != len(keys) + 1 or
                    len(set(refs)) != len(refs) or not set(refs) <= expected):
                raise ValueError("Invalid reading route " + code)
            routes[code] = refs
        elif code in expected:
            if code in notes or len(cells) != 3 or not all(cells) or line.count("|") != 5:
                raise ValueError("Invalid lesson " + code)
            notes[code] = cells
        elif code not in ("Имя", "Код"):
            raise ValueError("Unexpected book row " + code)
    if (not header or routes.keys() != folders.keys() or tips.keys() != folders.keys() or
            set(notes) != expected or set().union(*routes.values()) != expected):
        raise ValueError("Incomplete reading map")
    for code, (book, n) in EXPECTED.items():
        count, first, last = BOUNDS[book]
        if n == 1:
            start = first
        left, right = map(int, notes[code][0].split("–"))
        if left != start or right < left or right > last or (n == count and right != last):
            raise ValueError("Invalid section range " + code)
        start = right + 1
    for role, refs in routes.items():
        if BOUNDS.keys() != {ref[:2] for ref in refs}:
            raise ValueError("Missing book for " + role)
    for book, total in (("WE", 100), ("WP", 100), ("UD", 125)):
        start = 1
        for i in range(1, BOUNDS[book][0] + 1):
            bounds = notes[f"{book}{i:02d}"][1].split()[0].split("–")
            if len(bounds) > 2 or int(bounds[0]) != start or int(bounds[-1]) < start:
                raise ValueError("Invalid principle range " + book)
            start = int(bounds[-1]) + 1
        if start != total + 1:
            raise ValueError("Incomplete principle coverage " + book)
    return routes, tips, notes


def aliases(role):
    roles = {}
    for name in role.split(","):
        if name in ROLES:
            name = ALIASES[ROLES.index(name)]
        if name not in ALIASES:
            raise ValueError("Use --role " + " / ".join(ALIASES))
        roles[name] = None
    return list(roles)


def select(path, keys, role, topics, full, *, book=None, emit=print):
    books = list(dict.fromkeys(book.split(","))) if book is not None else []
    if books and (not set(books) <= BOUNDS.keys() or topics or full):
        raise ValueError("Use --book CODE[,CODE] with --role only")
    roles = aliases(role)
    routes, tips, notes = load(path, keys)
    # One copy of each exercise, even for overlapping disciplines or roles.
    selected = {}
    for name in roles:
        codes = routes[name]
        if books:
            codes = [code for code in codes if code[:2] in books]
        elif topics:
            codes = [codes[keys.index(key)] for key in dict.fromkeys(topics)]
        else:
            emit(name, "·", tips[name])
            if not full:
                emit(" · ".join(f"{k} {v}" for k, v in zip(keys, codes)))
                continue
        for code in codes:
            selected.setdefault(code, []).append(name)
    # Preserve per-edition CLI order for byte-identical bundled requests.
    if len(books) > 1:
        order = {key: i for i, key in enumerate(books)}
        selected = dict(sorted(selected.items(), key=lambda pair: order[pair[0][:2]]))
    for code, names in selected.items():
        pages, title, trial = notes[code]
        source = "EPUB §" if code.startswith("CH") else "PDF"
        emit(f"{','.join(names)} · {code} · {source} {pages} · {title} — {trial}")
