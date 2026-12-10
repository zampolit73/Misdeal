"""Run a native capture, stopping immediately on a script/runtime capture error.

Preserve output and original nonzero exit codes. No warning or failure filtering.
The outer CI timeout remains a separate hard bound.
"""
import os
import re
import signal
import subprocess
import sys

fatal = re.compile(r"SCRIPT ERROR|Parse Error|Parser Error|Failed to load script|Q03_MOTION_FAIL|Shader compilation failed")
p = subprocess.Popen(sys.argv[1:], stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                     text=True, encoding="utf-8", errors="replace", start_new_session=True)
try:
    for line in p.stdout:
        print(line, end="", flush=True)
        if fatal.search(line):
            print("Q03_CAPTURE_ABORT: fatal diagnostic, ending capture process group", flush=True)
            os.killpg(p.pid, signal.SIGTERM)
            try:
                p.wait(timeout=10)
            except subprocess.TimeoutExpired:
                os.killpg(p.pid, signal.SIGKILL)
                p.wait()
            sys.exit(1)
    sys.exit(p.wait())
finally:
    if p.poll() is None:
        os.killpg(p.pid, signal.SIGKILL)
        p.wait()
