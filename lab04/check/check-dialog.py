#!/usr/bin/env python3
import errno
import fcntl
import os
from pathlib import Path
import pty
import select
import signal
import struct
import subprocess
import tempfile
import termios
import time


def receive(master, expected, timeout=5):
    data = bytearray()
    end = time.monotonic() + timeout
    while time.monotonic() < end:
        ready, _, _ = select.select([master], [], [], max(0, end - time.monotonic()))
        if not ready:
            break
        try:
            chunk = os.read(master, 4096)
        except OSError as error:
            if error.errno == errno.EIO:
                break
            raise
        if not chunk:
            break
        data.extend(chunk)
        if expected in data:
            return
    raise RuntimeError(f"Dialog did not display {expected!r}")


def wait_for_exit(pid):
    deadline = time.monotonic() + 5
    while time.monotonic() < deadline:
        child, status = os.waitpid(pid, os.WNOHANG)
        if child:
            return os.waitstatus_to_exitcode(status)
        time.sleep(.05)
    raise TimeoutError("Dialog did not exit after Esc")


def main():
    script = Path("sources/rdsu-tasks-1.0.sh").resolve()
    with tempfile.TemporaryDirectory() as temporary:
        env = dict(os.environ, XDG_CONFIG_HOME=temporary, TMPDIR=temporary, TERM="linux")
        subprocess.run(["bash", script, "add", "Verify text with spaces"], env=env, check=True)
        pid, master = pty.fork()
        if pid == 0:
            fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 80, 0, 0))
            os.execvpe("bash", ["bash", str(script)], env)
        try:
            receive(master, b"Choose an operation")
            os.write(master, b"\x1b[B\x1b[B\n")
            receive(master, b"Choose a task")
            os.write(master, b"\n")
            receive(master, b"Choose an operation")
            os.write(master, b"\x1b")
            status = wait_for_exit(pid)
            assert status == 0, status
        finally:
            os.close(master)
            try:
                child, _ = os.waitpid(pid, os.WNOHANG)
            except ChildProcessError:
                pass
            else:
                if child == 0:
                    os.kill(pid, signal.SIGTERM)
                    os.waitpid(pid, 0)
        state = Path(temporary) / "rdsu-tasks/tasks.tsv"
        assert state.read_text() == "1\tVerify text with spaces\n"
        assert [p.name for p in Path(temporary).iterdir()] == ["rdsu-tasks"]
        print("Dialog selection persisted and temporary response was removed")


if __name__ == "__main__":
    main()
