#!/usr/bin/env python3
"""Make PARAMS.S (BBN System C with its ORIGINAL disks: SA-10 + 3330 packs, on the
simh KA10 with the SA-10 device) from BBN's PARAMS.MAC (= PARAMS.C of <134-TENEX>,
3 Dec 1975): usage mkparams-s.py PARAMS.MAC PARAMS.S
It is mkparams-k.py (PARAMS.K) without the disk edits: the SA-10 lines SSAN,
SSAWCP, SA10BF, SSADF, SSADC, SSATC stay as BBN had them (and NPACKS 5, NPPCKS 6,
NDST 19*5*50 were never changed).  Only SSATF is commented out: the magtapes stay
on the emulated TM10 (MAGTAP.MAC:102), so PARAMS gives MTDCHN/MTACHN as for K.
Each edit replaces one whole line of the original and must match exactly once."""
import sys
b = open(sys.argv[1], 'rb').read().rstrip(b'\0')
if b'\r\n' not in b:
    b = b.replace(b'\n', b'\r\n')
EDITS = [
 (b';PARAMETERS FOR SYSTEM C',
  b';PARAMETERS FOR SYSTEM C\r\n;PARAMS.S: SYSTEM C ON THE SIMH KA10 WITH ITS OWN SA-10 AND 3330 DISKS (DC10 SCANNER, TM10 TAPES)'),
 # terminals: the emulated DC10 scanner, 8 lines, DEC standard (as PARAMS.K)
 (b'NSCNLN==:0\t\t; NUMBER OF LINES ON SCANNER',
  b'NSCNLN==:^D8\t\t; NUMBER OF LINES ON SCANNER (S: EMULATED DC10, 8 LINES)'),
 (b'NDLS==:0\t\t\t;ONE TO INCLUDE CODE FOR THE TTY LINE SCANNER',
  b'NDLS==:1\t\t\t;ONE TO INCLUDE CODE FOR THE TTY LINE SCANNER (S)'),
 (b'OTYLNE==:0\t\t; OPERATOR TTY (ENTRY ALLOWED EVEN IF DISC GONE)',
  b'OTYLNE==:CTYLIN\t\t; OPERATOR TTY (ENTRY ALLOWED EVEN IF DISC GONE) (S: CTY, AS 0 WAS ON C)'),
 (b' ;DECDLS==:1\t\t;FOR DEC STANDARD SCANNER',
  b' DECDLS==:1\t\t;FOR DEC STANDARD SCANNER (S: THE EMULATED DC10 IS DEC\'S, NO 1000 XMIT FLAG IN DATAI)'),
 # tapes: TM10 instead of the STC drives on SA-10 channel 1
 (b'SSATF==:1\t\t; SA-10 USED FOR TAPES', b';SSATF==:1\t\t; SA-10 USED FOR TAPES (S: TM10 INSTEAD)'),
 # JSYS trapping without the page-600 hardware modification
 (b'JTRPSW==:2\t\t;ASSEMBLY CONTROL FOR JSYS TRAPPING MECHANISM',
  b'JTRPSW==:1\t\t;ASSEMBLY CONTROL FOR JSYS TRAPPING MECHANISM (S: 1, NO HARDWARE MOD)'),
 # toolchain: DEC MACRO 53A does not know .DIRECTIVE XSRCVN
 (b"IFDEF .DIRECTIVE,<.DIRECTIVE XSRCVN %V'S >\t;REMEMBER FILE VERSION",
  b";IFDEF .DIRECTIVE,<.DIRECTIVE XSRCVN %V'S >\t;REMEMBER FILE VERSION (S: NOT IN MACRO 53A)"),
]
for old, new in EDITS:
    if b.count(old + b'\r\n') != 1:
        sys.exit('mkparams-s: line not found exactly once: %r' % old)
    b = b.replace(old + b'\r\n', new + b'\r\n')
open(sys.argv[2], 'wb').write(b)
