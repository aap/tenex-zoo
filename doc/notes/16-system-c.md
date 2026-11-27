# System C: BBN TENEX 1.34 on the emulated KA10

Task: bring up BBN TENEX 1.34.00 ("BBN-SYSTEM-C", the BBN-TENEX host of
1975, `tenex/134-tenex/`) on the simh KA10 with as few changes to BBN's
System C parameters as possible.  State 26 Nov 2026.  **E** = done and seen,
**I** = inference.

## Result

**All five stages done (E).**  The monitor, rebuilt from BBN's source on our
TENEX 1.29 (System A lite) with MACRO 53A and LOADER 55, boots on the KA10
with BBN pager, Telefile DC10 disk and DC10 scanner; refreshes a fresh disk
(`SYSLOD`); the mini-exec makes the bit table and runs DLUSER and the EXEC
from DECtape; SUMEX EXEC 1.51 (Lars's `build-tenex/install/system/exec.sav`)
runs unchanged; OPERATOR logs in on the CTY, GUEST on a DC10 line; BBN's 32
subsystems of 1972 are copied in; TECO, MACRO 47, LOADER, START, SSAVE, RUN
and DUMPER (to a 7-track magtape, read back on the host) work for an
unprivileged user.  After `HALT TENEX` the system comes up again with the
file system intact, either from DECtape (`SYSGO1`) or entirely from its own
disk with BBN's `RLRMON` bootstrap.  No emulator change was needed.

Herald: `BBN-TENEX 1.34.0, BBN-SYSTEM-C (KA10 EMULATOR) EXEC 1.51`.
Everything to rebuild and boot it: `fable-run/sysc/` (README there).

## 1. Parameter file PARAMS.K

`fable-run/sysc/PARAMS.K`, made by `src-edits/mkparams-k.py` from
`tenex/134-tenex/PARAMS.MAC` (= `<134-TENEX>PARAMS.C;55`).  Line numbers are
those of PARAMS.MAC.

| Line | System C | K | Why |
|---|---|---|---|
| 62 | | comment line naming the file | |
| 75 | `NSCNLN==:0` | `^D8` | the emulated DC10 has 8 lines (`kx10_dc.c` `DC10_LINES`); C had none (all its users came over the ARPANET) |
| 87 | `NDLS==:0` | `1` | include the scanner code |
| 89 | `OTYLNE==:0` | `CTYLIN` | "operator TTY, entry allowed even if disc gone": on C line 0 *was* the CTY (`CTYLIN==NSCNLN`); with a scanner it would be DC10 line 0 |
| 182 | `;DECDLS==:1` | `DECDLS==:1` | see 3.4: the emulated scanner is DEC's; `BBNDLS` (1.29's choice) needs a transmit flag the emulator does not have |
| 111-118 | `SSAN SSAWCP SA10BF SSATF SSADF SSATC SSADC` | commented out, `DC10F==:1` added | no SA-10 channel / 3330 in the emulator; Telefile DC10 at 700 with RP02-format packs instead (`DSKPAK.MAC:113-148`).  With `SSATF` gone MAGTAP uses the TM10 (`MAGTAP.MAC:102`) and PARAMS gives it `MTDCHN`/`MTACHN` (`:183-189`) |
| 152 | `JTRPSW==:2` | `1` | 2 = "hardware modified to dispatch JSYSes through page 600"; 1 = map the resident monitor per fork (`CONO PGR,7`, `SCHED.MAC:663`), which the emulated BBN pager has (`kx10_cpu.c` CONO 6/7, `exec_map`) |
| 302 | `IFDEF .DIRECTIVE,<.DIRECTIVE XSRCVN %V'S >` | commented out | toolchain: MACRO 53A knows `.DIRECTIVE` but not `XSRCVN` (findings/13) |

Kept as on System C (deliberately): `KAFLG BBNCLK` (BBNCLK is referenced
nowhere), **`RTICLK==:1`** (device RTI), `NJOBS 80`, `NNVTLN 70`, `SSPT
5000`, **`NDST 4750`** (19*5*50, "50 cylinders of 3330": now the pseudo-drum
on the Telefile packs, see 3.2; unchanged so the DX storage layout and
`RESMA0 = 65000` stay as on C), `DRMII0-2`, `NPACKS 5` (5 Telefile packs;
`NPPCKS 6` is used nowhere), `DTAN 3`, `MTAN 4`, `LPTN`/`LPTSPL` with no
physical printer (C's printer was on the other system), **`NETN 1`,
`LHOSTN 361`** (BBN-TENEX 241), `NSKT 200`, `NNTBFS`, `PLTN PTPN PTRN`,
`PIESLC 1`, `SYSNAM` = `BBN-SYSTEM-C`, channels (DSK 5, DLS 4, MTA 1/5,
DTA 2/5, IMP 5).

`SYSNAM` cannot carry the marker: it is also part of file names
(`BUGTABLE.BBN-SYSTEM-C`, `RLRMON.`, `LOADER-MAP.`, `DRUM-BAD-SPOTS.`,
`MONSYMS.`).  The marker " (KA10 EMULATOR)" is one edit in `SYSNAM.MAC`
(the herald string only).

## 2. Source edits and build

All edits: `fable-run/sysc/src-edits/mksrc-k.py` (exact-text replacements,
each must match once; originals untouched) and the same as
`src-edits/134-k.diff`.

| File | Edit | Why |
|---|---|---|
| `PROLOG.MAC:305` | `OPDEF UMOVE/UMOVEI/UMOVEM/UMOVES [100B8..103B8]` under `IFN KAFLG` | toolchain (findings/13, edit 2) |
| `STHDR.MAC` (new) | `UNIVERSAL STENEX`, `INTERF==1`, the same OPDEFs | header for `STENEX.MAC` (edit 3) |
| `STORAG.MAC:26-30` | `=:GRPFIL+n` -> `=:NRPLBG+n` | LOADER 55 cannot define by polish (edit 5) |
| `SCHED.MAC:515` | `SCDVE==.-1` -> `SCDVE==RESMA0-1` | same (edit 6) |
| `DRMDMY.MAC` (new) | dummy drum: 1978 `<134-TENEX>DRMDMY` + NDRMEW/DRMCFE/CHKDRM | missing from the tree (edit 4/7) |
| **`SYSINI.MAC:70,79-81`** | `SKIPE ACCIFG` before `CALL MAPBTF`; PIESLC line moved | **BBN's own fix of 14 Jan 76** (`PATCHES.GRIPES`, CALVIN, "SYSINI": "A bug in the SYSLOD code ... around EXECSI").  Without it a refresh dies at once: `BUGHLT 116734 FAILED TO GTJFN DSKBTTBL` (MAPBTF maps the bit table file before the mini-exec's INIT BIT TABLE has made it) (E) |
| `SYSNAM.MAC:19` | `,<\>` -> `,< (KA10 EMULATOR)\>` | the visible marker |

The load list `fable-run/sysc/build/lodk.cmd` is findings/13's `lod2.cmd`
with **`/-H` added before `EDDT`**: after `/1H` (for MFLIN MR MFLOUT DATIME)
LOADER 55 keeps forcing the high segment (`SETSEG`, `SEGFL`,
`build-tenex/install/sources/loader.mac:3196`), so EDDT landed at 451037 in
the swappable monitor and the image's 100 pointed there (findings/13's
`out3/cmon.sav` has the same defect: entry 451252).  With `/-H`, DDTX =
126300 (BBN's TENEX.SAV: 126674), and POSTLD reports **451 as the last page
of swappable code, the same as BBN's TENEX.SAV** (400-451).  Resident
65-157 (BBN 65-164), SWPCOR 160, top of symbol table 163654 (above MAXSYM,
POSTLD asks to remove the local symbols of 24 modules; answered Y).

Build (E, on `run.sh lite full` with PORTOFFSET=40): MACRO 53A, the 58
commands of ASSCL.CMD order, all `NO ERRORS DETECTED` (one `562 WORDS
WASTED IN DX STORAGE`, as with System C's own parameters); LOADER: no
undefined globals; POSTLD: `RES VARS & ASSUMED END = 444`, `SWP VARS & SWP
PAGE VARS = 3005`, `SWPMON & MDDT = 116740`.  About 5 + 3 + 1 minutes.

Images (`fable-run/sysc/monitor/`): `cmon.sav` (SSAVE, 108 pages),
`tenex.sav` = 20-157777 (resident, loaded by simh), `tenex.swp` =
400000-451777 (swappable, on the boot DECtape as `TENEX.SWP`).  Pitfall:
`dump -Ftenex` reads the SSAVE file the way the archive stores them (file
page 1 missing) and puts every page one page off when given the file as it
comes off a TENEX disk (with the hole); the first split had an empty page 0
and simh started at a 0.  `ssave2sav.py` first, then `dump -Fcsave`.

Not redone: a build with unmodified System C parameters against TENEX.SAV;
findings/13 did that (97 %/100 % of instruction runs); here only the layout
is compared (above).

## 3. The emulated hardware, as 1.34 sees it

### 3.1 Boot path (E)

As in 1.29 (findings/11): simh `load -c` of the resident image, `go 100`
(EDDT), `SYSLOD$G` (refresh) or `SYSGO1$G` (keep the disk).  1.34's GETSWM
(`SYSINI.MAC:310`) then gets the swappable monitor: with `GETSMF` (location
75) zero, from DECtape by TENDMP, which looks for `TENEX.SWP` on DTA0
(`TENDMP.10X`, 1973); and since this is a fresh start with a disk, it writes
the resident and swappable monitor to the reserved area of the disk (WRMON,
WRSWM) and sets GETSMF.  So after one DECtape start the system can boot from
the disk alone: `RLRMON.BBN-SYSTEM-C` (written by POSTLD, a 256-word save
file at 3000, entry 3174 = MNBOOT, `DSKPAK.MAC:1928-1998`) reads the
resident monitor back and jumps to EDDT; `SYSGO1$G` then reads the
swappable monitor from the disk too.  `run-c.sh diskboot` (E: boots, file
system there, MACRO/LOADER work).

With the RTI clock the time is known, so SPECJL (`SYSINI.MAC:276`) starts no
job on the CTY: type control-C.  No date question anywhere.  The emulated
RTI gives the host date minus 51 years: Wednesday 26 Nov 1975.

The mini-exec (`JOBINI.MAC`) is 1.29's: `I`(NIT BIT TABLE), `G`(ET FILE),
`S`(TART), `H`(ALT TENEX).  1.34's `HALT TENEX` stops the scheduler (sets
location 20) and returns to the `.` prompt; JOB0 logs `BUGCHK ... SCHED
HALTED` on line 0.  Then stop simh.

DBUGSW (76) is deposited as 1: a BUGHLT then halts the simulator at
`JRST 4,@BUGHLT` with the PC = bug address (`BUGSTRINGS.BBN-SYSTEM-C`
gives the text), and EDDT stays.  DBUGSW=2 makes SPECJB log the CTY job
in as SYSTEM (`JOBINI.MAC:212`) but also leaves ENTFLG off ("TENEX NOT
AVAILABLE") for the scanner lines.

### 3.2 Disk (E)

Telefile DC10 path of DSKPAK (`DC10F`, not `CD215F`): 203 cylinders, 20
surfaces, 18 sectors of 64 words = 45 pages per track; 5 packs = 1015
tracks.  The emulator's TF (8 drives, 5 attached) works with 1.34's
multi-drive driver as it does with 1.29's: no disk errors seen.
1.34 swaps on the disk by itself (DRUMP=0, DSKIS `DSKPAK.MAC:776`): the
"pseudo-drum" is a band of tracks in the middle of every pack (I, computed
from the source: DSKNST = 110 tracks for NDST 4750, 22 per pack, SWPTK 90 to
111), consecutive swap pages on consecutive packs; the directory index is
next to it on pack 0 (DIDSC0 = (SWPTK-1)*NSECTK); the monitor images (6
tracks) and a core-dump area (12) at the top of pack 4.  So no `mkdc10pl`
-style edit is needed.  DSKSTAT on a fresh install: 39274 pages left, 641
used.  `tenexfs` was not tried on these packs (1.34 disk format, 5 packs).

### 3.3 DRMDMY (E)

findings/13's stand-in works: DRMSEC 36, 131 bands, every swap address
lands in the swap tracks (no `SWAP ADDRESS IN FILES AREA`).

### 3.4 Terminals: DECDLS, not BBNDLS (E)

First build with `BBNDLS` (as 1.29's PARAMS.L): logins on DC10 lines
worked but output came at a few characters a minute.  1.34's BBN-scanner
code sends the next character only when DATAI has the transmitter flag
1000 (`TTYSRV.MAC:2801-2806`, `TRNE 1,DLSXMF`); 1.29's took "not receiver"
as transmit (`ttysrv.mac.85:1707-1710`).  `kx10_dc.c` is a DEC DC10: its
DATAI has only FLAG 400 (receive), so with BBNDLS output moved only when
the hung-line check (every 0.5 s, round robin) faked an interrupt.  1.34's
`DECDLS` code does exactly what 1.29 did (`TRNN 1,DLSRCF`) and with no DC10E
groups defined (`D10Gn`) ignores the modem lines: full speed, login, TECO,
MACRO, LOADER on line 1 (E).  Not an emulator bug: BBN's modified scanner
is simply a different device.

### 3.5 Other devices

* JTRPSW=1: SCDR maps the resident monitor (`CONO PGR,7`) for every fork
  with a JSYS dispatch page; everything ran with it (E).  JSYS trapping
  itself (JTRPON) not exercised.
* Magtape: TM10, 7-track as for 1.29; MINI-DUMPER `D` wrote a tape that
  host `cat36`/`mini-dumper -t` lists (E).  DUMPER then hangs at
  `[LPT: Busy-` printing its listing: LPT: is the spooled printer of C
  (LPTSPL, no LPTDVF); control-C gets out (E).  Not looked into.
* DECtape TD10: boot tape and COPY from DTA0/DTA1 (E).
* Network: NCP and IMPDV assembled in (NETN, LHOSTN 361); `set imp
  enabled bbn` with no IMP attached does no harm (E).  Not connected to an
  IMP: C needs IMP 49 host 3 (`run-c.sh net` writes `simh/net-c.do` for a
  UDP link like 1.29's, untried).  BBN's IMPDV patch of 20 Apr 76
  (PATCHES.GRIPES, IMPRC1+9: `MOVE 1,2`) is not applied.

## 4. Installation problems and fixes

| Problem (E) | Fix |
|---|---|
| refresh: BUGHLT FAILED TO GTJFN DSKBTTBL | BBN's SYSINI patch (section 2) |
| EXEC 1.51: `ENABLE`, `QUIT`, `LOGIN SYSTEM` refused before any user exists ("LOGIN PLEASE") | run DLUSER from the mini-exec (its job has all capabilities), as the 1972 manual says; then the EXEC; then LOGIN OPERATOR |
| after LOGIN: `JSYS ERROR ... 600117` (GJFX35); TECO from a non-wheel: `ILLEG INSTRUCTION TRAP IN EXEC` (GET: OPNX23 "directory access does not permit opening files") | 1.34 checks directory protection bit B1 ("open files", 20 in each field) at every OPENF (`DISC.MAC` DSKOPN, DIRCHK).  Lars's users list gives 777740 (others: B0 only); FILINI makes `<SYSTEM>` with IDRPRT 776000 (others: nothing).  The C user list (`mkmedia-c.sh`) uses 777760 and lists SYSTEM too |
| `COPY DTA1:MINCOP.SAV ...  ?`, also PALX | host tool bug: `tendmp` puts a program's core size minus one (6 bits) into the DECtape directory without clamping; MINCOP (127K) and PALX spilled into the extension, which became `SAW`.  1.29's DECTAP did not notice, 1.34's does.  Fixed in `install/tools/tendmp.c` (local commit `cab2b8b` on branch `fable/sysc`, `build/tendmp-core-field.patch`); `media/subsys*.dta` remade |
| JOB0: `BUGCHK ... (FAILED TO GTJFN/OPEN BUGTABLE FILE)` | it wants `<SYSTEM>BUGTABLE.BBN-SYSTEM-C;13400` (version = SVNUM); setup-c.do copies it with that version.  Then BUGCHKs print their text on line 0 (E) |
| EXEC 1.51: COPY and SSAVE print `[New file]` and wait for RETURN; typed-ahead text is answered `?` per character | the do-files confirm each one |
| simh do-files: `.GET FILE`, `.START` never matched | a match consumes the output before it (the `\n.` rule ate the dot); the mini-exec letter and its argument are sent together |

`CSYNO` (72) and `GFRKS` (166), which EXEC 1.51 contains, are
`REPEAT 0` in 1.34's PROLOG; not hit in what was tried.  EXEC 1.54 was not
built (not needed).  The EXEC's "error message file" is found once
`<SYSTEM>ERROR.MNEMONICS` (IMSSS) is installed.

## 5. Emulator

No change.  Everything above ran on `install/ka10-simh` at commit 01c6280e
(RTI device) unmodified: BBN pager with resident mapping (JTRPSW 1), TF,
DC10 (as DEC DC10), TD10, TM10, CTY, RTI.

## 6. How to run

`fable-run/sysc/README.md`.  In short, in a `fable-run` with the files of
`sysc/run/` and `boot-c/` = `sysc/monitor/`:
`./mkmedia-c.sh; PORTOFFSET=40 ./run-c.sh full` (fresh install, 8 min, ends
at `!` as OPERATOR), later `./run-c.sh restart` or `./run-c.sh diskboot`.

## 7. Open

* LPT: (spooled, no printer) blocks DUMPER's listing.
* No IMP for host 241 yet; the network side of 1.34 is untested.
* Every normal start logs `BUGCHK ... MAPGRP - FAILED TO GTJFN FOR
  PIE-SLICE-GROUP.DATA` on line 0: there is no `<SYSTEM>PIE-SLICE-GROUP.DATA`,
  so the pie-slice scheduler stays off (PIEFLG 0); harmless.
* No CHECKDISK, SYSJOB, AUTOJOBS, PIE-SLICE group file, MDDT: the release
  notes say those sources were in `[BBN]<SOURCES>`, which we do not have
  (the IMSSS tapes have later binaries: `imsss/files/system`).
* Two of BBN's 32 subsystems were only copied, not run, after the tendmp
  fix (MINCOP, PALX); of the others TECO, MACRO, LOADER, DUMPER, SYSTAT-like
  EXEC commands were exercised.
