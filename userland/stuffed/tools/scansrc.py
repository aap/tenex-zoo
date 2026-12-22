#!/usr/bin/env python3
"""Catalogue the program sources of the collections, for doc/userland-inventory.md.

    scansrc.py EXT_DIR > catalogue.tsv

EXT_DIR is tenex-zoo's ext/ (tenex, imsss, build-tenex).  For each source
file: collection path, language (from the extension, then the text), lines,
the TITLE, the first comment lines, the newest date found in the first 60
lines, the universals it SEARCHes, the JSYSes it names in instruction
position, and those of them that 1.34 does not have (impl134.txt: the
JSYS numbers of System C's dispatch table; names from STENEX.MAC of 1.34
and of the IMSSS/SUMEX STENEX, which name the 600-group).
"""
import os, re, sys, json

HERE = os.path.dirname(os.path.abspath(__file__))
ext = sys.argv[1]

impl = set(int(x, 8) for x in open(os.path.join(HERE, 'impl134.txt')).read().split())

def jsdefs(path):
    try:
        t = open(path, 'rb').read().decode('latin1')
    except OSError:
        return {}
    d = {}
    for m in re.finditer(r'DEFJS\s+(\w+)\s*,\s*([0-7]+)', t):
        d.setdefault(m.group(1), int(m.group(2), 8))
    for m in re.finditer(r'^\s*(\w+)\s*(?:=|_)\s*JSYS\s+([0-7]+)', t, re.M):
        d.setdefault(m.group(1), int(m.group(2), 8))
    return d

names = {}
for p in ('tenex/134-tenex/STENEX.MAC', 'imsss/files/subsys/stenex.mac.3',
          'imsss/files/exec/stenex.mac.1', 'tenex/cusps/stenex.mac',
          'imsss/files/subsys/stenex.fai.2'):
    for k, v in jsdefs(os.path.join(ext, p)).items():
        names.setdefault(k, v)

SRCEXT = {
    'mac': 'MACRO', '10x': 'MACRO', 'smx': 'MACRO', 'ims': 'MACRO', 'par': 'MACRO',
    'fai': 'FAIL', 'fa': 'FAIL', 'sai': 'SAIL', 'bli': 'BLISS', 'bcp': 'BCPL',
    'f4': 'FORTRAN', 'for': 'FORTRAN', 'mid': 'MIDAS', '_ej': 'EMACS-library',
    'lsp': 'LISP', 'lap': 'LISP-LAP', 'mli': 'MLISP', 'tecomacros': 'TECO-macros',
    'c10': 'MACRO', 'c20': 'MACRO', 'shr': 'binary', 'rel': 'binary', 'sav': 'binary',
}
SKIP = re.compile(r'\.(rel|sav|exe|unv|map|lst|log|hgh|low|shr|bin|jpeg|jpg|pdf|press|tap|dis|core|rud|vdh|crf)(\.|!|$)', re.I)

DATE = re.compile(r'(\d{1,2})[- ]?(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)[A-Z]*[- ,]*(\d{2,4})', re.I)
NUMDATE = re.compile(r'\b(\d{1,2})/(\d{1,2})/(\d{2})\b')

def text_of(path):
    b = open(path, 'rb').read()
    if not b:
        return None
    b = b.replace(b'\0', b'')
    hi = sum(1 for c in b[:4000] if c >= 0x80 or (c < 32 and c not in (9, 10, 12, 13)))
    if hi > len(b[:4000]) * 0.05:
        return None
    return b.decode('latin1').replace('\r', '')

def lang_of(name, t):
    base = re.sub(r'[.!;]\d+$', '', name.lower())
    base = re.sub(r'\.(\d+[a-z]?|old|new)$', '', base)
    e = base.rsplit('.', 1)[1] if '.' in base else ''
    l = SRCEXT.get(e)
    if l == 'MACRO' and t:
        # FAIL syntax in a .MAC name: _ assignments, =10 decimal
        if len(re.findall(r'^\s*[\w.%$]+\s*_', t, re.M)) > len(re.findall(r'^\s*[\w.%$]+\s*==?[^=]', t, re.M)):
            l = 'FAIL?'
    if l:
        return l
    if t is None:
        return None
    if re.search(r'^\s*TITLE\b', t[:6000], re.M | re.I):
        if re.search(r'^\s*[\w.%$]+\s*_', t[:20000], re.M) or re.search(r'=\s*\d+\.?\s', t[:0]):
            return 'FAIL'
        return 'MACRO/FAIL'
    if re.search(r'^\s*BEGIN\b', t[:3000], re.M | re.I) and re.search(r'REQUIRE|PROCEDURE|INTEGER', t[:20000], re.I):
        return 'SAIL'
    return None

def scan(path, rel):
    t = text_of(path)
    name = os.path.basename(path)
    l = lang_of(name, t)
    if l in (None, 'binary') or t is None:
        return None
    lines = t.count('\n')
    title = ''
    m = re.search(r'^\s*(?:TITLE|SUBTTL)\s+(.*)$', t, re.M | re.I)
    if m:
        title = m.group(1).strip()[:70]
    cm = []
    for line in t.split('\n')[:80]:
        s = line.strip()
        if s.startswith(';') or s.startswith('COMMENT') or s.startswith('!'):
            s = s.lstrip(';! ').strip()
            if len(s) > 8 and not re.fullmatch(r'[-=*;. ]+', s):
                cm.append(s[:100])
        if len(cm) >= 3:
            break
    head = '\n'.join(t.split('\n')[:80])
    dates = [m.group(0) for m in DATE.finditer(head)][:3] + [m.group(0) for m in NUMDATE.finditer(head)][:2]
    search = sorted(set(m.group(1).upper() for m in re.finditer(r'^\s*SEARCH\s+([\w,]+)', t, re.M | re.I)))
    req = sorted(set(m.group(1) for m in re.finditer(r'REQUIRE\s+"([^"]+)"', t, re.I)))[:8]
    used = {}
    for line in t.split('\n'):
        line = line.split(';')[0]
        m = re.match(r'^(?:[\w.%$]+::?)?\s+([A-Za-z][A-Za-z0-9]{2,5})\b', line)
        if m:
            n = m.group(1).upper()
            if n in names:
                used[n] = used.get(n, 0) + 1
    missing = sorted(n for n in used if names[n] not in impl)
    return dict(path=rel, lang=l, lines=lines, title=title, comment=' | '.join(cm),
                dates=', '.join(dates), search=','.join(search), require=','.join(req),
                njsys=len(used), notin134=','.join('%s(%o)' % (n, names[n]) for n in missing))

roots = ['tenex/cusps', 'tenex/deccusps', 'tenex/other', 'tenex/tv', 'tenex/bbd', 'tenex/bsys',
         'tenex/alto', 'tenex/pdp11', 'tenex/boot', 'tenex/151-exec', 'tenex/154-exec',
         'imsss/files/sources', 'imsss/files/exec', 'imsss/files/subsys', 'imsss/files/nor',
         'imsss/files/ron', 'imsss/files/system', 'build-tenex/install/sources']
rows = []
for r in roots:
    top = os.path.join(ext, r)
    for dp, dn, fn in os.walk(top):
        for f in sorted(fn):
            if SKIP.search(f):
                continue
            p = os.path.join(dp, f)
            row = scan(p, os.path.relpath(p, ext))
            if row:
                rows.append(row)
cols = ['path', 'lang', 'lines', 'title', 'dates', 'search', 'require', 'njsys', 'notin134', 'comment']
print('\t'.join(cols))
for row in rows:
    print('\t'.join(str(row[c]).replace('\t', ' ') for c in cols))
