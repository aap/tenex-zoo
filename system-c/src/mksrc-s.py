#!/usr/bin/env python3
"""mksrc-s.py SRC DST [K-EDITS-DIR]: the System C sources for the SA-10 build.
Runs ../../src-edits/mksrc-k.py (all source edits of the PARAMS.K build: UMOVE
OPDEFs, SCDVE, STORAG, BBN's SYSINI fix of 14 Jan 76, herald marker, DRMDMY,
STHDR, STEND, VERSIO.C), then adds PARAMS.S (mkparams-s.py), removes PARAMS.K,
and puts ", SA-10" into the herald marker."""
import sys, os, subprocess
src, dst = sys.argv[1], sys.argv[2]
here = os.path.dirname(os.path.abspath(__file__))
kdir = sys.argv[3] if len(sys.argv) > 3 else os.path.join(here, '..', '..', 'src-edits')
subprocess.check_call([sys.executable, os.path.join(kdir, 'mksrc-k.py'), src, dst])
os.remove(os.path.join(dst, 'PARAMS.K'))
subprocess.check_call([sys.executable, os.path.join(here, 'mkparams-s.py'),
                       os.path.join(src, 'PARAMS.MAC'), os.path.join(dst, 'PARAMS.S')])
# DEC MACRO 53A cannot put an external (ASSIGN-made storage symbols are
# RESVLC+n) into a BYTE field (E error, 32 in DSKPAK): BBN's own MACRO could.
# The data chain words of the per-drive channel programs are written as XWD
# instead: count in bits 0-11 (WCSZ 12, SA10BF), address in the right half.
D = [(b"\tBYTE (WCSZ)-6(ADSZ)DP'N'SEK\t\t; ARG TO SEEK\r\n",
      b"\tXWD <<-6>&7777>_6,DP'N'SEK\t; ARG TO SEEK (S: WAS BYTE (WCSZ)-6(ADSZ)DP'N'SEK)\r\n"),
     (b"\tBYTE (WCSZ)-1(ADSZ)DP'N'SEK+2\t; SECTOR NUMBER\r\n",
      b"\tXWD <<-1>&7777>_6,DP'N'SEK+2\t; SECTOR NUMBER (S: WAS BYTE)\r\n"),
     (b"\tBYTE (WCSZ)-5(ADSZ)DP'N'SEK\t\t; ARG TO SEARCH RECORD\r\n",
      b"\tXWD <<-5>&7777>_6,DP'N'SEK\t; ARG TO SEARCH RECORD (S: WAS BYTE)\r\n"),
     (b"\tBYTE (WCSZ)-^D24(ADSZ)DP'N'SEN\t; WHERE TO STORE SENSE BYTES\r\n",
      b"\tXWD <<-^D24>&7777>_6,DP'N'SEN\t; WHERE TO STORE SENSE BYTES (S: WAS BYTE)\r\n")]
p = os.path.join(dst, 'DSKPAK.MAC'); b = open(p, 'rb').read()
if b'IFN SA10BF,<\r\nWCSZ==^D12\r\n' not in b: sys.exit('mksrc-s: WCSZ not as expected')
for old, new in D:
    if b.count(old) != 1: sys.exit('mksrc-s: DSKPAK: %r found %d times' % (old[:40], b.count(old)))
    b = b.replace(old, new)
open(p, 'wb').write(b)
p = os.path.join(dst, 'SYSNAM.MAC'); b = open(p, 'rb').read()
old = b"< (KA10 EMULATOR)\\>)"; new = b"< (KA10 EMULATOR, SA-10)\\>)"
if b.count(old) != 1: sys.exit('mksrc-s: herald marker not found')
open(p, 'wb').write(b.replace(old, new))
print('mksrc-s: PARAMS.S written, herald marked SA-10')
