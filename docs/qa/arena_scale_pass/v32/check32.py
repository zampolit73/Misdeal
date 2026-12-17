from pathlib import Path
import math,sys,re
for hz in (30,60,120):
    raw=Path(sys.argv[1],f'trace-{hz}.log').read_text()
    assert 'V32 OK 44 pairs' in raw
    print(hz,raw.split('V32 OK ')[1].splitlines()[0])
    for part in raw.split('MODE ')[1:]:
        mode=part.splitlines()[0]
        events=[[],[]]
        redirects=[[],[]]
        metrics=[[],[]]
        side=0
        for line in part.splitlines():
            r=line.split()
            if not r: continue
            if r[0]=='SAMPLE':
                assert ('before' if side==0 else 'after') in line
                side=1-side
            if r[0]=='SWITCH': redirects[int(r[1])].append(r[2:])
            if r[0]=='MOTION' and r[3]=='1': metrics[int(r[1])].append([float(v) for v in r[4:6]])
            if r[0] in ('ENEMY','STRIKE'): events[side].append(r[:-4]+r[-2:])
            if r[0]=='ROOM' and re.search('[1-9]',line.split(' ',2)[2]): print(line)
        assert redirects[0]==redirects[1]
        assert [[*v[:-2],v[-1]] for v in events[0]] == [[*v[:-2],v[-1]] for v in events[1]]
        assert all(v[-2]=='1' for v in events[1])
        print(mode,len(events[0]),'contacts',sum(v[-2]=='0' for v in events[0]),'V31 misses, V32 misses 0',len(redirects[0]),'changes',sum(v[-1]=='1' for v in redirects[0]),'after gap')
        for side,values in enumerate(metrics):
            if values:
                step,turn=map(sorted,zip(*values))
                k=math.ceil(len(step)*.95)-1
                print('V'+str(31+side),len(step),'step p95/max',step[k],step[-1],'delta p95/max',turn[k],turn[-1],'total',round(sum(turn),2))

