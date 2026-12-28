"""Compare observed before/after fights. Never infer an absent run."""
import argparse
import csv
from collections import Counter, defaultdict
from pathlib import Path
from statistics import median

DEFAULT = Path(__file__).resolve().parents[2] / "docs/qa/order_balance/fights.csv"
KEY = ("plan", "encounter", "party", "formation", "seed")


def compare(stream):
    rows = csv.DictReader(stream)
    required = {*KEY, "revision", "won", "timeout", "hp_left"}
    if not rows.fieldnames or len(set(rows.fieldnames)) != len(rows.fieldnames) or not required <= set(rows.fieldnames):
        raise ValueError("Missing or duplicate columns")
    pairs = defaultdict(dict)
    for row in rows:
        values = {k: (row[k] or "").strip() for k in required}
        rev = values["revision"]
        key = tuple(values[k] for k in KEY)
        if (None in row or not all(values.values()) or rev not in ("before", "after")
                or rev in pairs[key] or values["won"] not in ("0", "1")
                or values["timeout"] not in ("0", "1")):
            raise ValueError(f"Invalid or duplicate observation at line {rows.line_num}")
        hp = float(values["hp_left"])
        if not 0 <= hp <= 1:
            raise ValueError(f"Invalid health fraction at line {rows.line_num}")
        pairs[key][rev] = (values["won"] == "1", hp, values["timeout"] == "1")
    if not pairs:
        raise ValueError("No observations")
    counts = defaultdict(Counter)
    deltas = defaultdict(list)
    examples = {}
    for key, pair in sorted(pairs.items()):
        plan, encounter, party, formation, seed = key
        group = ("II" if encounter.startswith("act2_") else "I", plan)
        c = counts[group]
        if len(pair) == 1:
            state = "only_" + next(iter(pair))
        else:
            win, hp, expired = pair["before"]
            new_win, new_hp, new_expired = pair["after"]
            if expired or new_expired:
                state = "timeout"
            else:
                state = "same" if new_win == win else ("gain" if new_win else "loss")
                deltas[group].append(100 * (new_hp - hp))
        c[state] += 1
        if state in ("loss", "timeout"):
            examples.setdefault((group, state), (encounter, party, formation, seed))
    return [(group, counts[group], median(deltas[group]) if deltas[group] else None)
            for group in sorted(counts)], examples


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv", nargs="?", type=Path, default=DEFAULT)
    args = parser.parse_args()
    try:
        with args.csv.open(encoding="utf-8-sig", newline="") as stream:
            results, examples = compare(stream)
    except (OSError, ValueError, csv.Error) as error:
        parser.error(str(error))
    print("Акт План Пар +Побед −Побед БезСмены Тайм-аут ТолькоДо ТолькоПосле ΔHP_медиана_п.п.")
    for (act, plan), c, delta in results:
        n = c["gain"] + c["loss"] + c["same"]
        print(act, plan, n, c["gain"], c["loss"], c["same"], c["timeout"],
              c["only_before"], c["only_after"], "—" if delta is None else f"{delta:+.2f}")
    for ((act, plan), state), case in examples.items():
        print("Пример", act, plan, state, *case)


if __name__ == "__main__":
    main()
