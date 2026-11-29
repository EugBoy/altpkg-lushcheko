#!/usr/bin/env python3
import errno
import fcntl
import os
from pathlib import Path
import pty
import select
import struct
import sys
import termios
import time

program, sample, output = sys.argv[1:4]
terminal_type = sys.argv[4] if len(sys.argv) == 5 else "xterm"
output = Path(output)
output.mkdir(parents=True, exist_ok=True)
pid, master = pty.fork()
if pid == 0:
    fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 80, 0, 0))
    os.environ["TERM"] = terminal_type
    script = ('printf "%s\\n" "$TERM" > "$3/term.txt"; stty size >> "$3/term.txt"; '
              'stty -a > "$3/stty-before.txt"; "$1" "$2"; result=$?; '
              'stty -a > "$3/stty-after.txt"; exit "$result"')
    os.execl("/bin/bash", "bash", "-c", script, "test", program, sample, str(output))
capture = bytearray()
pending = [(b"Beginning of the sample file", b" "),
           (b"Example line 023", b" "), (b"Example line 046", b"q")]
deadline = time.monotonic() + 8
try:
    while time.monotonic() < deadline:
        if not select.select([master], [], [], 0.2)[0]:
            continue
        try:
            data = os.read(master, 8192)
        except OSError as exc:
            if exc.errno == errno.EIO:
                break
            raise
        if not data:
            break
        capture.extend(data)
        if pending and pending[0][0] in capture:
            _, key = pending.pop(0)
            os.write(master, key)
    else:
        os.kill(pid, 9)
finally:
    _, result = os.waitpid(pid, 0)
    os.close(master)
(output / "session.txt").write_bytes(capture)
status = os.waitstatus_to_exitcode(result)
(output / "terminal-status.txt").write_text(f"TERM={terminal_type} exit={status} pages={3-len(pending)}\n")
if terminal_type == "xterm":
    assert status == 0 and not pending and Path(sample).name.encode() in capture
    assert (output / "stty-before.txt").read_bytes() == (output / "stty-after.txt").read_bytes()
else:
    assert terminal_type == "unknown" and status != 0 and capture
