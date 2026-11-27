#!/usr/bin/env python3
"""Convert a TENEX sharable save (SSAVE) file to a plain save file that
TENDMP and GET accept, keeping the entry vector as the final word.
Both files use the 5-bytes-per-word "ascii" format.
Usage: ssave2sav.py in out [address=word ...]   (octal; words to replace)
       ssave2sav.py -p in out                    (see below)

SSAVE layout: word 0 is 001000,,N; then N page map words, each
access+virtual page in the left half and file page in the right half (file
pages count from 0, the directory page; data starts at page 2); then the entry
vector word, length,,address."""
import sys

def rd(name):
    b = open(name, 'rb').read()
    return [(b[i] & 0x7f) << 29 | (b[i+1] & 0x7f) << 22 | (b[i+2] & 0x7f) << 15 |
            (b[i+3] & 0x7f) << 8 | (b[i+4] & 0x7f) << 1 | (b[i+4] >> 7)
            for i in range(0, len(b) - 4, 5)]

def wr(name, words):
    out = bytearray()
    for w in words:
        out += bytes([(w >> 29) & 0x7f, (w >> 22) & 0x7f, (w >> 15) & 0x7f,
                      (w >> 8) & 0x7f, ((w >> 1) & 0x7f) | ((w & 1) << 7)])
    open(name, 'wb').write(out)

if sys.argv[1] == '-p':
    # ssave2sav.py -p in out: keep the sharable format, only put back file
    # page 1 as a page of zeros where the archived copy lacks it, so the page
    # numbers in the map are right again when the file is copied to disk.
    w = rd(sys.argv[2])
    if w[0] >> 18 == 0o1000:
        n = w[0] & 0o777777
        if (len(w) + 511) // 512 == max(m & 0o777777 for m in w[1:1 + n]):
            w = w[:512] + [0] * 512 + w[512:]
    wr(sys.argv[3], w)
    sys.exit(0)
patches = {int(a, 8): int(v, 8) for a, v in (x.split('=') for x in sys.argv[3:])}
w = rd(sys.argv[1])
if w[0] >> 18 != 0o1000:
    sys.exit('%s: not a sharable save file' % sys.argv[1])
n = w[0] & 0o777777
# The map counts file pages from 0 (the directory page) and the data starts at
# file page 2.  Page 1 does not exist; some of the archived files have a page
# of zeros in its place and some have nothing, so find out which from the length.
skew = (len(w) + 511) // 512 - (max(m & 0o777777 for m in w[1:1 + n]) + 1)
out = []
for m in w[1:1 + n]:
    vpage, fpage = (m >> 18) & 0o777, m & 0o777777
    data = w[(fpage + skew) * 512:(fpage + skew) * 512 + 512]
    data += [0] * (512 - len(data))
    adr = vpage << 9
    for i in range(512):
        if adr + i in patches:
            data[i] = patches.pop(adr + i)
    if adr == 0:                       # locations 0-17 are the ACs; skip them
        data, adr = data[16:], 16
    out.append(((-len(data)) & 0o777777) << 18 | (adr - 1) & 0o777777)
    out += data
# The entry vector word goes out unchanged (length,,address).  A JRST there
# would mark a 10/50 style program, whose start address the EXEC takes from
# location 120, and these programs have none.
entvec = w[1 + n]
start = entvec & 0o777777
out.append(entvec)
if patches:
    sys.exit('%s: patch address not in the program: %s' % (sys.argv[1], ' '.join('%o' % a for a in patches)))
wr(sys.argv[2], out)
print('%s: %d pages, entry vector %o,,%o' % (sys.argv[2], n, entvec >> 18, start))
