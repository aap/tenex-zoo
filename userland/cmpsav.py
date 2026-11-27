#!/usr/bin/env python3
"""cmpsav.py A B: compare two plain (IOWD-block) TENEX save files as core
images: the entry word, the words after it, and the core addresses whose
contents differ, as ranges.  Files are 36-bit words, five bytes per word."""
import sys

def words(name):
    b = open(name, 'rb').read()
    b += b'\0' * (-len(b) % 5)
    return [(b[i] & 0x7f) << 29 | (b[i+1] & 0x7f) << 22 | (b[i+2] & 0x7f) << 15 |
            (b[i+3] & 0x7f) << 8 | (b[i+4] & 0x7f) << 1 | (b[i+4] >> 7)
            for i in range(0, len(b), 5)]

def core(name):
    w, m, i = words(name), {}, 0
    while i < len(w):
        if w[i] >> 35 == 0:             # the entry word ends the blocks
            return m, w[i], w[i + 1:]
        n, a = (1 << 18) - (w[i] >> 18), (w[i] & 0o777777) + 1
        for k in range(n):
            m[a + k] = w[i + 1 + k]
        i += n + 1
    sys.exit('%s: not a plain save file' % name)

(ma, ea, ta), (mb, eb, tb) = core(sys.argv[1]), core(sys.argv[2])
print('entry word %012o %012o' % (ea, eb))
for t, n in ((ta, sys.argv[1]), (tb, sys.argv[2])):
    if t:
        print('%s: %d words after the entry word (%s)' % (n, len(t),
              'all zero' if not any(t) else 'not all zero'))
diff = [x for x in sorted(set(ma) | set(mb)) if ma.get(x, 0) != mb.get(x, 0)]
print('%d core words differ' % len(diff))
runs = []
for x in diff:
    if runs and x == runs[-1][1] + 1:
        runs[-1][1] = x
    else:
        runs.append([x, x])
for s, e in runs[:20]:
    print('  %06o-%06o (%d)  first: %012o  %012o' % (s, e, e - s + 1, ma.get(s, 0), mb.get(s, 0)))
sys.exit(1 if diff or ea != eb else 0)
