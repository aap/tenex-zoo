#!/usr/bin/env python3
"""cmplars.py LARS OURS: compare a monitor file built here (tenex.sav or
tenex.swp, plain save files, five bytes per word) with Lars Brinkhoff's
(ext/build-tenex/install/boot), allowing for src/sumex.diff: the two words
at DDMP9+12, +13 (105617, 105620 in his image) are gone, so the code and
data after them (to the low segment break, 155443 in his) are two words
lower, and so is every address of that range in a word, in either half.
Prints the words that differ otherwise (old and new address, his word, ours),
and the non-zero words of OURS that nothing of his maps to."""
import sys

LO, HI, D = 0o105617, 0o155443, 2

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
            return m, w[i]
        n, a = (1 << 18) - (w[i] >> 18), (w[i] & 0o777777) + 1
        for k in range(n):
            m[a + k] = w[i + 1 + k]
        i += n + 1
    sys.exit('%s: not a plain save file' % name)

def val(x):                             # an address as a value in a word
    return x - D if LO + D <= x <= HI else x

def adr(a):                             # where a word of his is in ours
    return a - D if LO + D <= a < 0o400000 else a

def same(wa, wb):
    l, r = wa >> 18, wa & 0o777777
    return wb in (wa, val(l) << 18 | val(r), l << 18 | val(r), val(l) << 18 | r)

(ma, ea), (mb, eb) = core(sys.argv[1]), core(sys.argv[2])
print('entry word %012o %012o%s' % (ea, eb, '' if same(ea, eb) else ' (differs)'))
shifted, other = 0, []
for a in sorted(ma):
    if LO <= a < LO + D:
        continue
    wa, wb = ma[a], mb.get(adr(a), 0)
    if wa == wb:
        continue
    if same(wa, wb):
        shifted += 1
    else:
        other.append((a, adr(a), wa, wb))
mapped = {adr(a) for a in ma if not LO <= a < LO + D}
extra = sorted(b for b in mb if b not in mapped and mb[b])
print('%d words differ by the shift only; %d otherwise; %d words only in %s'
      % (shifted, len(other), len(extra), sys.argv[2]))
for a, b, wa, wb in other:
    print('  %06o -> %06o  %012o  %012o' % (a, b, wa, wb))
for b in extra:
    print('  only in %s: %06o  %012o' % (sys.argv[2], b, mb[b]))
