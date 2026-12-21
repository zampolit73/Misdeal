"""Paired branch-only renders. No changes to the acceptance or release path."""
import base64
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

from performance import preview_scope

ROOT = Path("preview")
ENGINE = "/tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64"


def git(*args):
    return subprocess.check_output(["git", *args])


def scope(base):
    if not re.fullmatch("[0-9a-f]{40}", base):
        raise ValueError("expected a pinned main revision")
    # Compare trees, not just the last push. Both ends of renames count.
    rows = git("diff", "--no-renames", "--raw", "-z", base, "HEAD").split(b"\0")
    paths = []
    for info, path in zip(rows[::2], rows[1::2]):
        if not info.startswith(b":100644 100644 ") or not info.endswith(b" M"):
            raise ValueError("only modifications to regular files can be previewed")
        paths.append(os.fsdecode(path))
    suite = preview_scope(paths)
    if not suite:
        raise ValueError("unsupported or mixed diff, use the full route")
    return dict(base=base, candidate=git("rev-parse", "HEAD").decode().strip(),
                suite=suite, sources=sorted(p for p in paths if p.endswith(".gd")))


def takes(suite, wide):
    """Label, samples per second and paired files. Preserve native source pixels."""
    pairs = {"Раздача": (1, ["01_offer.png"]), "Фокус": (1, ["07_focus_0.png", "07_focus_1.png"])}
    if suite in ("hall", "watch"):
        ext = "png" if wide else "webp"
        if wide:
            for k, name in enumerate(("Дозорный", "Гонец", "Галерея")):
                pairs[name] = 12, [f"watch_{k}_{i:02}.webp" for i in range(24)]
        pairs["Фазы ночи"] = 1, [f"castle_{i}_00.{ext}" for i in range(5)]
        pairs["Витраж"] = 1, [f"chapel_{i:02}.png" for i in (0, 12, 24)]
        if wide and suite == "hall":
            pairs["Зал"] = 1, [f"{p}.webp" for p in (
                "gallery_west", "gallery_east", "masonry_west", "masonry_east",
                "banner_west", "banner_east", "cabinet_detail", "folio_squad", "folio_archive")]
    elif suite == "dealer":
        pairs["Портрет"] = 1, ["08_portrait.png", "09_signet.png"]
        if wide:
            pairs["Взгляд"] = 1, ["dealer_expression.png"]
            pairs["Мимика"] = 24, [f"mouth_{i:02}.webp" for i in range(62)]
            # Inspect the entire take, embed a compact contact sequence.
            for k, name in enumerate(("Кисть", "Реакция")):
                pairs[name] = 4, [f"study_{i:03}.png" for i in range(32*k, 32 if not k else 96, 6)]
    else:
        raise ValueError("unknown suite")
    return pairs


def check(log, suite, wide):
    required = ["LIVE_PREVIEW_PASS "+suite]
    if suite in ("hall", "watch"):
        required.extend(["LIVE_CASTLE_PASS", "LIVE_VIGIL_PASS"])
        if wide:
            required.append("LIVE_WATCH_PASS")
    elif wide:
        required.extend(["LIVE_DEALER_STUDY_PASS 96", "LIVE_MOUTH_PASS"])
    if (re.search(r"^ERROR:|SCRIPT ERROR|LIVE_TABLE_FAIL|Shader compilation failed", log, re.M)
            or not all(marker in log for marker in required)):
        raise ValueError("invalid native preview, see native.log")


def report(meta, wide):
    data = {}
    changed = 0
    for label, (fps, names) in takes(meta["suite"], wide).items():
        frames = []
        for name in names:
            images = [(ROOT / side / name).read_bytes() for side in ("before", "after")]
            if not all(images):
                raise ValueError("empty capture "+name)
            changed += images[0] != images[1]
            frames.append([name] + ["data:image/"+Path(name).suffix[1:]+";base64," +
                                    base64.b64encode(img).decode() for img in images])
        data[label] = [fps, frames]
    title = f"{meta['suite']} · {meta['base'][:9]} → {meta['candidate'][:9]}"
    count = sum(len(frames) for _, frames in data.values())
    note = f"{title} · {count} пар · различаются по файлу {changed}"
    (ROOT/"compare.html").write_text(HTML.replace("@NOTE@", note).replace("@DATA@", json.dumps(data)))
    print(note)
    return note


def capture(side, suite, wide):
    folder = (ROOT/side).resolve()
    folder.mkdir()
    env = dict(os.environ, MISDEAL_LIVE_TABLE_QA=str(folder), MISDEAL_TABLE_SUITE=suite,
               MISDEAL_DEALER_REEL=str(int(wide)), LIBGL_ALWAYS_SOFTWARE="1",
               XDG_DATA_HOME=os.path.join(os.environ["RUNNER_TEMP"], side))
    with (folder/"native.log").open("wb") as log:
        subprocess.run(["timeout", "420s", "xvfb-run", "-a", ENGINE, "--path", ".",
                        "--fixed-fps", "24", "--audio-driver", "Dummy", "--resolution",
                        env["SIZE"], "res://scenes/qa/table_3d_run.tscn"],
                       env=env, stdout=log, stderr=subprocess.STDOUT, check=True)
    check((folder/"native.log").read_text(errors="replace"), suite, wide)


def render():
    if os.environ.get("GITHUB_ACTIONS") != "true" or not os.environ["GITHUB_REF"].startswith("refs/heads/visual/table/"):
        raise ValueError("render only in the disposable preview checkout")
    meta = json.loads((ROOT/"scope.json").read_text())
    if meta != scope(meta["base"]) or meta["candidate"] != os.environ["GITHUB_SHA"]:
        raise ValueError("checkout changed")
    wide = os.environ["SIZE"] == "1280x720"
    files = meta["sources"]
    # Imported assets are identical by construction. Only swap allowlisted
    # GDScript sources, with separate game processes and separate saves.
    subprocess.run(["git", "diff", "--exit-code", "HEAD", "--", *files], check=True)
    started = time.monotonic()
    try:
        subprocess.run(["git", "restore", "--source", meta["base"], "--", *files], check=True)
        capture("before", meta["suite"], wide)
    finally:
        subprocess.run(["git", "restore", "--source", "HEAD", "--", *files], check=True)
    capture("after", meta["suite"], wide)
    note = report(meta, wide)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as summary:
        print(note, f"· {time.monotonic()-started:.1f}s · preview only", file=summary)


HTML = """<!doctype html><html lang="ru"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>Misdeal · Сравнение</title>
<style>body{margin:3%;background:#151417;color:#f1e4cf;font:16px system-ui}
h1{font:32px Georgia}p,figcaption{color:#e2b575}section{display:flex;gap:1%}
figure{margin:0;width:49.5%}img{width:100%;margin-top:8px}
select,button{padding:10px;margin:4px;border:1px solid #987752;color:inherit;background:#28232a}
input{width:96%}@media(max-width:600px){section{display:block}figure{width:100%}}</style>
<h1>Misdeal · Сравнение</h1><p>@NOTE@</p>
<select aria-label="Сцена"></select><button>Пуск</button><span></span>
<input type="range" min="0" value="0" aria-label="Кадр">
<section><figure><figcaption>Было</figcaption><img alt="Было"></figure>
<figure><figcaption>Стало</figcaption><img alt="Стало"></figure></section>
<p>Предварительная проверка. Для приёмки нужен полный прогон в main.</p>
<script>
const data=@DATA@, select=document.querySelector('select'), bar=document.querySelector('input'),
btn=document.querySelector('button'), images=document.querySelectorAll('img');
let timer,frames,fps;
for(const name of Object.keys(data))select.add(new Option(name,name));
function draw(){const [name,a,b]=frames[+bar.value];images[0].src=a;images[1].src=b;
 document.querySelector('span').textContent=name}
function stop(){clearInterval(timer);timer=null;btn.textContent='Пуск'}
select.onchange=()=>{stop();[fps,frames]=data[select.value];bar.max=frames.length-1;
 bar.value=0;btn.disabled=frames.length===1;draw()};
btn.onclick=()=>{if(timer)return stop();btn.textContent='Пауза';
 timer=setInterval(()=>{bar.value=(+bar.value+1)%frames.length;draw()},1000/fps)};
bar.oninput=()=>{stop();draw()};select.value=Object.keys(data)[2];select.onchange()
</script></html>"""


if __name__ == "__main__":
    if sys.argv[1] == "scope":
        meta = scope(sys.argv[2])
        ROOT.mkdir()
        (ROOT/".gdignore").touch()
        (ROOT/"scope.json").write_text(json.dumps(meta, indent=2))
        print(meta)
    elif sys.argv[1:] == ["render"]:
        render()
    else:
        raise SystemExit("use scope SHA or render")
