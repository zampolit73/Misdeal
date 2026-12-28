"""Single trusted profile per process. No paths or shell commands supplied by MCP."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
from collections import Counter, OrderedDict
from threading import RLock

HERE = Path(__file__).resolve().parent
BASE = HERE.parent
sys.path.insert(0, str(BASE))

# Reuse Python modules only while their source matches this worker's startup.
DESIGN_FILES = tuple(BASE / (name + '.py') for name in ('design', 'reading', 'shared'))


def stamps(files):
    return tuple(hashlib.sha256(p.read_bytes()).digest() for p in files)


STARTUP = stamps(DESIGN_FILES) if all(p.is_file() for p in DESIGN_FILES) else None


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
                    queue=[{k:t.get(k) for k in ('id','role','goal')} for t in sorted(tasks,key=lambda v:v.get('priority',100)) if t['status']=='todo'][:3],
                    active=[t['id'] for t in tasks if t['status'] in ('in_progress','review')])

    def memo(self, key, files, fn):
        with self.lock:
            sig = stamps(files)
            if key in self.cache and self.cache[key][0]==sig:
                self.metrics['hits']+=1
                return self.cache[key][1]
            value = fn(sig)
            if sig != stamps(files):
                raise ValueError('Inputs changed, retry')
            if len(self.cache)>=64:
                self.cache.popitem(last=False)
            self.cache[key]=(sig,value)
            return value

    def legacy(self, tool, args):
        if not self.native or tool not in ('design','forge','knowledge'):
            raise ValueError('Adapter unavailable')
        if tool=='forge' and args[:2]==['plan','--paths']:
            import forge
            board=json.loads(read(self.file(self.p['board'])))
            forge.validate(board,sources=False)
            forge.studio.memory.cache_clear()
            return (json.dumps(forge.dispatch(board,args[2:]),indent=2)+chr(10)).encode()
        def invoke(sig=None):
            if tool == 'design' and sig[:len(DESIGN_FILES)] == STARTUP:
                if len(args) == 3 and args[1] == '--role' and not args[0].startswith('-'):
                    import design
                    return design.brief(args[0], args[2]).encode()
                if len(args) == 2 and args[0] == '--role':
                    import design
                    return design.brief(None, args[1]).encode()
            # A worker that has seen a code change must run the current CLI.
            self.metrics['processes']+=1
            p=subprocess.run([sys.executable,str(BASE/(tool+'.py')),*args],cwd=self.root,
                capture_output=True,timeout=25,env=dict(os.environ,PYTHONIOENCODING='utf-8'))
            if p.returncode:
                raise ValueError('No validated result. Check topic, board, scope or knowledge snapshot.')
            return p.stdout
        if tool=='design':
            files=list(DESIGN_FILES)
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
            rows=self.memo(rel,[path],lambda _:read(path).splitlines())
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
            'ui':r'интерфейс|\bux\b|\bui\b|типограф|hud|клик|читаб', 'artist':'спрайт|иллюстр|арт|sprite',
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
            forge.studio.memory.cache_clear()
            plan=forge.dispatch(board,list(paths),risks)
        return dict(role=lead, skill=roles.get(lead),plan=plan,
                    brief=self.legacy('design',['--role',lead]).decode()[:600] if self.native else None)

    def handoff(self, key):
        t=next((t for t in self.board() if t['id']==key),None)
        if not t:
            raise ValueError('Unknown task')
        data=json.loads(self.legacy('forge',['next','--id',key])) if self.native else t
        return dict(project=self.p['id'],task=key,revision=self.revision(),goal=t['goal'],
            constraints=self.p['constraints'],decisions=self.p['sources']['decision'],
            references=[t.get('source'),t.get('source_revision')],acceptance=t.get('gates',[]),
            status=t['status'],results=t.get('checks',{}),risks=t.get('failures',[]),
            next=t.get('next'),role=t['role'],owner=t.get('owner'),cycle=data.get('cycle'),
            dependencies=data.get('waiting_for'),plan=data.get('plan'),evidence_revision=t.get('revision'))

    def execute(self, action, q=''):
        if not isinstance(q,str) or len(q)>400 or any(ord(c)<32 for c in q) or q.strip().startswith('-'):
            raise ValueError('Invalid input')
        q=q.strip()
        start=time.perf_counter()
        self.metrics['requests']+=1
        try:
            if action=='dashboard': return self.dashboard()
            if action=='tasks':
                return [{k:t.get(k) for k in ('id','role','status','goal','next')} for t in self.board()
                        if q.casefold() in (t['id']+' '+t['goal']+' '+t['status']).casefold()]
            if action=='handoff': return self.handoff(q)
            if action=='search': return self.search(q)
            if action=='decisions': return self.search(q,'decision')
            if action=='knowledge': return self.library(q)
            if action=='route':
                goal,*paths=q.split('|')
                return self.route(goal,[s.strip() for s in paths])
            if action in ('design','ux','art'):
                role={'design':'designer','ux':'ui','art':'director'}[action]
                return self.legacy('design',[q,'--role',role]).decode() if self.native else self.search(q)
            if action=='quality':
                if not self.native:
                    return dict(checks=self.p.get('checks',[]),acceptance='Requires project-specific runner')
                goal,*paths=q.split('|')
                return dict(board=self.legacy('forge',['validate']).decode(),scope=self.route(goal,[s.strip() for s in paths]),
                            acceptance='Not granted. Verify evidence on the target revision.')
            if action=='references':
                from opengame import search
                return search(q)
            if action=='settings':
                return dict(profile=self.p,external_filters=os.getenv('DF_OPENGAME')=='1',access='read only')
            if action=='metrics': return {k:round(v,2) for k,v in self.metrics.items()}
            if action=='ci':
                repo=self.p['repository']
                sha=self.revision()
                if not re.fullmatch('[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+',repo) or not re.fullmatch('[0-9a-f]{40}',sha):
                    raise ValueError('Missing repository or revision')
                if os.getenv('DF_GH_READ')!='1':
                    return dict(disabled=True,revision=sha)
                raw=subprocess.check_output(['gh','run','list','--repo',repo,'--commit',sha,
                    '--json','name,status,conclusion,url,headSha'],timeout=10,stderr=subprocess.DEVNULL)
                return dict(revision=sha,runs=json.loads(raw))
            if action=='history': return self.git('log','-8','--format=%h %cs %s')
            if action=='files': return [f for f in self.git('ls-files').splitlines() if q.casefold() in f.casefold()][:40]
            if action=='compare':
                from frames import compare
                return compare(self,q)
            raise ValueError('Unknown action')
        except Exception:
            self.metrics['errors']+=1
            raise
        finally:
            self.metrics['ms']+=round((time.perf_counter()-start)*1000,2)
