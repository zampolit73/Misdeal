"""Read the local edition of BOOKS.md only when a role was requested."""
import re

from shared import ROLES

# Alias order matches shared.ROLES. Chapter counts include the two sample sections
# and one bonus unit. Bounds refer to PDF pages, not the printed folio.
ALIASES = "designer artist developer ui producer animator qa audio inspector orchestrator director character environment vfx".split()
BOUNDS = {"SH": (35, 19, 548), "SY": (17, 9, 463), "NO": (7, 31, 314),
          "ME": (2, 8, 12), "NI": (17, 37, 364), "HO": (17, 15, 299),
          "KO": (12, 14, 215), "RO": (18, 18, 243),
          "BA": (38, 40, 833), "AD": (17, 14, 422), "SE": (12, 28, 423),
          "KR": (12, 25, 200), "WE": (36, 3, 169)}


def load(path, keys):
    routes, tips, notes = {}, {}, {}
    expected = {f"{book}{n:02d}" for book, (size, _, _) in BOUNDS.items()
                for n in range(1, size + 1)}
    folders = dict(zip(ALIASES, ROLES))
    header = False
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line.startswith("| "):
            continue
        code, *cells = [x.strip() for x in line.strip("|").split("|")]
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
        elif re.fullmatch(r"[A-Z]{2}[0-9]+", code):
            if code in notes or code not in expected or len(cells) != 3 or not all(cells):
                raise ValueError("Invalid lesson " + code)
            notes[code] = cells
        elif code not in ("Имя", "Код"):
            raise ValueError("Unexpected book row " + code)
    if (not header or routes.keys() != folders.keys() or tips.keys() != folders.keys() or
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
    for role, refs in routes.items():
        if not {"BA", "AD", "SE", "KR", "WE"} <= {ref[:2] for ref in refs}:
            raise ValueError("Missing book for " + role)
    principles = []
    for i in range(1, BOUNDS["WE"][0] + 1):
        bounds = notes[f"WE{i:02d}"][1].split()[0].split("–")
        first, last = int(bounds[0]), int(bounds[-1])
        if not 1 <= first <= last <= 100:
            raise ValueError("Invalid principle range")
        principles.extend(range(first, last + 1))
    if principles != list(range(1, 101)):
        raise ValueError("Incomplete principle coverage")
    return routes, tips, notes


def select(path, keys, role, topics, full):
    roles = {}
    for name in role.split(","):
        if name in ROLES:
            name = ALIASES[ROLES.index(name)]
        if name not in ALIASES:
            raise ValueError("Use --role " + " / ".join(ALIASES))
        roles[name] = None
    routes, tips, notes = load(path, keys)
    # One copy of each exercise, even for overlapping disciplines or roles.
    selected = {}
    for name in roles:
        codes = routes[name]
        if topics:
            codes = [codes[keys.index(key)] for key in dict.fromkeys(topics)]
        else:
            print(name, "·", tips[name])
            if not full:
                print(" · ".join(f"{k} {v}" for k, v in zip(keys, codes)))
                continue
        for code in codes:
            selected.setdefault(code, []).append(name)
    for code, names in selected.items():
        pages, title, trial = notes[code]
        label = "фрагмент · " if code.startswith("ME") else ""
        print(f"{','.join(names)} · {code} · {label}PDF {pages} · {title} — {trial}")
