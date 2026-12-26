"""Read the local edition of BOOKS.md only when a role was requested."""
import re

from shared import ROLES

# Alias order matches shared.ROLES. Chapter counts include the two sample sections
# and one bonus unit. Bounds refer to PDF pages, not the printed folio.
ALIASES = "designer artist developer ui producer animator qa audio inspector orchestrator director character environment vfx".split()
BOUNDS = {"SH": (35, 19, 548), "SY": (17, 9, 463), "NO": (7, 31, 314),
          "ME": (2, 8, 12), "NI": (17, 37, 364), "HO": (17, 15, 299),
          "KO": (12, 14, 215), "RO": (18, 18, 243)}


def load(path, keys):
    routes, tips, notes = {}, {}, {}
    expected = {f"{book}{n:02d}" for book, (size, _, _) in BOUNDS.items()
                for n in range(1, size + 1)}
    folders = dict(zip(ALIASES, ROLES))
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line.startswith("| "):
            continue
        code, *cells = [x.strip() for x in line.strip("|").split("|")]
        if code == "Роль":
            if cells[:-1] != keys:
                raise ValueError("Unexpected discipline order")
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
        elif re.fullmatch(r"[A-Z]{2}[0-9]+", code):
            if code in notes or code not in expected or len(cells) != 3 or not all(cells):
                raise ValueError("Invalid lesson " + code)
            notes[code] = cells
        elif code not in ("Имя", "Код"):
            raise ValueError("Unexpected book row " + code)
    if (routes.keys() != folders.keys() or tips.keys() != folders.keys() or
            set(notes) != expected or set().union(*routes.values()) != expected):
        raise ValueError("Incomplete reading map")
    for book, (count, start, last) in BOUNDS.items():
        for n in range(1, count + 1):
            left, right = map(int, notes[f"{book}{n:02d}"][0].split("–"))
            if left != start or right < left or right > last:
                raise ValueError("Invalid PDF range " + book)
            start = right + 1
        if start != last + 1:
            raise ValueError("Missing last section " + book)
    return routes, tips, notes


def select(path, keys, role, topics, full):
    if role in ROLES:
        role = ALIASES[ROLES.index(role)]
    if role not in ALIASES:
        raise ValueError("Use --role " + " / ".join(ALIASES))
    routes, tips, notes = load(path, keys)
    codes = routes[role]
    if topics:
        codes = [codes[keys.index(key)] for key in dict.fromkeys(topics)]
    else:
        print(role, "·", tips[role])
        if not full:
            print(" · ".join(f"{k} {v}" for k, v in zip(keys, codes)))
            return
    for code in codes:
        pages, title, trial = notes[code]
        label = "фрагмент · " if code.startswith("ME") else ""
        print(f"{role} · {code} · {label}PDF {pages} · {title} — {trial}")
