"""Disposable Windows x64 export. Never upload game bytes or change a developer checkout."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile

VERSION = '4.7.2-stable'
SUMS = {
    'win64.exe.zip': '83decd58fdf67b9d657958a1ae6bf1929c20785315a81effe245874cdc57acb709bf868e00778a96984338c1b29dafdb453c6847747694621c6ecf5da2259993',
    'export_templates.tpz': 'ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079',
}


def install(out, suffix, member):
    archive = out / suffix
    url = f'https://github.com/godotengine/godot/releases/download/{VERSION}/Godot_v{VERSION}_{suffix}'
    subprocess.run(['curl.exe', '-fsSL', '--retry', '3', '-o', archive, url], check=True)
    with archive.open('rb') as stream:
        if hashlib.file_digest(stream, 'sha512').hexdigest() != SUMS[suffix]:
            raise ValueError('Invalid Godot download: ' + suffix)
    with zipfile.ZipFile(archive) as z:
        z.extract(member, out)
    archive.unlink()
    return out / member


def check_pe(path):
    with path.open('rb') as f:
        if f.read(2) != b'MZ':
            raise ValueError('missing DOS header')
        f.seek(60)
        f.seek(struct.unpack('<I', f.read(4))[0])
        if f.read(6) != b'PE\0\0\x64\x86':
            raise ValueError('not a Windows x64 executable')


# Preserve known Windows editor shutdown diagnostics as an open issue.
# Never allow them during import, the packed media probe or the game itself.
EDITOR_EXIT = re.compile(
    r"ERROR: (?:[1-9]\d* RID allocations of type 'PN(?:13RendererDummy14TextureStorage12DummyTextureE|"
    r"18TextServerAdvanced(?:22ShapedTextDataAdvancedE|12FontAdvancedE))' were leaked at exit\.|"
    r"[1-9]\d* resources still in use at exit \(run with --verbose for details\)\.|"
    r"Pages in use exist at exit in PagedAllocator: N12VariantPools11BucketSmallE)")


def diagnostics(output, export):
    complete = False
    errors, shutdown = [], []
    for raw in output.splitlines():
        line = re.sub(r'\x1b\[[0-9;]*m', '', raw).strip()
        if re.fullmatch(r'RAW_EXPORT_COMPLETE [1-9]\d* [1-9]\d*', line):
            complete = True
        if export and complete and EDITOR_EXIT.fullmatch(line):
            shutdown.append(line)
        elif re.search('SCRIPT ERROR|Parse Error|Parser Error|Failed to load script|^ERROR:', line):
            errors.append(line)
    return errors, shutdown


def checked(argv, cwd, log, marker):
    print('Checking', log.name, flush=True)
    engine = log.with_suffix('.engine.log')
    argv[1:1] = ['--log-file', engine]
    with log.open('wb') as stream:
        p = subprocess.run(argv, cwd=cwd, timeout=600, stdout=stream, stderr=subprocess.STDOUT)
    errors = []
    output = ''
    for file in (log, engine):
        if not file.is_file():
            continue
        chunk = file.read_text(encoding='utf-8', errors='replace')
        output += chunk + chr(10)
        failed, shutdown = diagnostics(chunk, log.name == 'export.log')
        print('Leaks', [line[:140] for line in chunk.splitlines() if 'Resource still in use:' in line][:150])
        errors.extend(failed)
        for issue in shutdown:
            print('::warning::OPEN editor shutdown diagnostic — ' + issue)
    print(log.name, 'exit', p.returncode, 'marker', marker in output, flush=True)
    if p.returncode or marker not in output or errors:
        print('\n'.join(errors[-10:] + output.splitlines()[-12:]))
        raise RuntimeError(f'{log.name} failed, exit {p.returncode}, expected {marker}')


def main():
    root = Path.cwd()
    rev = subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip()
    if sys.platform != 'win32' or os.getenv('GITHUB_ACTIONS') != 'true' or rev != os.getenv('GITHUB_SHA'):
        raise SystemExit('Requires an isolated Windows Actions checkout of this commit')
    if subprocess.check_output(['git', 'status', '--porcelain']):
        raise SystemExit('Dirty checkout')
    ci = root / 'scripts/ci'
    with tempfile.TemporaryDirectory(dir=os.environ['RUNNER_TEMP']) as directory:
        tmp = Path(directory)
        editor = install(tmp, 'win64.exe.zip', f'Godot_v{VERSION}_win64.exe')
        template = install(tmp, 'export_templates.tpz', 'templates/windows_release_x86_64.exe')
        check_pe(template)
        manifest = tmp / 'manifest.json'
        subprocess.run([sys.executable, ci / 'raw_export_manifest.py', '--root', root,
                        '--profile', 'trimmed-travel-02', '--output', manifest], check=True)
        os.environ['MISDEAL_RAW_EXPORT_MANIFEST'] = manifest.as_posix()
        preset = root / 'export_presets.cfg'
        addon = root / 'addons/misdeal_raw_export_probe'
        project = root / 'project.godot'
        original = project.read_bytes()
        key = b'enabled=PackedStringArray("res://addons/gut/plugin.cfg")'
        if original.count(key) != 1 or preset.exists() or addon.exists():
            raise ValueError('Review existing export settings before proceeding')
        addon.mkdir()
        try:
            shutil.copyfile(ci / 'raw_export_plugin.gd.txt', addon / 'plugin.gd')
            (addon / 'plugin.cfg').write_text('[plugin]\nname="Internal raw copy"\ndescription="Windows check"\nauthor="Misdeal"\nversion="1"\nscript="plugin.gd"\n')
            project.write_bytes(original.replace(key, b'enabled=PackedStringArray("res://addons/misdeal_raw_export_probe/plugin.cfg")'))
            preset.write_text((ci / 'raw_export_presets_travel02.cfg').read_text().replace('[preset.0.options]', 'script_export_mode=0\n[preset.0.options]') +
                              f'\ncustom_template/release="{template.as_posix()}"\napplication/modify_resources=false\nbinary_format/embed_pck=false\n')
            output = tmp / 'build'
            output.mkdir()
            exe = output / 'Misdeal.exe'
            pack = exe.with_suffix('.pck')
            checked([editor, '--headless', '--import'], root, tmp/'import.log', 'Godot Engine')
            try:
                checked([editor, '--verbose', '--headless', '--export-release', 'RawCandidate', exe], root,
                        tmp/'export.log', 'RAW_EXPORT_COMPLETE ')
            except RuntimeError:
                print('DIAGNOSTIC ONLY, pending error')
                (tmp/'editor.failed').touch()
            check_pe(exe)
            with pack.open('rb') as stream:
                if pack.stat().st_size < 1024 or stream.read(4) != b'GDPC':
                    raise ValueError('Invalid pack')
            with pack.open('rb') as fp:
                fp.seek(32)
                fp.seek(struct.unpack('<Q', fp.read(8))[0])
                n = struct.unpack('<I', fp.read(4))[0]
                items = []
                for _ in range(n):
                    length, = struct.unpack('<I', fp.read(4))
                    assert 0 < length < 8192
                    items.append(fp.read(length).rstrip(b'\0').decode())
                    fp.read(36)
                print('INDEX', n, 'EXTRA', [p for p in items if any(v in p.lower() for v in ('gut/', 'addons/', '.ttf', '.otf', '.fnt', 'd369_', 'tests/', 'source_code','icon.svg','anonymouspro'))][:45])
            probe = tmp / 'probe.gd'
            shutil.copyfile(ci / 'raw_pack_probe.gd.txt', probe)
            count = len(json.loads(manifest.read_text(encoding='utf-8'))['files'])
            if not count:
                raise ValueError('Empty media manifest')
            checked([editor, '--headless', '--main-pack', pack, '--script', probe, '--', manifest],
                    output, tmp/'media.log', f'RAW_RUNTIME_RESULT {count} {count} 0')
            checked([exe, '--headless', '--quit-after', '60'], output, tmp/'boot.log', 'Godot Engine')
            if (tmp/'editor.failed').exists():
                raise RuntimeError("editor failed")
            with open(os.environ['GITHUB_STEP_SUMMARY'], 'a', encoding='utf-8') as summary:
                print(f'### Internal Windows x64 · {rev}\n\nHeadless boot passed. Verified {count} media files. Distribution disabled.\n', file=summary)
                for path in (exe, pack):
                    with path.open('rb') as stream:
                        digest = hashlib.file_digest(stream, 'sha256').hexdigest()
                    print(path.name, path.stat().st_size, digest)
                    print(f'- {path.name} · {path.stat().st_size} bytes · SHA256 `{digest}`', file=summary)
        finally:
            project.write_bytes(original)
            preset.unlink(missing_ok=True)
            shutil.rmtree(addon)


if __name__ == '__main__':
    main()
