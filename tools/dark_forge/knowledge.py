"""DARK FORGE 7.0. Read-only Drive import and offline reference lookup."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import tempfile
from urllib.parse import urlencode, quote
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[2] / "docs/knowledge"
if not (ROOT/"sources.json").is_file():
    ROOT = Path.home()/".dark-forge"/"misdeal"
ROOT = Path(os.getenv("DF_KNOWLEDGE_ROOT", str(ROOT))).resolve()


BOOKS_FOLDER = None


def configure(root):
    global FOLDER, CAT, REG, NAMES, BOOKS_FOLDER
    require((root/"sources.json").is_file(), f"Missing library at {root}. See docs/knowledge/README.md")
    config = json.loads((root/"sources.json").read_text(encoding="utf8"))
    FOLDER, CAT, REG, NAMES = (config[k] for k in ("folder","catalog","registry","names"))
    BOOKS_FOLDER = config.get("books_folder")
    if BOOKS_FOLDER is not None:
        require(isinstance(BOOKS_FOLDER, str) and re.fullmatch(r"[\w-]+", BOOKS_FOLDER),
                "Invalid private book folder")
    for fid in (FOLDER, CAT, REG, *NAMES):
        require(re.fullmatch(r"[\w-]+", fid), "Invalid ID")
    require(set(NAMES.values())=={"ART_STANDARD","SELECTION","RESEARCH_HISTORY"}, "Invalid names")


SECRET = re.compile(r"(?i)(?:[?&](?:key|sig|signature|token|access_token|x-amz-signature)=|github_pat_|ghp_\w{24}|sk-[\w-]{24}|-----BEGIN [\w ]*PRIVATE KEY|[\w.+-]+@[\w.-]+\.[a-z]{2,}|\+7[ -]?\d{3}[ -]?\d{3}[ -]?\d{2}[ -]?\d{2})")


def require(ok, msg):
    if not ok:
        raise ValueError(msg)


def dump(x):
    return json.dumps(x, ensure_ascii=False, sort_keys=True)


def read(p):
    return p.read_text(encoding="utf8")


def api(path, raw=False, **params):
    token = os.environ["DF_DRIVE_TOKEN"]
    req = Request("https://" + path + "?" + urlencode(params),
                  headers={"Authorization": "Bearer " + token})
    with urlopen(req, timeout=90) as r:
        body = r.read().decode("utf-8")
    return body if raw else json.loads(body)


def inventory():
    folders, items = [FOLDER], []
    found_books = False
    while folders:
        parent = folders.pop()
        token = ""
        while True:
            data = api("www.googleapis.com/drive/v3/files", pageSize=500,
                       q=f"'{parent}' in parents and trashed=false", pageToken=token,
                       fields="nextPageToken,incompleteSearch,files(id,name,mimeType,modifiedTime)")
            require(not data.get("incompleteSearch"), "Incomplete Drive listing")
            for f in data["files"]:
                # Binary originals have a separate, hash-checked catalog.
                if f["id"] == BOOKS_FOLDER:
                    require(parent == FOLDER and f["mimeType"] == "application/vnd.google-apps.folder"
                            and f["name"] == "DARK FORGE — Books", "Unexpected books folder")
                    found_books = True
                    continue
                if f["mimeType"].endswith(".folder"):
                    folders.append(f["id"])
                items.append(dict(id=f["id"], parent=parent, title=f["name"],
                                  mime_type=f["mimeType"], modified_time=f["modifiedTime"]))
            token = data.get("nextPageToken")
            if not token:
                break
    require(not BOOKS_FOLDER or found_books, "Missing private books folder")
    return sorted(items, key=lambda x:x["id"])


def fetch(raw):
    items = inventory()
    (raw/"meta.json").write_text(dump(items), encoding="utf8")
    for f in items:
        fid = f["id"]
        if f["mime_type"].endswith(".document"):
            body = api(f"www.googleapis.com/drive/v3/files/{fid}/export", True,
                       mimeType="text/markdown")
            (raw/f"{fid}.md").write_text(body, encoding="utf8")
        elif f["mime_type"].endswith(".spreadsheet"):
            url = "sheets.googleapis.com/v4/spreadsheets/" + fid
            tabs = []
            for sheet in api(url, fields="sheets(properties(sheetId,title))")["sheets"]:
                p = sheet["properties"]
                name = "'" + p["title"].replace("'", "''") + "'"
                rows = api(url + "/values/" + quote(name, safe=""),
                           valueRenderOption="FORMATTED_VALUE").get("values", [])
                tabs.append(dict(title=p["title"], gid=p["sheetId"], rows=rows))
            (raw/f"{fid}.json").write_text(dump(tabs), encoding="utf8")
    require(items == inventory(), "Drive changed during export. Retry.")


def build(raw, out):
    meta = sorted(json.loads(read(raw/"meta.json")), key=lambda x:x["id"])
    entries = []
    for f in meta:
        fid = f["id"]
        require(re.fullmatch(r"[-\w]+", fid), "Invalid source ID")
        kind = f["mime_type"].split(".")[-1]
        if kind == "folder":
            continue
        if kind == "document":
            name = NAMES.get(fid, "research/" + fid) + ".md"
            parts = [(name, read(raw/f"{fid}.md"), {})]
        else:
            require(kind == "spreadsheet", "Unsupported source " + fid)
            parts = []
            for tab in json.loads(read(raw/f"{fid}.json")):
                rows = tab["rows"]
                if fid == CAT and tab["title"] == "Каталог":
                    for row in rows:
                        if len(row)>6 and row[1]=="DF-000225" and "&Signature=" in row[6]:
                            row[6] = row[5]
                prefix = {CAT:"catalog", REG:"integration"}.get(fid, fid)
                name = f"tables/{prefix}-{int(tab['gid'])}.jsonl"
                body = "".join(dump(row)+"\n" for row in rows)
                parts.append((name, body, dict(gid=tab["gid"], tab=tab["title"], rows=len(rows))))
        for name, body, extra in parts:
            p = out/name
            p.parent.mkdir(parents=True, exist_ok=True)
            with p.open("xb") as stream:
                stream.write(body.encode())
            entries.append(dict(id=fid, path=name, sha256=hashlib.sha256(p.read_bytes()).hexdigest(), **extra))
    m = dict(version=1, folder=FOLDER, sources=meta, files=entries)
    (out/"manifest.json").write_bytes((json.dumps(m, ensure_ascii=False, indent=2, sort_keys=True)+"\n").encode())
    (out/"INDEX.md").write_bytes(index(m).encode())
    check(out)


def index(m):
    titles = {s["id"]:s["title"] for s in m["sources"]}
    lines = ["# DARK FORGE 6.1 · Библиотека MISDEAL", "",
             "[Поиск и обновление](README.md) · [Стандарт](ART_STANDARD.md) · [Отбор](SELECTION.md) · [История](RESEARCH_HISTORY.md)", "",
             "В JSONL каждая строка соответствует строке листа, включая пропуски до последней заполненной строки.", ""]
    for label, key in [("Каталог",CAT),("Применимость и проверки",REG),("Исследования",None)]:
        lines.extend(["## "+label,""])
        for e in sorted(m["files"], key=lambda x:titles[x["id"]]):
            fid = e["id"]
            if (fid if fid in (CAT,REG) else None) != key:
                continue
            title = e.get("tab",titles[fid]).replace("[","(").replace("]",")")
            link = "https://drive.google.com/open?id="+fid
            if "tab" in e:
                link = f"https://docs.google.com/spreadsheets/d/{fid}/edit#gid={e['gid']}"
            lines.append(f"- [{title}]({e['path']}) · [оригинал]({link})")
        lines.append("")
    return "\n".join(lines)+"\n"


def check(root, *, snapshot=None):
    m = json.loads(read(root/"manifest.json"))
    require(m["version"]==1, "Unknown format")
    require(m["folder"] == FOLDER and not SECRET.search(dump(m)), "Inspect manifest")
    require(index(m) == read(root/"INDEX.md"), "Stale index")
    sources = {s["id"] for s in m["sources"] if not s["mime_type"].endswith(".folder")}
    require(sources == {e["id"] for e in m["files"]} and set(NAMES) <= sources, "Missing source")
    linked, count = {}, 0
    for e in m["files"]:
        name = e["path"]
        p = root/name
        require(p.resolve().is_relative_to(root.resolve()), "Unsafe path")
        body = read(p)
        require(hashlib.sha256(body.encode()).hexdigest()==e["sha256"], "Checksum "+name)
        require(not SECRET.search(body), "Inspect sensitive content in "+name)
        if snapshot is not None:
            snapshot[name] = body
        if "tab" not in e:
            require(body.strip(), "Empty "+name)
            count += 1
            continue
        rows = [json.loads(line) for line in body.split("\n") if line]
        require(len(rows)==e["rows"], "Row count "+name)
        if (e["id"], e["tab"]) in [(CAT,"Каталог"),(REG,"Реестр DF"),(REG,"R2 Trace")]:
            start, col = (5,1) if e["id"]==CAT else (1,0)
            ids = [r[col] for r in rows[start:] if r]
            require(len(set(ids))==len(ids) and all(re.fullmatch(r"DF-\d{6}",v) for v in ids), name)
            linked[e["tab"]] = set(ids)
    ids = linked["Каталог"]
    require(len(ids)>=412 and ids==linked["Реестр DF"]==linked["R2 Trace"], "DF mismatch")
    print(f"PASS {count} docs, {len(m['files'])-count} sheets, {len(ids)} linked IDs")
    return m


def find(root, term, limit, also=()):
    """Validate once per request. Search the exact bytes that passed validation."""
    snapshot = {}
    manifest = check(root, snapshot=snapshot)
    for query in dict.fromkeys((term, *also)):
        search(manifest, snapshot, query, limit)


def search(m, snapshot, term, limit):
    needle = term.casefold()
    exact = re.fullmatch(r"df-\d{6}", needle)
    hits = 0
    for e in sorted(m["files"], key=lambda e: (e.get("tab") not in ("Каталог","Реестр DF","R2 Trace"),e["path"])):
        lines = snapshot[e["path"]].split("\n")
        for n,line in enumerate(lines,1):
            pos = line.casefold().find(needle)
            if pos < 0:
                continue
            if exact and e.get("tab") in ("Каталог","Реестр DF","R2 Trace"):
                row = json.loads(line)
                cat = e["tab"]=="Каталог"
                if len(row)<=int(cat) or row[int(cat)].casefold()!=needle:
                    continue
                header = json.loads(lines[4 if cat else 0])
                snippet = "\n".join(f"{k} — {v}" for k,v in zip(header,row) if v)
            else:
                snippet = line[max(0,pos-70):pos+150]
            print(f"{e['path']}:{n} {snippet}")
            hits += 1
            if hits >= limit:
                return
    require(hits, "No results for " + term)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=["check","find","stage","import"])
    parser.add_argument("term", nargs="?")
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--limit", type=int, default=12)
    parser.add_argument("--also", action="append", default=[], help="Additional find term, same checked snapshot")
    args = parser.parse_args()
    if args.also and args.command != "find":
        parser.error("--also requires find")
    if args.command=="stage":
        require(os.getenv("DF_DRIVE_TOKEN"), "Set a temporary read-only DF_DRIVE_TOKEN outside the repository")
    configure(args.root if args.command in ("check","find") else ROOT)
    if args.command=="check":
        check(args.root)
        if BOOKS_FOLDER:
            from books import check_private
            check_private(args.root)
    elif args.command=="find":
        require(args.term and all(t.strip() for t in (args.term, *args.also)) and args.limit>0, "Specify query and positive limit")
        find(args.root, args.term, args.limit, args.also)
    else:
        require(args.root.resolve()!=ROOT.resolve() and not args.root.exists(), "Use --root NEW_DIRECTORY")
        old = check(ROOT) if (ROOT/"manifest.json").exists() else None
        with tempfile.TemporaryDirectory() as tmp:
            if args.command=="stage":
                fetch(Path(tmp))
                build(Path(tmp), args.root)
            else:
                build(Path(args.term), args.root)
        for f in ("sources.json","README.md",".gitattributes"):
            if (ROOT/f).is_file():
                (args.root/f).write_bytes((ROOT/f).read_bytes())
        if BOOKS_FOLDER:
            from books import check_private
            check_private(ROOT)
            (args.root/"books").mkdir()
            for file in ("catalog.json", "INDEX.md"):
                (args.root/"books"/file).write_bytes((ROOT/"books"/file).read_bytes())
            check_private(args.root)
        if old:
            new = json.loads(read(args.root/"manifest.json"))
            missing = {x["path"] for x in old["files"]}-{x["path"] for x in new["files"]}
            require(not missing, f"Missing sources: {missing}")
        print("Staged only. Review diff and privacy before publication.")
