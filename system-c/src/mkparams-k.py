#!/usr/bin/env python3
"""Make PARAMS.K (BBN System C on the simh KA10) from BBN's PARAMS.MAC
(= PARAMS.C of <134-TENEX>, 3 Dec 1975): usage mkparams-k.py PARAMS.MAC PARAMS.K
Each edit replaces one whole line of the original and must match exactly once.
Everything not listed here is BBN's System C as released."""
import sys
b = open(sys.argv[1], 'rb').read().rstrip(b'\0')
crlf = b'\r\n' in b
if not crlf:
    b = b.replace(b'\n', b'\r\n')
EDITS = [
 # header line, so the file says what it is
 (b';PARAMETERS FOR SYSTEM C',
  b';PARAMETERS FOR SYSTEM C\r\n;PARAMS.K: SYSTEM C ON THE SIMH KA10 (TELEFILE DISK, DC10 SCANNER, NO SA-10)'),
 # terminals: the emulated DC10 scanner, 8 lines (kx10_dc.c DC10_LINES), DEC standard (kx10_dc.c)
 (b'NSCNLN==:0\t\t; NUMBER OF LINES ON SCANNER',
  b'NSCNLN==:^D8\t\t; NUMBER OF LINES ON SCANNER (K: EMULATED DC10, 8 LINES)'),
 (b'NDLS==:0\t\t\t;ONE TO INCLUDE CODE FOR THE TTY LINE SCANNER',
  b'NDLS==:1\t\t\t;ONE TO INCLUDE CODE FOR THE TTY LINE SCANNER (K)'),
 (b'OTYLNE==:0\t\t; OPERATOR TTY (ENTRY ALLOWED EVEN IF DISC GONE)',
  b'OTYLNE==:CTYLIN\t\t; OPERATOR TTY (ENTRY ALLOWED EVEN IF DISC GONE) (K: CTY, AS 0 WAS ON C)'),
 (b' ;DECDLS==:1\t\t;FOR DEC STANDARD SCANNER',
  b' DECDLS==:1\t\t;FOR DEC STANDARD SCANNER (K: THE EMULATED DC10 IS DEC\'S, NO 1000 XMIT FLAG IN DATAI)'),
 # disk: Telefile DC10 with RP02-format packs instead of SA-10 + 3330
 (b'SSAN==:1\t\t\t; ON IF SA-10 SSA INCLUDED FOR DISK OR TAPE',
  b';SSAN==:1\t\t\t; ON IF SA-10 SSA INCLUDED FOR DISK OR TAPE (K: NO SA-10)\r\nDC10F==:1\t\t; K: TELEFILE DC10 DISK CONTROLLER (RP02-FORMAT PACKS)'),
 (b'SSAWCP==:^D11\t\t; RIGHTMOST BIT OF WC FIELD OF DATA POINTERS.',
  b';SSAWCP==:^D11\t\t; RIGHTMOST BIT OF WC FIELD OF DATA POINTERS.'),
 (b'SA10BF==:1\t\t; SMART PACKING MODES EXIST', b';SA10BF==:1\t\t; SMART PACKING MODES EXIST'),
 (b'SSATF==:1\t\t; SA-10 USED FOR TAPES', b';SSATF==:1\t\t; SA-10 USED FOR TAPES (K: TM10 INSTEAD)'),
 (b'SSADF==:1\t\t; SA-10 USED FOR DISKS', b';SSADF==:1\t\t; SA-10 USED FOR DISKS'),
 (b'SSATC==:1\t\t; SUBCHANNEL OF SSA WHICH CONTROLS TAPES', b';SSATC==:1\t\t; SUBCHANNEL OF SSA WHICH CONTROLS TAPES'),
 (b'SSADC==:0\t\t; SUBCHANNEL OF SSA WHICH CONTROLS DISKS', b';SSADC==:0\t\t; SUBCHANNEL OF SSA WHICH CONTROLS DISKS'),
 # JSYS trapping without the page-600 hardware modification
 (b'JTRPSW==:2\t\t;ASSEMBLY CONTROL FOR JSYS TRAPPING MECHANISM',
  b'JTRPSW==:1\t\t;ASSEMBLY CONTROL FOR JSYS TRAPPING MECHANISM (K: 1, NO HARDWARE MOD)'),
 # toolchain: DEC MACRO 53A does not know .DIRECTIVE XSRCVN (one A error per module)
 (b"IFDEF .DIRECTIVE,<.DIRECTIVE XSRCVN %V'S >\t;REMEMBER FILE VERSION",
  b";IFDEF .DIRECTIVE,<.DIRECTIVE XSRCVN %V'S >\t;REMEMBER FILE VERSION (K: NOT IN MACRO 53A)"),
]
for old, new in EDITS:
    if b.count(old + b'\r\n') != 1:
        sys.exit('mkparams-k: line not found exactly once: %r' % old)
    b = b.replace(old + b'\r\n', new + b'\r\n')
open(sys.argv[2], 'wb').write(b)
