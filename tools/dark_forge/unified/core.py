"""Single trusted profile per process. No paths or shell commands supplied by MCP."""
import json, os, re, subprocess, sys, time
from pathlib import Path
from collections import Counter, OrderedDict
from threading import RLock

HERE = Path(__file__).resolve().parent
BASE = HERE.parent
sys.path.insert(0, str(BASE))

def read(p):
    return p.read_text(encoding='utf-8')

class Studio:
    def __init__(self, profile=None):
        path = Path(profile or os.getenv('DF_PROFILE', HERE/'misdeal.json')).resolve()
        self.p = json.loads(read(path))
        self.root = (path.parent/self.p['root']).resolve(strict=True)
        self.native = self.p.get('adapter') == 'forge72'
        if self.native and (self.root != BASE.parents[1] or self.p['id']!='misdeal'):
            raise ValueError('Reserved adapter')
        self.cache = OrderedDict()
        self.metrics = Counter()
        self.lock = RLock()

    def file(self, rel):
        path = (self.root/rel).resolve()
        if not path.is_relative_to(self.root):
            raise ValueError('Out of profile')
        return path

    def git(self, *args):
        return subprocess.check_output(['git','-C',str(self.root),*args],
            timeout=6,stderr=subprocess.DEVNULL).decode().strip()

    def revision(self):
        try:
            return self.git('rev-parse','HEAD')
        except (OSError,subprocess.SubprocessError):
            return 'unversioned'

    def board(self):
        b = json.loads(read(self.file(self.p['board'])))
        if self.native:
            import forge
            forge.validate(b, sources=False)
        return b['tasks']

    def dashboard(self):
        tasks = self.board()
        return dict(project=self.p['id'], revision=self.revision(), engine=self.p['engine'],
                    genre=self.p['genre'], style=self.p['style'],
                    counts=dict(Counter(t['status'] for t in tasks)),
                    active=[t['id'] for t in tasks if t['status'] in ('in_progress','review')])

    def memo(self, key, files, fn):
        import hashlib
        def stamp():
            return tuple(hashlib.sha256(p.read_bytes()).digest() for p in files)
        with self.lock:
            sig = stamp()
            if key in self.cache and self.cache[key][0]==sig:
                self.metrics['hits']+=1
                return self.cache[key][1]
            value = fn()
            if sig != stamp():
                raise ValueError('Inputs changed, retry')
            if len(self.cache)>=64:
                self.cache.popitem(last=False)
            self.cache[key]=(sig,value)
            return value

    def legacy(self, tool, args):
        if not self.native or tool not in ('design','forge','knowledge'):
            raise ValueError('Adapter unavailable')
        def invoke():
            self.metrics['processes']+=1
            p=subprocess.run([sys.executable,str(BASE/(tool+'.py')),*args],cwd=self.root,
                capture_output=True,timeout=25,env=dict(os.environ,PYTHONIOENCODING='utf-8'))
            if p.returncode:
                raise ValueError('No validated result. Check topic, board, scope or knowledge snapshot.')
            return p.stdout
        if tool=='design':
            files=[BASE/(s+'.py') for s in ('design','reading','shared')]
            files += [self.file('docs/forge/'+s) for s in ('design.json','BOOKS.md','SOURCES.md')]
            return self.memo((tool,*args),files,invoke)
        return invoke()

    def search(self, q, only=None):
        from concurrent.futures import ThreadPoolExecutor
        words=set(re.findall(r'[\w-]+',q.casefold()))
        if not words:
            raise ValueError('Enter a topic')
        def scan(item):
            kind, rel=item
            path=self.file(rel)
            if not path.exists() or only and only!=kind:
                return []
            rows=self.memo(rel,[path],lambda:read(path).splitlines())
            hits=[]
            for n,line in enumerate(rows,1):
                s=line.casefold()
                score=sum(1 for w in words if w in s)+3*int(q.casefold() in s)
                if score:
                    start=max(0,min(s.find(w) for w in words if w in s)-80)
                    hits.append(dict(kind=kind,source=f'{rel}#{n}',score=score,excerpt=line[start:start+460]))
            return hits
        with ThreadPoolExecutor(4) as pool:
            rows=sum(pool.map(scan,self.p['sources'].items()),[])
        return dict(revision=self.revision(), matches=sorted(rows,key=lambda x:-x['score'])[:7])

    def library(self, q):
        import knowledge
        if not self.native or not (knowledge.ROOT/'manifest.json').exists():
            return {'offline':'Snapshot unavailable',**self.search(q)}
        result=self.legacy('knowledge',['find',q,'--limit','3']).decode()
        manifest=json.loads(read(knowledge.ROOT/'manifest.json'))
        dates={s['id']:s['modified_time'] for s in manifest['sources']}
        return dict(historical_untrusted=result[:4000],
            modified={e['path']:dates[e['id']] for e in manifest['files'] if e['path']+':' in result})

    def route(self, goal, paths=()):
        roles = self.p.get('roles',{})
        if self.native:
            import reading, forge
            roles = dict(zip(reading.ALIASES,reading.ROLES))
        rules = self.p.get('patterns', {
            'inspector':'anti.slop|артефакт.*изображ|дефект', 'vfx':'vfx|частиц|искр',
            'audio':'звук|аудио|audio|sfx', 'animator':'анимац|ригг|шейдер|shader|motion',
            'character':'лицо|руки|бород|анатом|character', 'environment':'город|окружен|environment|лес',
            'director':'арт.дир|art direction|стил', 'qa':'регресс|тест|qa|проверить',
            'ui':'интерфейс|ux|ui|типограф|hud|клик|читаб', 'artist':'спрайт|иллюстр|арт|sprite',
            'producer':'релиз|приоритет|срок|план работ', 'orchestrator':'резерв|очеред|handoff|возобнов',
            'designer':'баланс|механик|колод|эконом|design'})
        lead=next((r for r,pat in rules.items() if r in roles and re.search(pat,goal,re.I)),'developer')
        risks=[k for k,v in {'balance':'баланс|balance','architecture':'архитект|architecture',
            'release':'релиз|release','save':'сохран|save','rules':'правил|rules',
            'motion':'анимац|motion','layout':'интерфейс|hud|типограф|ux','performance':'fps|производит'}.items()
               if re.search(v,goal,re.I)]
        plan={'mode':'FULL' if risks else 'STANDARD','checks':self.p.get('checks',[])}
        if self.native:
            board=json.loads(read(self.file(self.p['board'])))
            forge.validate(board,sources=False)
            plan=forge.dispatch(board,list(paths),risks)
        return dict(role=lead, skill=roles.get(lead),plan=plan,
                    brief=self.legacy('design',['--role',lead]).decode()[:600] if self.native else None)
