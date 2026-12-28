"""One-time Windows sign-in launcher for the loopback-only Misdeal dashboard."""
import os
from pathlib import Path
import subprocess
import sys
import webbrowser

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]


def sync():
    def git(*args):
        return subprocess.check_output(['git', *args],cwd=ROOT,timeout=180).decode().strip()
    if git('remote','get-url','origin').removesuffix('.git').lower() not in (
            'https://github.com/zampolit73/misdeal','git@github.com:zampolit73/misdeal',
            'ssh://git@github.com/zampolit73/misdeal'):
        raise SystemExit('Unexpected origin. No update.')
    if git('branch','--show-current')!='main' or git('status','--porcelain'):
        raise SystemExit('Need clean main. Keep local edits and sync manually.')
    git('fetch','--no-tags','origin','refs/heads/main')
    target=git('rev-parse','FETCH_HEAD')
    if git('branch','--show-current')!='main' or git('status','--porcelain'):
        raise SystemExit('Checkout changed. Stopped.')
    git('merge','--ff-only',target)
    if git('rev-parse','HEAD')!=target:
        raise SystemExit('Local commits ahead. Review manually.')
    print('Updated main',target)


def install(remove=False):
    if sys.platform!='win32':
        raise SystemExit('Windows only. Other platforms can run hybrid.py web directly.')
    python=Path(sys.executable).with_name('pythonw.exe')
    if not python.exists() and not remove:
        raise SystemExit('pythonw.exe is missing')
    script=r"""
$ErrorActionPreference='Stop'
$path=Join-Path ([Environment]::GetFolderPath('Startup')) 'Misdeal-DarkForge8.lnk'
$ws=New-Object -ComObject WScript.Shell
$s=$ws.CreateShortcut($path)
$argument='"'+$env:DF8_APP+'" web'
if ((Test-Path -LiteralPath $path) -and ($s.Arguments -ne $argument)) { throw 'Another installation owns this shortcut' }
if ($env:DF8_REMOVE -eq '1') {
  if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path }
} else {
  $s.TargetPath=$env:DF8_PY
  $s.Arguments=$argument
  $s.WorkingDirectory=$env:DF8_ROOT
  $s.Save()
  if (!(Test-Path -LiteralPath $path)) { throw 'Shortcut not created' }
}
"""
    subprocess.run(['powershell.exe','-NoProfile','-NonInteractive','-Command',script],
                   env=dict(os.environ,DF8_ROOT=str(ROOT),DF8_APP=str(HERE/'hybrid.py'),
                            DF8_PY=str(python),DF8_REMOVE=str(int(remove))),check=True)
    if remove:
        print('Startup shortcut removed. Existing processes left intact.')
        return
    import socket
    import time
    with socket.socket() as probe:
        probe.settimeout(1)
        if probe.connect_ex(('127.0.0.1',8718))==0:
            raise SystemExit('Startup installed. Port 8718 already occupied. No process replaced.')
    child=subprocess.Popen([python,str(HERE/'hybrid.py'),'web'],cwd=ROOT)
    for _ in range(40):
        time.sleep(.15)
        if child.poll() is not None:
            break
        with socket.socket() as probe:
            if probe.connect_ex(('127.0.0.1',8718))==0:
                webbrowser.open('http://127.0.0.1:8718')
                print('Studio installed for current user. Sign out to stop.')
                return
    raise SystemExit('Startup installed. Run hybrid.py web for diagnostics.')


if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action',choices=['install','remove','sync'])
    action=parser.parse_args().action
    if action=='sync':
        sync()
    else:
        install(action=='remove')
