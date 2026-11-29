#!/usr/bin/env python3
import os
import pty
import select
import termios

pid, master = pty.fork()
if pid == 0:
    attrs = termios.tcgetattr(0)
    attrs[3] |= termios.ICANON
    attrs[3] &= ~termios.ECHO
    termios.tcsetattr(0, termios.TCSANOW, attrs)
    indices = (termios.VINTR, termios.VERASE, termios.VKILL, termios.VEOF)
    os.write(1, b"".join(attrs[6][index] for index in indices))
    results = (os.read(0, 1024), os.read(0, 1024), os.read(0, 1024))
    os.write(1, repr(results).encode() + b"\n")
    os._exit(0 if results == (b'ab\n', b'done\n', b'') else 1)
try:
    assert select.select([master], [], [], 4)[0]
    controls = os.read(master, 4)
    assert len(controls) == 4
    intr, erase, kill, eof = (controls[i:i+1] for i in range(4))
    os.write(master, b"abc" + erase + b"\nold" + kill + b"done\n" + eof)
    assert select.select([master], [], [], 4)[0]
    print("intr=%s erase=%s kill=%s eof=%s" % tuple(v.hex() for v in (intr, erase, kill, eof)))
    print(os.read(master, 8192).decode().strip())
    assert os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1]) == 0
finally:
    os.close(master)
