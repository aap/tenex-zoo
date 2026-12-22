#!/usr/bin/env python3
"""A stand-in for EMACS's PURIFY library (absent from the collections):
compress an EMACS macro source file and write it as a TECO :EJ library in
the layout of the libraries of EMACS 133-142 on the tape (outer string,
the lookup macro, the sorted q-vector of name/value pairs, the macros, the
~Filename~, the ~DOC~ strings, ~DIRECTORY~ and ~INVERT~), as 36-bit words.

Compression as CONV describes it and as the tape's compiled libraries show:
the comments !*...! go, spaces and tabs go, _ becomes a space (^Q_ stays
_), empty lines go; documentation is the text between the !s after the
name.

    purify.py SOURCE OUT.a5          write the library (a5 words)
    purify.py --check SOURCE LIB.cd  compare with a library from the tape
"""
import re, sys

LOADER = (b'\r\n\x18[0\x19+8+FQ(\x19+4)[1\r\n0FO1\x1d0\x1bF"G+Q1\x1c\r\n\'W\x19+FQ(\x19)+4U1'
          b'\r\nFQ1"L0\x1c\'\r\n\x18,Q1:M(Q1+4(]1]0))\r\n  ')
INVERT = b'\x18[1<Q1-1U1Q1FP;>Q1\x1c\r\n'

def compress(code):
    out = bytearray(); i = 0; n = len(code)
    while i < n:
        c = code[i]
        if c == 0x11 and i + 1 < n:            # ^Q quotes the next character
            out += code[i:i+2]; i += 2; continue
        if code.startswith(b'!*', i):          # comment
            j = code.find(b'!', i + 2)
            i = j + 1 if j >= 0 else n; continue
        if c in (0x20, 0x09):
            i += 1; continue
        if c == 0x5f:                          # _ is a space
            out.append(0x20); i += 1; continue
        out.append(c); i += 1
    t = bytes(out)
    t = re.sub(rb'(\r\n)+', b'\r\n', t)
    return t.strip(b'\r\n')

def parse(src):
    """[(name, doc, body)], filename entry separately."""
    src = src.replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
    pages = re.split(rb'(?:^|(?<=\n))\x0c', src)
    macros = []
    for pg in pages:
        m = re.search(rb'!([^!\r\n]+):!', pg)
        if not m: continue
        name = m.group(1).replace(b'_', b' ')
        rest = pg[m.end():]
        d = re.match(rb'[ \t]*!(.*?)!', rest, re.S)
        doc = (d.group(1) if d else b'').replace(b'\x1e', b'!')   # ^^ stands for ! in documentation
        body = rest[d.end():] if d else rest
        macros.append((name, doc, body))
    return macros

def strings(macros):
    """the strings after the q-vector, in the tape's order, and the entries"""
    seq = []; entries = []
    fname = None
    for name, doc, body in macros:
        if name == b'~Filename~':
            fname = (name, doc, body.strip(b'\r\n \t')); continue
        seq.append((name, compress(body)))
    names = [n for n, _ in seq]
    if fname:
        seq.append((b'~Filename~', fname[2]))
        seq.append((b'~DOC~ ~Filename~', fname[1] + b'\r\n'))
    for name, doc, body in macros:
        if name == b'~Filename~': continue
        seq.append((b'~DOC~ ' + name, doc + b'\r\n'))
    seq.append((b'~DIRECTORY~', b''.join(n + b'\r\n' for n in names)))
    seq.append((b'~INVERT~', INVERT))
    return seq

def hdr(L):
    return bytes([0x7f, L & 127, (L >> 7) & 127, (L >> 14) & 127])

def build(seq):
    """the library as a character stream (5 chars a word)"""
    body = bytearray()
    # positions are relative to the q-vector header, which is at char 91
    qlen = 4 + 5 * (1 + 2 * len(seq))
    pos = 91 + qlen
    ptr = {}
    data = bytearray()
    for k, v in seq:
        ptr[k] = pos - 91; data += hdr(len(k) + 4) + k; pos += len(k) + 4
        ptr[(k,)] = pos - 91; data += hdr(len(v) + 4) + v; pos += len(v) + 4
    order = sorted((k for k, _ in seq), key=lambda x: x.upper())
    words = [2]
    for k in order:
        words += [ptr[k], ptr[(k,)]]
    total = 91 + qlen + len(data)
    total = (total + 5119) // 5120 * 5120
    head = hdr(total) + hdr(len(LOADER) + 4) + LOADER
    assert len(head) == 91, len(head)
    return head, hdr(qlen), words, bytes(data), total

def towords(head, qh, qwords, data, total):
    """char stream with the binary q-vector spliced in -> 36-bit words"""
    def chw(cs):
        cs = cs + b'\0' * (-len(cs) % 5)
        return [sum((cs[i + k] & 127) << (29 - 7 * k) for k in range(5)) for i in range(0, len(cs), 5)]
    w = chw(head + qh) + qwords + chw(data)
    w += [0] * (total // 5 - len(w))
    return w

if __name__ == '__main__':
    if sys.argv[1] == '--check':
        sys.path.insert(0, sys.argv[4] if len(sys.argv) > 4 else '.')
        from vit2 import chain
        seq = strings(parse(open(sys.argv[2], 'rb').read()))
        s, w, starts, end, L0, q0, qn = chain(open(sys.argv[3], 'rb').read())
        tape = []
        for st in starts[2:]:
            L = s[st+1] | s[st+2] << 7 | s[st+3] << 14
            tape.append(s[st+4:st+L])
        mine = [x for kv in seq for x in kv]
        print('strings: tape %d, ours %d' % (len(tape), len(mine)))
        bad = 0
        for i, (a, b) in enumerate(zip(tape, mine)):
            if a != b:
                bad += 1
                if bad <= 8: print('differs at', i, '\n  tape', a[:300], '\n  ours', b[:300])
        print('differing strings', bad)
    else:
        sys.path.insert(0, '/var/tmp/arpanet-zoo-stuffed-src/lib')
        seq = strings(parse(open(sys.argv[1], 'rb').read()))
        w = towords(*build(seq))
        a5 = bytearray()
        for x in w:
            a5 += bytes([(x >> 29) & 127, (x >> 22) & 127, (x >> 15) & 127, (x >> 8) & 127,
                         ((x >> 1) & 127) | ((x & 1) << 7)])
        open(sys.argv[2], 'wb').write(a5)
        print('%s: %d macros, %d words (%d pages)' % (sys.argv[2], len(seq), len(w), len(w) // 1024))
