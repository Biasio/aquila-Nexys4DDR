#!/usr/bin/env python3
import os, sys, tty, termios

if len(sys.argv) < 3:
    print(f"Usage: {sys.argv[0]} <tty_device> <file.elf>", file=sys.stderr)
    sys.exit(1)

port, elf_path = sys.argv[1], sys.argv[2]
fd = os.open(port, os.O_RDWR | os.O_NOCTTY)
tty.setraw(fd)
attrs = termios.tcgetattr(fd)
attrs[4] = attrs[5] = termios.B115200
attrs[2] |= (termios.CLOCAL | termios.CREAD)
termios.tcsetattr(fd, termios.TCSANOW, attrs)
termios.tcflush(fd, termios.TCIOFLUSH)

with open(elf_path, "rb") as f:
    data = f.read()

os.write(fd, data)
sys.stdout.write(f"Sent {len(data)} bytes from {elf_path} to {port} (Ctrl+C to exit)...\r\n")
sys.stdout.flush()

try:
    while True:
        chunk = os.read(fd, 256)
        if chunk:
            sys.stdout.buffer.write(chunk)
            sys.stdout.buffer.flush()
except KeyboardInterrupt:
    pass
finally:
    os.close(fd)
