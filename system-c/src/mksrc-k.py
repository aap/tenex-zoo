#!/usr/bin/env python3
"""mksrc-k.py SRC DST: copy BBN's <134-TENEX> sources (tenex/134-tenex) to DST
with CR LF line ends, apply the System C / KA10-emulator edits below, and add
PARAMS.K (mkparams-k.py), VERSIO.C, DRMDMY.MAC, STHDR.MAC, STEND.MAC from this
directory.  Every edit replaces exact text that must occur exactly once."""
import sys, os, shutil, subprocess
src, dst = sys.argv[1], sys.argv[2]
here = os.path.dirname(os.path.abspath(__file__))
os.makedirs(dst, exist_ok=True)
SKIP = {'PARAMS.MAC', 'VERSIO.MAC', 'ERRMES.MAC', 'DRMDDC.MAC'}
def crlf(b): return b.replace(b'\r\n', b'\n').rstrip(b'\0').replace(b'\n', b'\r\n')
for f in sorted(os.listdir(src)):
    if not (f.endswith('.MAC') or f.endswith('.10X') or f in ('ASSCL.CMD', 'LOD10X.RUN')) or f in SKIP:
        continue
    open(os.path.join(dst, f), 'wb').write(crlf(open(os.path.join(src, f), 'rb').read()))
open(os.path.join(dst, 'VERSIO.C'), 'wb').write(crlf(open(os.path.join(src, 'VERSIO.MAC'), 'rb').read()))
subprocess.check_call([sys.executable, os.path.join(here, 'mkparams-k.py'), os.path.join(src, 'PARAMS.MAC'), os.path.join(dst, 'PARAMS.K')])
for f in ('DRMDMY.MAC', 'STHDR.MAC', 'STEND.MAC'):
    shutil.copy(os.path.join(here, f), os.path.join(dst, f))
E = {
 # 1 DEC MACRO 53A has no UMOVE family (BBN's MACRO had them as opcodes 100-103)
 'PROLOG.MAC': [(b'OPDEF RET [POPJ P,0]\r\nIFN KAFLG,<\r\n',
   b'OPDEF RET [POPJ P,0]\r\nIFN KAFLG,<\r\nIFNDEF UMOVE,<\t\t;NOT BUILT INTO DEC MACRO\r\nOPDEF UMOVE [100B8]\r\nOPDEF UMOVEI [101B8]\r\nOPDEF UMOVEM [102B8]\r\nOPDEF UMOVES [103B8]>\r\n', 1)],
 # 2 LOADER 55 cannot define symbols by polish (LINK-10 could)
 'SCHED.MAC': [(b'SCDVE==.-1\t\t;UPPER LIMIT FOR CORE CLEAR ON STARTUP\r\n',
   b'SCDVE==RESMA0-1\t\t;UPPER LIMIT FOR CORE CLEAR ON STARTUP\r\n\t\t\t;K: WAS .-1, = RESMA0-1 WHEN SCHED IS THE FIRST LOW-SEGMENT\r\n\t\t\t; CODE AT RESMA0; ABSOLUTE SO LOADER 55 NEED NOT DEFINE IT BY POLISH\r\n', 1)],
 'STORAG.MAC': [(b'=:GRPFIL+', b'=:NRPLBG+', 5)],
 # 3 BBN's own fix of 14 Jan 76 (PATCHES.GRIPES, CALVIN, "SYSINI"): on a refresh
 #   the bit table file does not exist yet, MAPBTF must not be called
 'SYSINI.MAC': [
  (b'\tCALL MAPBTF\t\t;INIT DSK BIT TABLE\r\n',
   b'IFN PIESLC,<SETZB 1,PIEFLG##>\t; ASSUME NO PIE-SLICE FOR NOW\r\n\tSKIPE ACCIFG\t\t; Doing refresh?\r\n\t CALL MAPBTF\t\t; NO, INIT DSK BIT TABLE\r\n', 1),
  (b'IFN PIESLC,<SETZB 1,PIEFLG##>\t; ASSUME NO PIE-SLICE FOR NOW\r\n\tSKIPN ACCIFG\t\t; SHOULD SPECIAL FILES EXIST?\r\n\t JRST EXEC1\t\t; NO, SKIP SOME THINGS\r\n',
   b'\tSKIPN ACCIFG\t\t; Need we go further?\r\n\t JRST EXEC1\t\t; No\r\n', 1)],
 # 4 a visible marker in the herald (SYSNAM itself is also used in file names)
 'SYSNAM.MAC': [(b"SYSNAM(<ASCIZ \\BBN-TENEX %S'.'%R'.'%E, >,<\\>)",
   b"SYSNAM(<ASCIZ \\BBN-TENEX %S'.'%R'.'%E, >,< (KA10 EMULATOR)\\>)", 1)],
}
for f, edits in E.items():
    p = os.path.join(dst, f); b = open(p, 'rb').read()
    for old, new, n in edits:
        if b.count(old) != n:
            sys.exit('mksrc-k: %s: %r found %d times, expected %d' % (f, old[:40], b.count(old), n))
        b = b.replace(old, new)
    open(p, 'wb').write(b)
print('mksrc-k: %d files in %s' % (len(os.listdir(dst)), dst))
