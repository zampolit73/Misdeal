"""Install a private Studio runtime outside Git and start its verified tunnel client."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import platform
import subprocess
import sys
import tempfile
import urllib.request
import venv
import zipfile

HERE = Path(__file__).resolve().parent
VERSION = 'v0.0.23'
DIGESTS = {
    "darwin-amd64": "26de56db159b428c583e29ddeaf5fdce29847c42bf9cd3b2e05c33ff9fdf11ee",
    "darwin-arm64": "945de1baef2786169f61ea487e6ba5d97ceaa675fa4d4be6f96908eba70232e7",
    "linux-amd64": "efec9415c4a565f569d93cb535782428bf53d0ec9566afbb80a352e8525c192f",
    "linux-arm64": "eb2613d8d6dbcfdb6ed1babf9e7cedb031a4294e9ebddeead74b59621a06787a",
    "windows-amd64": "9a6916c05318ec1eca4caeb2b1706e6f888560476633784aa93b887519bc5e36",
    "windows-arm64": "29e8c117560d0ec4b81c0ae4ce99d9469a4070a6c842ce18af8f46a0c7270ba1"
}


def target():
    arch = platform.machine().lower()
    cpu = {'x86_64':'amd64', 'amd64':'amd64', 'aarch64':'arm64', 'arm64':'arm64'}.get(arch)
    name = platform.system().lower()+'-'+str(cpu)
    if name not in DIGESTS:
        raise SystemExit('Unsupported host. Install tunnel-client manually and use connect.py.')
    return name


def install_client(root):
    system = target()
    asset = f'tunnel-client-{VERSION}-{system}.zip'
    archive = root / asset
    if not archive.exists():
        url = 'https://github.com/openai/tunnel-client/releases/download/'+VERSION+'/'+asset
        with urllib.request.urlopen(url,timeout=90) as response:
            data = response.read(60_000_000)
        if hashlib.sha256(data).hexdigest() != DIGESTS[system]:
            raise ValueError('Unexpected release download. No binary installed.')
        archive.write_bytes(data)
    data = archive.read_bytes()
    if hashlib.sha256(data).hexdigest() != DIGESTS[system]:
        raise ValueError('Cached release does not match the pinned OpenAI digest')
    from io import BytesIO
    with zipfile.ZipFile(BytesIO(data)) as source:
        binary = 'tunnel-client.exe' if os.name=='nt' else 'tunnel-client'
        content = source.read(binary)
    exe = root / binary
    if not exe.exists() or exe.read_bytes()!=content:
        with tempfile.NamedTemporaryFile(dir=root,delete=False) as tmp:
            tmp.write(content)
        os.chmod(tmp.name,0o700)
        os.replace(tmp.name,exe)
    return exe


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=['test','run'])
    parser.add_argument('--tunnel-id', default=os.getenv('CONTROL_PLANE_TUNNEL_ID',''))
    args = parser.parse_args()
    if args.mode=='run' and not args.tunnel_id:
        parser.error('Supply the private --tunnel-id from Platform. Never pass a key here.')
    root = Path.home()/'.dark-forge'/'studio8-runtime'
    root.mkdir(mode=0o700,parents=True,exist_ok=True)
    exe = install_client(root)
    envdir = root/'env'
    python = envdir/('Scripts/python.exe' if os.name=='nt' else 'bin/python')
    if not python.exists():
        venv.create(envdir,with_pip=True)
    env = dict(os.environ)
    for k in ('CONTROL_PLANE_API_KEY','OPENAI_ADMIN_KEY','OPENAI_API_KEY','PYTHONPATH','PYTHONHOME'):
        env.pop(k,None)
    probe = 'import importlib.metadata as m, PIL; sys_version=m.version("mcp"); raise SystemExit(sys_version!="1.29.0")'
    if subprocess.run([python,'-c',probe],env=env,stderr=subprocess.DEVNULL).returncode:
        subprocess.run([python,'-m','pip','install','mcp==1.29.0','Pillow>=10,<13'],env=env,check=True)
    subprocess.run([python,HERE/'check_mcp.py'],env=env,check=True)
    cmd = [python,HERE/'connect.py',args.mode,'--client',exe]
    if args.mode=='run':
        cmd.extend(['--tunnel-id',args.tunnel_id])
        if 'CONTROL_PLANE_API_KEY' in os.environ:
            env['CONTROL_PLANE_API_KEY']=os.environ['CONTROL_PLANE_API_KEY']
    subprocess.run(cmd,env=env,check=True)


if __name__=='__main__':
    main()
