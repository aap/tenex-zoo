#!/usr/bin/env python3
"""numtext.py IN.mac OUT.a5: put an SOS-numbered text file back into its
36-bit form.  The archive copy of brtp.mac shows each line number as five
digits and a TAB; on the system they were a word of five ASCII digits with
bit 35 set (which MACRO skips), the TAB the first character of the next word,
every numbered line starting at a word.  Unnumbered lines are packed as they
come.  Output: five octets a word (7+7+7+7+8 bits, bit 35 on top of the
fifth), as `put ... a5` takes."""
import re, sys
data = open(sys.argv[1], 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
words, cur = [], []          # cur: characters of the word being filled
def flush():
    global cur
    if cur:
        cur += [0] * (5 - len(cur))
        w = 0
        for c in cur: w = w << 7 | c
        words.append(w << 1)
        cur = []
def chars(b):
    global cur
    for c in b:
        cur.append(c)
        if len(cur) == 5: flush()
for line in data.split(b'\n')[:-1]:
    line += b'\n'
    m = re.match(rb'(\d{5})\t', line)
    if m:
        flush()
        w = 0
        for c in m.group(1): w = w << 7 | c
        words.append(w << 1 | 1)
        chars(line[5:])
    else:
        chars(line)
    if m: flush()            # the next numbered line starts a word
flush()
out = bytearray()
for w in words:
    out += bytes([(w >> 29) & 0x7f, (w >> 22) & 0x7f, (w >> 15) & 0x7f, (w >> 8) & 0x7f,
                  ((w >> 1) & 0x7f) | (w & 1) << 7])
open(sys.argv[2], 'wb').write(out)
