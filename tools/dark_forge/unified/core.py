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
