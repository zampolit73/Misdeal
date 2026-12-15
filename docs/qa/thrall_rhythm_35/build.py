"""Offline comparison built from Godot Movie Maker captures. Run from the repository root."""
import base64
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHEET = Path("assets/pixel/units/enemy_visual_polish/bone_thrall.webp.b64")
PREFIX = "data:image/webp;base64,"
FIGHTS = {"solo": (280, 327, 331, 381), "jack": (249,)}


def load(folder, route):
    subprocess.run(["sha256sum", "-c", "evidence.sha256", "--quiet"], cwd=folder, check=True)
    rows = [json.loads(line) for line in (folder / "events.jsonl").read_text().splitlines()]
    hits = [r for r in rows if r["type"] == "attack" and r["actor"]["role"] == "bone_thrall"]
    assert tuple(r["engine_frame"] for r in hits) == FIGHTS[route]
    assert len({r["actor"]["id"] for r in hits}) == (2 if route == "solo" else 1)
    poses = {(r["id"], r["engine_frame"]): r for r in rows if r["type"] == "pose"}
    return hits, poses


def frames(folder, frame, event, poses, crop):
    # The recording sample index is five below the engine frame counter.
    seq = []
    for f in range(frame - 20, frame + 12):
        pose = poses[event["actor"]["id"], f]
        assert pose["sample"] == f - 5
        assert pose["facing_left"]
        seq.append(pose["displayed_anim"][0] + str(pose["displayed_cel"]))
    assert seq[20] == "a4"
    data = subprocess.check_output([
        "ffmpeg", "-nostdin", "-loglevel", "error", "-threads", "1", "-filter_threads", "1",
        "-f", "image2", "-start_number", str(frame - 25), "-i", str(folder / "still_%04d.png"),
        "-vf", f"format=rgb24,crop={crop},tile=4x8", "-frames:v", "1",
        "-c:v", "libwebp", "-lossless", "1", "-compression_level", "3", "-f", "image2pipe", "-"
    ])
    assert data[8:12] == b"WEBP"
    return seq, PREFIX + base64.b64encode(data).decode()


def build(root, out):
    urls, shots = [], []
    for route, fight in FIGHTS.items():
        inputs = [root / f"thrall35-{state}-1280x720-last_bell_{route}" for state in ("before", "after")]
        assert (inputs[0] / "mixer.wav").read_bytes() == (inputs[1] / "mixer.wav").read_bytes()
        runs = [load(d, route) for d in inputs]
        crop = "364:224:366:304" if route == "solo" else "364:224:396:304"
        for i, frame in enumerate(fight):
            shot = dict(frame=frame)
            for key, folder, (hits, poses) in zip(("old", "new"), inputs, runs):
                shot[key], image = frames(folder, frame, hits[i], poses, crop)
                urls.append(image)
            assert shot["new"][19:21] == ["a3", "a4"]
            shots.append(shot)
    sheet = PREFIX + base64.b64encode(base64.b64decode(SHEET.read_bytes())).decode()
    html = (HERE / "template.html").read_text().replace("SHOTS", json.dumps(shots))
    html = html.replace("ATLAS", sheet).replace("TILES", json.dumps(urls))
    out.mkdir(exist_ok=True, parents=True)
    (out / "Misdeal_Thrall_35.html").write_text(html)
    (out / "check.html").write_text(html.replace("/*TEST*/", (HERE / "test.js").read_text()))


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
