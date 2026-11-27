#!/usr/bin/env python3
"""cmp36.py A B: compare two files of 36-bit words in the 5-bytes-per-word
form (TENEX files as DUMPER and tendmp write them).  Prints "identical", or
every word that differs (up to 40), with its core address when the files
are in the compressed save format of tenex.sav / tenex.swp (IOWD blocks)."""
import sys

def words(name):
    b = open(name, 'rb').read()
    b += b'\0' * (-len(b) % 5)
    return [(b[i] & 0x7f) << 29 | (b[i+1] & 0x7f) << 22 | (b[i+2] & 0x7f) << 15 |
            (b[i+3] & 0x7f) << 8 | (b[i+4] & 0x7f) << 1 | (b[i+4] >> 7)
            for i in range(0, len(b), 5)]

def csave_addresses(w):
    """file word index -> core address, or None if w is not a csave file"""
    addr, i = {}, 0
    while i < len(w):
        iowd = w[i]
        if iowd >> 35 == 0:             # the final word: the start instruction
            return addr if i == len(w) - 1 else None
        n = (1 << 18) - (iowd >> 18)
        a = (iowd & 0o777777) + 1
        for k in range(n):
            addr[i + 1 + k] = a + k
        i += n + 1
    return None

a, b = sys.argv[1], sys.argv[2]
wa, wb = words(a), words(b)
if wa == wb:
    print('identical (%d words)' % len(wa))
    sys.exit(0)
if len(wa) != len(wb):
    print('lengths differ: %d and %d words' % (len(wa), len(wb)))
m = csave_addresses(wa) if len(wa) == len(wb) else None
diff = [i for i in range(min(len(wa), len(wb))) if wa[i] != wb[i]]
print('%d words differ' % len(diff))
for i in diff[:40]:
    where = 'word %o' % i + (', address %06o' % m[i] if m and i in m else '')
    print('  %-28s %012o  %012o' % (where, wa[i], wb[i]))
sys.exit(1)
