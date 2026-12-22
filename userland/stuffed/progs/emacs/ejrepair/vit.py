#!/usr/bin/env python3
"""Undo LF -> CR LF in a core-dump (4+4 bit) 36-bit file, choosing among the
alignments the one whose 7-bit text reads most like TECO code (a character
bigram model from TECO sources) with the fifth octet < 0x10."""
import sys, math, glob, os
import os
# a checkout of github.com/PDP-10/its (model text for the repair) and the EMACS 142 directory of the tenex collection
ITS = os.environ.get('ITS_REPO', 'its')
EMACS142 = os.environ.get('EMACS142', os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', '..', 'ext', 'tenex', 'other', 'emacs', '142'))
BEAM = int(os.environ.get("BEAM", "64"))
from collections import defaultdict

def model(paths):
    cnt = defaultdict(lambda: defaultdict(int)); tot = defaultdict(int)
    for p in paths:
        t = open(p, 'rb').read()
        t = bytes(c & 127 for c in t)
        for a, b in zip(t, t[1:]):
            cnt[a][b] += 1; tot[a] += 1
    lp = [[0.0]*128 for _ in range(128)]
    for a in range(128):
        for b in range(128):
            lp[a][b] = -math.log((cnt[a][b] + 0.01) / (tot[a] + 1.28))
    # after NUL (the end of a string header, or binary) the next character
    # starts a name or a string: score it as if it followed a space
    lp[0] = list(lp[32])
    return lp

def toks(b):
    out = []; i = 0; n = len(b)
    while i < n:
        if b[i] == 13 and i + 1 < n and b[i+1] == 10:
            out.append((b'\n', b'\r\n', b'\r')); i += 2
        else:
            out.append((b[i:i+1],)); i += 1
    return out

def wordof(bs):
    return int.from_bytes(bs[:4], 'big') << 4 | (bs[4] & 15)

def run(b, lp, pen35=3.0):
    T = toks(b)
    # state key: (partial bytes) -> (cost, prevchar, backpointer)
    # prevchar folded into key for exactness
    states = {(b'', 0): (0.0, None)}
    hist = []
    for t, opts in enumerate(T):
        new = {}
        for (part, prev), (cost, bp) in states.items():
            for oi, o in enumerate(opts):
                p = part; c = cost; pv = prev; ok = True
                for byte in o:
                    p = p + bytes([byte])
                    if len(p) == 5:
                        if p[4] >= 16: ok = False; break
                        w = wordof(p)
                        for k in range(5):
                            ch = (w >> (29 - 7*k)) & 127
                            c += lp[pv][ch]; pv = ch
                        if w & 1: c += pen35
                        p = b''
                if not ok: continue
                key = (p, pv)
                if key not in new or new[key][0] > c:
                    new[key] = (c, ((part, prev), oi))
        if not new: raise SystemExit('dead at token %d' % t)
        # prune
        if len(new) > BEAM:
            new = dict(sorted(new.items(), key=lambda kv: kv[1][0])[:BEAM])
        hist.append({k: v[1] for k, v in new.items()})
        states = new
    # pick a final state with empty partial
    fin = [(v[0], k) for k, v in states.items() if k[0] == b'']
    fin.sort(); key = fin[0][1]
    choice = []
    for t in range(len(T) - 1, -1, -1):
        prevkey, oi = hist[t][key]
        choice.append(oi); key = prevkey
    choice.reverse()
    out = bytearray(); kept = 0
    for opts, oi in zip(T, choice):
        out += opts[oi]; kept += (len(opts) > 1 and oi != 0)
    return bytes(out), kept

if __name__ == '__main__':
    srcs = glob.glob(ITS + '/src/emacs1/*') + [EMACS142 + '/einit.']
    lp = model(srcs)
    b = open(sys.argv[1], 'rb').read()
    out, kept = run(b, lp)
    print(sys.argv[1], len(b), '->', len(out), 'pages', len(out)/2560, 'kept CRLF', kept, file=sys.stderr)
    open(sys.argv[2], 'wb').write(out)
