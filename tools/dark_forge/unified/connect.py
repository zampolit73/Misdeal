"""Start Studio with a private OpenAI tunnel or verify its local transport."""
import argparse
import asyncio
import getpass
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import time
import warnings

HERE = Path(__file__).resolve().parent
SERVER = HERE / 'run.py'


def command():
    # The tunnel launcher parses this string. Never insert a user query or secret.
    parts = [Path(sys.executable).as_posix(), SERVER.as_posix(), 'mcp']
    if any(re.search(r'["\r\n`$;&|<>%]', v) for v in parts):
        raise ValueError('Use a checkout and Python path without shell metacharacters')
    return ' '.join('"'+s+'"' for s in parts)


async def inspect(url):
    import httpx
    from mcp import ClientSession
    from mcp.client.streamable_http import streamable_http_client
    if not re.fullmatch(r'http://127\.0\.0\.1:\d+/v1/mcp/tunnel_[a-zA-Z0-9_-]+',url):
        raise ValueError('Expected the loopback test proxy')
    async with httpx.AsyncClient(trust_env=False,timeout=12) as http:
        async with streamable_http_client(url,http_client=http) as (r,w,_), ClientSession(r,w) as client:
            await client.initialize()
            names={x.name for x in (await client.list_tools()).tools}
            if names != {'forge_open','forge_read','forge_references','forge_ci'}:
                raise ValueError('Unexpected MCP tool inventory')
            for name,params,key in [
                ('forge_open',{},'counts'),
                ('forge_read',{'action':'dashboard'},'project'),
                ('forge_read',{'action':'route','query':'UX'},'role')]:
                response=await client.call_tool(name,params)
                if response.isError or key not in (response.structuredContent or {}).get('data',{}):
                    raise ValueError('Missing structured result '+key)
                print(name, key, 'PASS')
            resource=await client.read_resource('ui://dark-forge/dashboard.html')
            if 'DARK FORGE' not in resource.contents[0].text:
                raise ValueError('Missing panel')
            print('MCP Apps resource PASS. Local proxy only.')


def proxy(exe,folder):
    out=folder/'endpoint.json'
    child=subprocess.Popen([exe,'dev','proxy','--url-file',str(out),'--duration','65s',
                            '--mcp-command',command()],stdout=subprocess.DEVNULL)
    try:
        for _ in range(150):
            if child.poll() is not None: raise RuntimeError('Tunnel proxy exited')
            if out.is_file() and out.stat().st_size: break
            time.sleep(.1)
        else: raise TimeoutError('Local proxy startup')
        url=json.loads(out.read_text(encoding='utf-8'))['mcp_url']
        asyncio.run(asyncio.wait_for(inspect(url),35))
    finally:
        if child.poll() is None:
            child.terminate()
            try: child.wait(timeout=5)
            except subprocess.TimeoutExpired:
                child.kill()
                child.wait()


def live(exe,folder,tunnel_id):
    if not re.fullmatch(r'tunnel_[A-Za-z0-9_-]{8,120}',tunnel_id):
        raise ValueError('Provide an existing private tunnel ID')
    flags=['--profile-dir',str(folder),'--profile','darkforge']
    # A fresh temporary profile prevents accidentally reusing a different target.
    subprocess.run([exe,'init',*flags,'--sample','sample_mcp_stdio_local',
                    '--tunnel-id',tunnel_id,'--mcp-command',command(),
                    '--health-listen-addr','127.0.0.1:8719'],check=True)
    env={k:v for k,v in os.environ.items() if k in (
        'PATH','HOME','USERPROFILE','SYSTEMROOT','SystemRoot','TEMP','TMP','TMPDIR',
        'LOCALAPPDATA','APPDATA','LANG','SSL_CERT_FILE','HTTPS_PROXY','NO_PROXY')}
    key=os.environ.get('CONTROL_PLANE_API_KEY')
    if not key:
        if not sys.stdin.isatty(): raise ValueError('A secure interactive terminal is required')
        with warnings.catch_warnings():
            warnings.simplefilter('error',getpass.GetPassWarning)
            key=getpass.getpass('Restricted Tunnels Read + Use key: ')
    if not key.strip(): raise ValueError('Missing tunnel key')
    env['CONTROL_PLANE_API_KEY']=key
    subprocess.run([exe,'doctor',*flags,'--explain'],env=env,timeout=60,check=True)
    subprocess.run([exe,'run',*flags],env=env,check=True)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode',choices=['test','run'])
    parser.add_argument('--client',default='tunnel-client')
    parser.add_argument('--tunnel-id',default='')
    args=parser.parse_args()
    exe=shutil.which(args.client)
    if not exe: parser.error('Install the official OpenAI tunnel-client first')
    if args.mode=='run' and not args.tunnel_id: parser.error('Missing --tunnel-id')
    with TemporaryDirectory(prefix='df8-') as d:
        proxy(exe,Path(d))
        if args.mode=='run': live(exe,Path(d),args.tunnel_id)


if __name__=='__main__':
    main()
