#!/usr/bin/env python3
"""Undo the line-ending normalisation (LF, CR and CR LF all became CR LF) of
a 36-bit core-dump file (4 octets + an octet with the low 4 bits) holding a
TECO :EJ library.  Viterbi over the choices LF / CR / CR LF for each CR LF
of the file: the fifth octet of a word must be < 0x10; the library's text
is scored by a character bigram model of TECO sources; the words of the
q-vector (the library's name table) must point to string starts, as found
by a first pass (QV=1)."""
import sys, math, glob, os
import os
# a checkout of github.com/PDP-10/its (model text for the repair) and the EMACS 142 directory of the tenex collection
ITS = os.environ.get('ITS_REPO', 'its')
EMACS142 = os.environ.get('EMACS142', os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', '..', 'ext', 'tenex', 'other', 'emacs', '142'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from vit import model, toks, wordof
BEAM = int(os.environ.get('BEAM', '200'))

def run(b, lp, qv=None, hdr=None, two=False, pen35=3.0):
    """qv: (first word index, number of words, set of valid values);
    hdr: char index -> expected char (the string headers of a first pass)"""
    T = toks(b)
    if two: T = [o[:2] for o in T]
    hdr = hdr or {}
    states = {(0, b'', b''): (0.0, None)}
    hist = []
    for t, opts in enumerate(T):
        new = {}
        for (pos, part, prev), (cost, _) in states.items():
            for oi, o in enumerate(opts):
                p = part; c = cost; pv = prev; ok = True; ps = pos
                for byte in o:
                    p = p + bytes([byte])
                    if len(p) == 5:
                        if p[4] >= 16: ok = False; break
                        w = wordof(p); wi = ps // 5
                        if qv and qv[0] <= wi < qv[0] + qv[1]:
                            if wi > qv[0] and w not in qv[2]: c += 40
                            pv = b''
                        else:
                            for k in range(5):
                                ch = (w >> (29 - 7*k)) & 127
                                e = hdr.get(wi * 5 + k)
                                if e is not None and e != ch: c += 60
                                c += lp.cost(pv, ch); pv = (pv + bytes([ch]))[-4:]
                            if w & 1: c += pen35
                        p = b''
                    ps += 1
                if not ok: continue
                key = (ps, p, pv)
                if key not in new or new[key][0] > c:
                    new[key] = (c, ((pos, part, prev), oi))
        if not new: raise SystemExit('dead at token %d' % t)
        if len(new) > BEAM:
            new = dict(sorted(new.items(), key=lambda kv: kv[1][0])[:BEAM])
        hist.append({k: v[1] for k, v in new.items()})
        states = new
    fin = sorted((v[0], k) for k, v in states.items() if k[1] == b'' and k[0] % 2560 == 0)
    if not fin:
        fin = sorted((v[0], k) for k, v in states.items() if k[1] == b'')
    key = fin[0][1]
    choice = []
    for t in range(len(T) - 1, -1, -1):
        prevkey, oi = hist[t][key]
        choice.append(oi); key = prevkey
    choice.reverse()
    out = bytearray(); stat = [0, 0, 0]
    for opts, oi in zip(T, choice):
        out += opts[oi]
        if len(opts) > 1: stat[oi] += 1
    return bytes(out), stat

def chain(out):
    from fixcd import words
    w = words(out)
    s = bytes((x >> (29 - 7*k)) & 127 for x in w for k in range(5))
    L0 = s[1] | s[2] << 7 | s[3] << 14
    p = 4; starts = []
    while p < L0 and s[p] == 127:
        starts.append(p); p += s[p+1] | s[p+2] << 7 | s[p+3] << 14
    q = starts[1]; Lq = s[q+1] | s[q+2] << 7 | s[q+3] << 14
    return s, w, starts, p, L0, (q + 4) // 5, (Lq - 4) // 5

if __name__ == '__main__':
    srcs = glob.glob(ITS + '/src/emacs1/*') + glob.glob(ITS + '/src/emacs/*') + [EMACS142 + '/' + f for f in ('einit.', 'page.', 'wordab.', 'kbdmac.', 'intermacs.', 'datamedia.', 'conv.', 'emacs.odoc', 'teach-emacs.txt')]
    from ngram import NG
    lp = NG(srcs)
    b = open(sys.argv[1], 'rb').read()
    out, stat = run(b, lp, two=True)
    s, w, starts, end, L0, q0, qn = chain(out)
    hdr = {}
    for st in starts:
        for k in range(4): hdr[st + k] = s[st + k]
    for k in range(4): hdr[k] = s[k]
    # the q-vector's pointers are char addresses relative to 91 chars before the q-vector header... find offset
    from collections import Counter
    c = Counter(x - st for x in w[q0+1:q0+qn] for st in starts)
    off = c.most_common(1)[0][0]
    valid = set(st + off for st in starts)
    for it in range(2):
        out, stat = run(b, lp, (q0, qn, valid), hdr)
        s, w, starts, end, L0, q0, qn = chain(out)
        valid = set(st + off for st in starts)
    bad = [(i, oct(x)) for i, x in enumerate(w[q0+1:q0+qn], 1) if x not in valid]
    tail = s[end:L0]
    print('%s: %d -> %d octets (%.3f pages), LF/CRLF/CR %s, %d strings, chain to %d of %d (rest %s), q-vector %d words, offset %d, bad %d %s' % (
        os.path.basename(sys.argv[1]), len(b), len(out), len(out)/2560, stat, len(starts), end, L0,
        'zero' if not tail.strip(b'\0') else 'NONZERO', qn, off, len(bad), bad[:6]), file=sys.stderr)
    open(sys.argv[2], 'wb').write(out)
