#!/usr/bin/env python3
from pathlib import Path
import signal
import subprocess

program = Path(__file__).resolve().parents[1] / 'sources/temp-probe.sh'
seen = set()
cases = [([], None, 0), (['error'], None, 4),
         (['wait'], signal.SIGINT, 130), (['wait'], signal.SIGTERM, 143)]
for args, signum, expected in cases:
    with subprocess.Popen([program, *args], stdout=subprocess.PIPE, text=True) as child:
        path = Path(child.stdout.readline().strip())
        mode = child.stdout.readline().strip()
        assert path not in seen and mode == '600'
        seen.add(path)
        if signum:
            assert path.is_file()
            child.send_signal(signum)
        assert child.wait(timeout=5) == expected and not path.exists()
        print(f'PASS mode={mode} exit={expected} file removed')
