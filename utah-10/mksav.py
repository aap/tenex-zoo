#!/usr/bin/env python3
"""mksav.py IN OUT START END: the part START..END-1 (octal) of the core image
in IN, a plain save file (IOWD blocks, then the start word), as a plain save
file OUT in one form only: each page that has a word other than zero, whole
(page 0 from 20, above the ACs), in ascending order, then IN's start word.
The resident and swappable monitor (tenex.sav, tenex.swp) are made so from
the plain save files of a build: the same core image gives the same file,
whichever TENEX's SAVE wrote it.  Files in the 5-bytes-per-word form.
UTAH-10, new file of 2026."""
import sys

def rd(name):
    b = open(name, 'rb').read()
    b += b'\0' * (-len(b) % 5)
    return [(b[i] & 0x7f) << 29 | (b[i+1] & 0x7f) << 22 | (b[i+2] & 0x7f) << 15 |
            (b[i+3] & 0x7f) << 8 | (b[i+4] & 0x7f) << 1 | (b[i+4] >> 7)
            for i in range(0, len(b), 5)]

def wr(name, words):
    out = bytearray()
    for w in words:
        out += bytes([(w >> 29) & 0x7f, (w >> 22) & 0x7f, (w >> 15) & 0x7f,
                      (w >> 8) & 0x7f, ((w >> 1) & 0x7f) | ((w & 1) << 7)])
    open(name, 'wb').write(out)

src, dst = sys.argv[1], sys.argv[2]
start, end = int(sys.argv[3], 8), int(sys.argv[4], 8)
w = rd(src)
mem, i = {}, 0
while i < len(w) and w[i] >> 35:
    n = (-(w[i] >> 18)) & 0o777777
    a = (w[i] & 0o777777) + 1
    for k in range(n):
        mem[a + k] = w[i + 1 + k]
    i += 1 + n
if i >= len(w):
    sys.exit('%s: no start word' % src)
entry = w[i]
out = []
for page in range(start >> 9, (end + 511) >> 9):
    lo, hi = max(page << 9, start, 0o20), min((page + 1) << 9, end)
    data = [mem.get(a, 0) for a in range(lo, hi)]
    if any(data):
        out.append(((-len(data)) & 0o777777) << 18 | (lo - 1))
        out += data
out.append(entry)
wr(dst, out)
