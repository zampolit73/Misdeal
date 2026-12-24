"""Measured reference deltas, never an automatic artistic approval."""
from datetime import datetime
import json
from pathlib import Path
import hashlib


def compare(a,b):
    from PIL import Image
    import numpy as np
    def read(path):
        with Image.open(path) as im:
            if 'A' not in im.getbands():
                raise ValueError('Use aligned RGBA renders on transparent backgrounds')
            rgba=np.asarray(im.convert('RGBA'))
        mask=rgba[:,:,3]>127
        if not mask.any() or mask.all():
            raise ValueError('Expected both silhouette and background')
        yy,xx=np.where(mask)
        box=[int(v) for v in (xx.min(),yy.min(),xx.max()+1,yy.max()+1)]
        return mask,rgba[:,:,:3].astype(float),box
    x,u,left=read(a)
    y,v,right=read(b)
    if x.shape!=y.shape or not (x&y).any():
        raise ValueError('Unmatched reference')
    shared=x&y
    iou=float(shared.sum()/(x|y).sum())
    delta=np.abs(u[shared]-v[shared])
    luma=delta @ [.2126,.7152,.0722]
    def aspect(box):
        return (box[2]-box[0])/(box[3]-box[1])
    ratio=abs(aspect(left)/aspect(right)-1)
    warn=[]
    if iou<.99 or ratio>.01:
        warn.append('silhouette')
    if luma.mean()>8:
        warn.append('lighting or finish')
    if delta.mean(axis=0).max()>10:
        warn.append('material colour')
    return dict(sha256=[hashlib.sha256(p.read_bytes()).hexdigest() for p in (a,b)],
                bounds=[left,right],silhouette_iou=iou,aspect_error=ratio,
                mean_abs_rgb=delta.mean(axis=0).tolist(),weighted_delta=float(luma.mean()),
                highlights=[float((p[shared].max(axis=1)>=248).mean()) for p in (u,v)],
                warnings=warn,review_required=True)


def analyze(paths):
    rows=[]
    for path in paths:
        data=json.loads(path.read_text())
        if 'jobs' not in data:
            rows.append(dict(source=path.name,seconds=data['total_seconds'],
                             retries=data['retries'],stages=data['stages']))
            continue
        for job in data['jobs']:
            if not job.get('completed_at') or not job.get('started_at'):
                continue
            def elapsed(item):
                def stamp(k):
                    return datetime.fromisoformat(item[k].replace('Z','+00:00'))
                return (stamp('completed_at')-stamp('started_at')).total_seconds()
            times={}
            for task in job['steps']:
                if task.get('started_at') and task.get('completed_at'):
                    key=task['name']
                    times[key]=times.get(key,0)+elapsed(task)
            rows.append(dict(source=job['name'],id=job['id'],sha=job['head_sha'],
                             seconds=elapsed(job),status=job['conclusion'],
                             run_attempt=job.get('run_attempt'),stages=times))
    if not rows:
        raise ValueError('No completed jobs')
    for row in rows:
        row['slowest']=max(row['stages'],key=row['stages'].get,default=None)
    return dict(jobs=sorted(rows,key=lambda x:-x['seconds']),
                note='Overlapping jobs are not summed. Run attempts can include partial reruns.')
