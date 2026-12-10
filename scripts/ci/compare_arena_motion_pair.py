"""Compare existing native arena ZIPs, not render or launch another test.

Usage: python compare_arena_motion_pair.py A.zip B.zip --rect X0 Y0 X1 Y1
Rectangles are half-open in source pixels; repeat for disjoint allowed areas.
An optional instance-ID normalization uses a bijective first-occurrence mapping.
"""
import argparse
import hashlib
import io
import json
from pathlib import Path
import zipfile

from PIL import Image, ImageChops, ImageDraw

FRAMES = (0, 15, 30, 45, 59, 180)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def evidence(path):
    with zipfile.ZipFile(path) as archive:
        assert archive.testzip() is None, path
        manifest = archive.read('evidence.sha256').decode().splitlines()
        for entry in manifest:
            expected, name = entry.split(maxsplit=1)
            assert digest(archive.read(name.strip().lstrip('*'))) == expected, name
        rows = [json.loads(line) for line in archive.read('events.jsonl').splitlines()]
        overlay = [r for r in rows if r['type'] == 'arena_motion_v2']
        assert overlay, 'No arena motion telemetry'
        done = [r['elapsed'] for r in overlay if r['finished']]
        assert done and max(done)-min(done) < 0.00001, 'Result clock not frozen'
        assert max(r['elapsed'] for r in overlay) > 1, 'Clock did not advance'
        return {
            'zip_sha256': digest(path.read_bytes()),
            'revision': archive.read('revision.txt').decode().strip(),
            'manifest_entries': len(manifest),
            'rows': [r for r in rows if r['type'] != 'arena_motion_v2'],
            'overlay': overlay,
            'pcm_sha256': digest(archive.read('mixer.wav')),
            'frames': [Image.open(io.BytesIO(archive.read(f'arena_{i}.png'))).convert('RGBA') for i in FRAMES],
        }


def normalize(rows):
    ids = {}

    def visit(value):
        if isinstance(value, dict):
            return {k: ids.setdefault(v, len(ids)+1) if k == 'id' and type(v) is int else visit(v)
                    for k, v in value.items()}
        if isinstance(value, list):
            return [visit(v) for v in value]
        return value

    return [visit(row) for row in rows], len(ids)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('a', type=Path)
    p.add_argument('b', type=Path)
    p.add_argument('--rect', type=int, nargs=4, action='append', default=[])
    p.add_argument('--normalize-instance-ids', action='store_true')
    p.add_argument('--allow-different-revision', action='store_true')
    p.add_argument('--require-motion', action='store_true')
    args = p.parse_args()
    a, b = evidence(args.a), evidence(args.b)
    same_revision = a['revision'] == b['revision']
    assert same_revision or args.allow_different_revision, 'Different revision; explicit comparison required'
    ar, br = a['rows'], b['rows']
    raw_equal = ar == br
    actor_counts = None
    if args.normalize_instance_ids:
        ar, n = normalize(ar)
        br, m = normalize(br)
        actor_counts = [n, m]
        assert n == m, 'Different actor count'
    assert ar == br, 'Non-overlay telemetry differs'
    assert a['pcm_sha256'] == b['pcm_sha256'], 'PCM differs'
    result = []
    for i, x, y in zip(FRAMES, a['frames'], b['frames']):
        assert x.size == y.size == (1280, 720)
        bands = ImageChops.difference(x, y).split()
        diff = bands[0]
        for band in bands[1:]:
            diff = ImageChops.lighter(diff, band)
        changed = diff.point(lambda v: 255 if v else 0)
        mask = Image.new('L', x.size)
        draw = ImageDraw.Draw(mask)
        for x0, y0, x1, y1 in args.rect:
            assert 0 <= x0 < x1 <= x.width and 0 <= y0 < y1 <= x.height
            draw.rectangle((x0, y0, x1-1, y1-1), fill=255)
        outside = ImageChops.subtract(changed, mask)
        result.append({'frame': i, 'changed': changed.histogram()[255],
                       'outside': outside.histogram()[255], 'max_channel': diff.getextrema()[1]})
    assert not any(r['outside'] for r in result), result
    if args.require_motion:
        assert any(r['changed'] for r in result), 'No visible difference in sampled frames'
    print(json.dumps({
        'revision_a': a['revision'], 'revision_b': b['revision'], 'same_revision': same_revision,
        'zip_sha256_a': a['zip_sha256'], 'zip_sha256_b': b['zip_sha256'],
        'manifest_entries': [a['manifest_entries'], b['manifest_entries']],
        'matched_rows': len(ar), 'raw_rows_equal': raw_equal,
        'normalized_actor_counts': actor_counts, 'pcm_sha256': a['pcm_sha256'],
        'motion_samples': [len(a['overlay']), len(b['overlay'])],
        'frames': result,
        'limitations': 'Sampled native PNG and telemetry comparison; not art acceptance or performance profiling.',
    }, indent=2))


if __name__ == '__main__':
    main()
