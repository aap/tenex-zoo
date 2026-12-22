#!/usr/bin/env python3
"""cmpcore.py A B: compare two TENEX save files as core images, for checking
a rebuilt program against the binary it replaces.

Each file is a plain save file (IOWD blocks, then the entry word: SAVE,
TOPS-10 .SAV) or a sharable one (SSAVE: a directory `1000,,n`, entries
`access+process page,,file page`, then the pages).  A file is read as
evacuate format (what tools/stuffed fetches) or, with a name ending in
.a5 or in a TENEX version (.sav.3), five octets a word (ext/imsss,
build-tenex; the directories of some IMSSS SSAVE files name file pages
beyond the file's end -- such a file is not read right here).  Prints the entry, the address ranges that differ, and how
many words differ; exit status 0 when the images are the same.

Needs ARPANET_ZOO (lib/netbuild.py for the formats)."""
import os
import re
import sys

sys.path.insert(0, os.path.join(os.environ.get('ARPANET_ZOO', '.'), 'lib'))
from netbuild import read_wits, read_a5  # noqa: E402


def words(path):
    b = open(path, 'rb').read()
    if re.search(r'\.a5$|\.[a-z0-9]+\.\d+$', path):
        return read_a5(b)
    return read_wits(b)


def core(path):
    w = words(path)
    m = {}
    if w and w[0] >> 18 == 0o1000:                      # SSAVE
        n = w[0] & 0o777777
        entry = w[n + 1] if n + 1 < len(w) else None     # the entry vector word follows
        for x in w[1:n + 1]:
            if not x:
                continue
            ppage, fpage = (x >> 18) & 0o777, x & 0o777777
            base = fpage * 512
            for k in range(512):
                if base + k < len(w) and w[base + k]:
                    m[ppage * 512 + k] = w[base + k]
        return m, entry, 'SSAVE'
    i = 0
    while i < len(w):                                    # IOWD blocks
        if w[i] >> 35 == 0:
            return m, w[i], 'SAVE'
        n, a = (1 << 18) - (w[i] >> 18), (w[i] & 0o777777) + 1
        for k in range(n):
            if i + 1 + k < len(w) and w[i + 1 + k]:
                m[a + k] = w[i + 1 + k]
        i += n + 1
    return m, None, 'SAVE'


def ranges(addrs):
    out, s, p = [], None, None
    for a in sorted(addrs):
        if s is None:
            s = a
        elif a != p + 1:
            out.append((s, p))
            s = a
        p = a
    if s is not None:
        out.append((s, p))
    return out


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        return 2
    (ma, ea, ka), (mb, eb, kb) = core(sys.argv[1]), core(sys.argv[2])
    print('%s: %s, %d words not zero, entry %s' % (sys.argv[1], ka, len(ma), '%012o' % ea if ea is not None else '-'))
    print('%s: %s, %d words not zero, entry %s' % (sys.argv[2], kb, len(mb), '%012o' % eb if eb is not None else '-'))
    diff = [a for a in set(ma) | set(mb) if ma.get(a, 0) != mb.get(a, 0)]
    for s, e in ranges(diff)[:60]:
        print('  differ %06o-%06o (%d)' % (s, e, e - s + 1))
    print('%d words differ' % len(diff))
    return 0 if not diff else 1


if __name__ == '__main__':
    sys.exit(main())
