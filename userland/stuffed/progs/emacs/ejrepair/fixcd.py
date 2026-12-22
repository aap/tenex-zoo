#!/usr/bin/env python3
"""Undo an LF -> CR LF conversion of a 36-bit "core-dump" file (four octets
of the high 32 bits, then an octet with the low 4 bits): every CR LF in the
file is either an original CR LF or an expanded LF.  Choose, by dynamic
programming, so that every fifth octet is < 0x10.  Report ambiguity."""
import sys

def solve(b):
    n = len(b)
    # tokens: list of (bytes options); a CRLF has two options
    toks = []
    i = 0
    while i < n:
        if b[i] == 0x0d and i + 1 < n and b[i+1] == 0x0a:
            toks.append((b'\n', b'\r\n')); i += 2
        else:
            toks.append((bytes([b[i]]),)); i += 1
    def step(s, opt):
        for c in opt:
            if s == 4 and c >= 0x10: return None
            s = (s + 1) % 5
        return s
    T = len(toks)
    F = [set() for _ in range(T + 1)]
    F[0] = {0}
    for t, opts in enumerate(toks):
        for s in F[t]:
            for o in opts:
                r = step(s, o)
                if r is not None: F[t+1].add(r)
    B = [set() for _ in range(T + 1)]
    B[T] = {0} & F[T] if 0 in F[T] else set()
    if not B[T]:
        # allow a trailing partial word
        B[T] = set(F[T])
    for t in range(T - 1, -1, -1):
        for s in F[t]:
            for o in toks[t]:
                r = step(s, o)
                if r is not None and r in B[t+1]: B[t].add(s); break
    # walk: choose; count ambiguous decisions
    out = bytearray(); s = 0; amb = 0; ambpos = []
    for t, opts in enumerate(toks):
        ok = [o for o in opts if step(s, o) is not None and step(s, o) in B[t+1]]
        if not ok: raise SystemExit('no solution at token %d' % t)
        if len(ok) > 1: amb += 1; ambpos.append(len(out))
        o = ok[0]; out += o; s = step(s, o)
    return bytes(out), amb, ambpos, B[T]

def words(b):
    b = b + b'\0' * (-len(b) % 5)
    return [int.from_bytes(b[i:i+4], 'big') << 4 | (b[i+4] & 15) for i in range(0, len(b), 5)]

if __name__ == '__main__':
    b = open(sys.argv[1], 'rb').read()
    out, amb, ambpos, final = solve(b)
    print(sys.argv[1], 'in', len(b), 'out', len(out), 'words', len(out)/5, 'pages', len(out)/2560,
          'ambiguous', amb, 'final', final, ambpos[:20], file=sys.stderr)
    if len(sys.argv) > 2: open(sys.argv[2], 'wb').write(out)
