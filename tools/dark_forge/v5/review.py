"""Paired dealer captures. Review flags do not confer art approval."""
import base64
import json
from pathlib import Path
import re
import subprocess
import tempfile


def inspect(a, b, previous):
    from PIL import Image, ImageChops, ImageStat
    with Image.open(a) as left, Image.open(b) as right:
        if left.size != right.size:
            raise ValueError("Resolution drift")
        x,y = left.convert('L'),right.convert('L')
    def clip(im):
        return sum(im.histogram()[250:])*100/(im.width*im.height)
    def delta(u,v):
        return ImageStat.Stat(ImageChops.difference(u,v)).mean[0]
    flags=[]
    if clip(y)-clip(x)>.1:
        flags.append("Пересвет")
    if ImageStat.Stat(y).stddev[0]<ImageStat.Stat(x).stddev[0]*.8:
        flags.append("Падение контраста")
    if previous and delta(y,previous[1])>delta(x,previous[0])+3:
        flags.append("Скачок между кадрами")
    return [round(delta(x,y),3),flags],(x,y)


def load(root,name,default=None):
    f=root/name
    return json.loads(f.read_text()) if f.exists() else default


def cameras(root):
    f=root/'frames.jsonl'
    if not f.exists():
        return {}
    rows={}
    for line in f.read_text().splitlines():
        r=json.loads(line)
        rows[(r['take'],r['frame'])]=(r['camera'],r['fov'])
    return rows


def regressions(pair,takes):
    issues=[]
    for name in takes:
        a,b=[r.get('takes',{}).get(name,{}) for r in pair]
        for metric in ('draws','primitives','texture_bytes','video_bytes','interval_us'):
            if a.get(metric) and b.get(metric):
                ratio=b[metric]['p95']/a[metric]['p95']
                if ratio>1.1:
                    issues.append(f'{name} · {metric} p95 +{(ratio-1)*100:.1f}%')
    return issues


def panel(roots,takes,out,width=800,timeline=None):
    refs=[(p/'source.txt').read_text().strip() for p in roots]
    cams=list(map(cameras,roots))
    history=[load(p,'budgets.json',{}) for p in roots]
    record=dict(warnings=regressions(history,takes),refs=refs,stats=history,locked=all(cams),takes={},
                timeline=json.loads(timeline.read_text()) if timeline else [])
    for take in takes:
        if not re.fullmatch('[a-z][a-z0-9_]*',take):
            raise ValueError("Invalid take")
        paths=[sorted(r.glob(take+'_???.jpg')) for r in roots]
        n=len(paths[0])
        if not n or any([p.name for p in seq]!=[f'{take}_{i:03d}.jpg' for i in range(n)] for seq in paths):
            raise ValueError("Missing or unpaired frames")
        prev=None
        rows=[]
        for i,(x,y) in enumerate(zip(*paths)):
            if all(cams) and cams[0][take,i]!=cams[1][take,i]:
                raise ValueError(f'Camera drift {take} {i}')
            row,prev=inspect(x,y,prev)
            rows.append(row)
        record['takes'][take]=rows
    report=json.dumps(record,ensure_ascii=False,indent=2)
    with tempfile.TemporaryDirectory() as d:
        for take, rows in record['takes'].items():
            for root in roots:
                subprocess.run(['ffmpeg','-loglevel','error','-y','-start_number','0','-i',
                    str(root/(take+'_%03d.jpg')),'-frames:v',str(len(rows)),'-vf',f'scale={width}:-2',
                    '-q:v','6','-start_number','0',d+'/%03d.jpg'],check=True)
                for i,row in enumerate(rows):
                    row.append(base64.b64encode((Path(d)/f'{i:03d}.jpg').read_bytes()).decode())
    template=Path(__file__).with_name('panel.html').read_text()
    html=template.replace('/*RECORD*/',json.dumps(record,ensure_ascii=False).replace('<',r'\u003c'))
    out.mkdir(parents=True,exist_ok=False)
    (out/'review.json').write_text(report+'\n')
    (out/'index.html').write_text(html)
    return dict(frames=sum(map(len,record['takes'].values())),path=str(out/'index.html'))
