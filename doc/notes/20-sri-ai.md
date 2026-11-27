# SRI-AI: SRI-AIC TENEX 1.33.23 on the emulated KA10

Task: bring up SRI-AIC TENEX 1.33.23 (`tenex/133-tenex`, the SRI-AI host,
ARPANET host 66 = 102 octal = host 1 on IMP 2) on the simh KA10, the way BBN
TENEX 1.34 "System C" was brought up (findings/16, 18), changing SRI's
parameters as little as possible.  State 27 Nov 2026.  **E** = done and seen,
**I** = inference.  Sandbox `/var/tmp/tenex-pub/sysc` (PORTOFFSET 40), scratch
and logs in `/var/tmp/tenex-asri/`.  Everything to rebuild and boot it:
`fable-run/sri/` (README there).

## Result

**All six stages done (E).**  The monitor, assembled from SRI's sources with
DEC MACRO 53A and linked with LOADER 57 on System C, boots on the KA10 with
BBN pager, **RP10 with eight RP02 packs** (the first TENEX here on `kx10_dp.c`),
DC10 scanner, TM10, TD10 and BBN clock; refreshes the packs (`SYSLOD`), the
mini-exec makes the bit table and runs DLUSER and EXEC 1.51 from DECtape;
OPERATOR logs in on the CTY, GUEST on a DC10 line; System C's tape-free
userland (33 files) comes in by DUMPER from magtape; after `HALT TENEX` the
system comes up again with the file system intact, from DECtape (`SYSGO1`) or
from its own disk (`RLRMON`).  The NCP is assembled in (LHOSTN 102); with a
UDP link reserved and no IMP the system starts clean and NETSER waits in its
IMP-dead loop.  Smoke test (`test-sri.sh`, as GUEST): TECO, MACRO 53A, LOADER,
START/SSAVE, UDDT, FAIL, LINK-10, SOS, SRCCOM, RUNOFF, SNDMSG, READMAIL,
TELNET (host table), FTP, SYSJOB with NETSER and MAILER, EXEC 1.54, HALT: all pass.

Herald: `SRI-AIC Tenex 1.33.23, SRI-AI (KA10 EMULATOR) EXEC 1.51` (1.54 after
the userland is in).  One emulator fix (RP10 attach, section 6), latent: the
system also ran without it.

## 1. What the 1.33 tree needs

### Module list (E)

`assaic.cmd` (40 lines, CCL/COMPIL syntax for LINK-10, as 1.34's `ASSCL.CMD`):
`SYS:STENEX.REL`, `TENDMP.10X` (`/MACRO /NOLOCALS`), `PROLOG=PARAMS.AI+PROLOG`,
`%/SET:.LOW.:RESMA0/ VERSIO=VERSIO+SYSNAM`, `LDINIT`, `%/LOCALS/` SCHED PAGEM
PISRV SWPMON FORKS TTYSRV IMPDV `DSK=DSK+DSKPAK` `DRM=DRMBRY`
`FILEDE=PARAMS.AI+FILE` (the file-system universal FILEDEF and a REL module)
PSDOTY DEVICE DIRECT FREE FUTILI GTJFN IO JSYS LOOKUP DECTAP MAGTAP DISC FILINI
FILTTY HOSTS LINEPR PDP15 TV NETWRK NIL PTP PTR STRING, `%/SEGMENT:HIGH/
%/NOLOCALS/ MFLIN,MR,MFLOUT,DATIME`, `SYS:JOBDAT.REL`, `%/NOSYSLIB/
%/SEGMENT:LOW/ EDDT.10X`, `POSTLD`.  1.33 is still the SWPMON/JSYS monitor
(1.34 split them into SYSINI/JOBINI/…/FILEJS).

### The 1.34 copies (E)

The eleven 1.34 modules in the tree (acctjs devjs filejs jobini jobzro log2js
logjs monjs stenex storag sysini, findings/07) are **not named in assaic.cmd**:
1.33 has `jsys.mac` and `swpmon.mac` instead.  So the mixture does not matter,
with one exception: **STENEX**, which every module searches and whose REL is
loaded first.  The tree's `stenex.mac` is `<134-TENEX>STENEX.MAC;10` (29-Sep-75)
= `<SUBSYS>STENEX.MAC;55` of 16-Jun-75 (a month after SRI's last monitor edit)
plus two additions (error code GNJFX2, JSYS SETER 336).  Used as it is.  The
JSYS sets of 1.33 and 1.34 are nearly the same (findings/jsys.json: 1.34 adds
only SETER and implements CRJOB; SRI has PTY JSYSes 360-363 and its own 600-606,
630, 770), so the userland of System C is of the right vintage.

### Missing or inconsistent (E)

| What | Fix |
|---|---|
| link command file: `lod10x.ctl`/`.run` are unreadable | reconstructed `build/lodsri.cmd` from assaic.cmd and 1.34's `lodk.cmd`: `/-S /200O` STENEX TENDMP PROLOG `/73000O` (= `RESMA0==:73000`, `params.ai:330`) VERSIO LDINIT `/S` SCHED … STRING `/1H /-S` MFLIN MR MFLOUT DATIME JOBDAT `/W /-H` EDDT POSTLD `/U /G` |
| `DRM.REL=DRMBRY`: SRI's Bryant drum (device 170) | dummy drum `DRMDMY.MAC` = findings/16's 1.34 stand-in without CHKDRM (SRI's SWPMON has its own, `swpmon.mac:1933`) |
| PDP-15 and TV camera (`pdp15.mac`, `tv.mac`), and SWPMON, FILINI and the JSYS table call them unconditionally: `swpmon.mac:187,1007,1776,3621` (FIFBEG FIFERW BUGFIF FDBGSW FIFONL), `filini.mac:151` (TVINI), `prolog.mac:1115-1116` (JD TVPIC 600, FIFOP 601 under IFDEF SRIAIC) | `PDPDMY.MAC` (new, 30 lines): .TVPIC/.FIFOP = `JRST UJSYS`, TVINI/FIFBEG = `RET`, the four words as LS; loaded where PDP15 and TV were |
| **SRI's MAGTAP drives tape units on the PDP-15** (`magtap.mac:36-41`, Kremers 1974: FIFIO, FOPEN, MFIFOU) | BBN's TM10 driver `134-tenex/MAGTAP.MAC` (= `<133-TENEX>MAGTAP.MAC;70` of Dec 74 plus five 1975 edits), SEARCH line changed to `FILEDEF,STENEX,PROLOG`.  1.33's PISRV and SCHED still have the standard hooks (`pisrv.mac:133,247,807`, `sched.mac:1062` ECALL MTA) |
| **six tables nobody defines**: FKINTT FKINTW (`forks.mac:1523-1524`, the [ISI] IIT JSYS), SKDUSR (`forks.mac:410`, SKUSR JSYS), FKIFAV FKCAPT (`pagem.mac:2416,2465`), JOBACT (`swpmon.mac:2284`, GETAB) | added to SCHED as GS tables (section 2).  The tree's SCHED.MAC is exactly the one in SRI's own index `mon.crf` of 13-May-75 (page.line of every symbol agree), and there too these six occur only where used: SRI's sources of that day did not link as they are.  SRI's later SCHED (the AUGUST line, `135-tenex/sched.mac:250-251,261`) defines FKINTT, FKINTW, JOBACT |

`mdsk.mac`/`mdskpa.mac` are identical to `dsk.mac`/`dskpak.mac` (E, cmp).
`kisrv.mac`, `sa10d.mac`, `ssasrv.mac` (IMSSS), `settim.mac`, `newver.mac`,
`psdoty.mac.2` are not used.

## 2. Source edits and the parameter file

All edits: `fable-run/sri/src-edits/mksrc-sri.py` (exact-text replacements,
each must match as often as stated; originals untouched; writes the 48-file
build tree with CR LF) and the same as one diff, `src-edits/133-aik.diff`.

### PARAMS.AIK (from `params.ai`, `<133-TENEX>PARAMS.AI;25` 27-Mar-75 Lynch)

| params.ai | SRI | AIK | Why |
|---|---|---|---|
| 140 | | a comment line naming the file | |
| 155 | `NSCNLN==100` | `^D8` | emulated DC10: 8 lines (`kx10_dc.c` DC10_LINES; at most 32, and lines 32 up are its modem-control addresses).  CTY = TTY10, PTYs 11-17, NVTs 20-37 |
| 197, 198 | `TVN==1`, `FIFN==1` | commented out | no TV camera, no PDP-15 |
| 201-209 | `DSPN DACN ADCN UNIN NVAN POIN VIPN RAMN VTXN` | commented out | the devices on the PDP-15 |
| 251 | `DRMCHN==4` | commented out | no Bryant drum.  Without DRMCHN, DRUMP=0 (`pagem.mac:83-84`), DSKINI calls DRMINI (`dskpak.mac:1830`), and every swap address goes to the swap band in the middle of the packs (DSKIO→DSKIS, `dskpak.mac:833,864`): SRI's own "swapping from the middle of packs" (Untulis Nov 74), which BBN took into 1.34 |
| after 257 | | `IFDEF MTAN,< MTDCHN==1 / MTACHN==5>` | PI channels for the TM10, as BBN 1.34 `PARAMS.MAC:183-189`; data channel 1 (BLKI at 42) was the DAC's |

Kept as SRI had them: KAFLG, BBNCLK (BBN 1 ms clock), **RTICLK off** (so the
date is asked at every start), `NJOBS 60`, `NAUTO 6`, `NNVTLN 16`, `NPTY 7`,
**`OTYLNE 3`** (DC10 line 3 is SRI's privileged operator line, with the CTY),
`SSPT 7000`, **`NDST 11000`**, `MAXCOR 1000`, `RESMA0 73000`, `MAXSYM 176000`,
**`NPACKS 8`** (`NPPCKS 2` is used nowhere), `RP02F`, DECDLS (SRI had the
DEC scanner: the right one for `kx10_dc.c`, cf. findings/16 §3.4), `DTAN 10`
(8 DECtapes), `MTAN 2`, LPT (LP10 + spooler), PTP, PTR, **NETN, LHOSTN 102,
NSKT 80, NNTBFS 40000, IMPCHN 5**, PIESLC 1, JTRPSW 1, IDRDPW/IDRPRT, INIACT,
TMZONE 8 (PST), SYSNAM `SRI-AI`.

### Source edits

| File | Edit | Why |
|---|---|---|
| `PROLOG.MAC:280` | `OPDEF UMOVE/UMOVEI/UMOVEM/UMOVES [100B8..103B8]` under `IFN KAFLG` | DEC MACRO 53A lacks BBN's opcodes (findings/13 edit 2); STHDR.MAC the same for STENEX |
| `PROLOG.MAC:39`, `FILE.MAC:46` | after the UNIVERSAL line: `IFDEF .ORG,<SYN .ORG,ORG>`, `IFDEF .ASSIGN,<SYN .ASSIGN,ASSIGN>` | MACRO 53A knows ORG and ASSIGN only as `.ORG`/`.ASSIGN`: first build, every module `ORG UNASSIGNED, DEFINED AS IF EXTERNAL` (USE macro), thousands of errors.  BBN's own fix, 1.34 `PROLOG.MAC:375-378` ("FOR DEC MACRO V50 AND LATER", Clements); 1.33 needs it in both universals |
| `DSK.MAC:289` | `BUG (HLT,<ATTEMPT TO ASSIGN FILE PAGE IN PSEUDO-DRUM AREA>` + `)` | a source bug: MACRO 53A reads the macro arguments on to the next `)`, 1500 lines on in DSKPAK, and lost the rest of DSK and DSKPAK pages 1-26 (185 errors).  1.34 `DSK.MAC:287` has the `)` |
| `SCHED.MAC:230` | `MAXQ==:4`/`2` (IFE/IFN PIESLC) before `LS RUNLST` | two pass-1 V errors; BBN moved MAXQ up in 1.34 (`SCHED.MAC:55`) |
| `DSKPAK.MAC:2325-2326` | NCRSTK defined before `LS CRSTK,NCRSTK` | one V error; 1.34 `DSKPAK.MAC:26` |
| `SCHED.MAC:160` | `GS FKINTT,NFKS`, `FKINTW,NFKS`, `FKIFAV,NFKS`, `FKCAPT,NFKS`, `JOBACT,NJOBS`, `SKDUSR,NJOBS` | the six undefined tables (section 1).  Storage only: SCHED does not fire IIT timers (135's `sched.mac:3611`) or keep JOBACT, so JSYS 630 IIT is inert and the JOBACT GETAB table is zero |
| `SCHED.MAC:411` | `SCDVE==.-1` → `SCDVE==RESMA0-1` | LOADER cannot define a symbol by polish (as 1.34) |
| `SWPMON.MAC:222-225` | `=:GRPFIL+` → `=:NRPLBG+` (4×) | the same for BEGDAT CPUSED SSHARE GRPNM (JSYS uses GRPNM); GRPFIL is the first NGSP of the load (`swpmon.mac:217`) |
| `MAGTAP.MAC` (1.34) | `SEARCH STENEX,PROLOG` → `FILEDEF,STENEX,PROLOG` | 1.33 keeps the file-system definitions in FILEDEF (as SUMEX's MAGTAP of the same line) |
| `SYSNAM.MAC:16` | `,<\>` → `,< (KA10 EMULATOR)\>` | the visible marker |
| new | DRMDMY.MAC, PDPDMY.MAC, STHDR.MAC, STEND.MAC | above |

No `.DIRECTIVE XSRCVN` in 1.33 (that came with 1.34's PARAMS).

### A MACRO 53A quirk: `?MCRUVS UNIVERSAL VERSION SKEW` (E)

With FILEDE assembled in a MACRO run of its own (or as the first universal of
a run), every module that searched it and then used the TITLE macro stopped at
once with `?MCRUVS UNIVERSAL VERSION SKEW, REASSEMBLE UNIVERSAL FILEDE`.
Bisected with small files: a universal made from `PARAMS.AIK` plus nothing
(`TUD_PARAMS.AIK,TUD`) has the same fault when it is the first universal of
its MACRO run, the same file made second in a run is fine (`TUE`), and so was
FILEDE once a throw-away universal had been assembled before it; searching it
without using `.TITLE` (the IF1 `SYN TITLE,.TITLE` of PARAMS) never failed.
Cause not traced into MACRO (no MACRO 53 source in the archive).  Working
recipe: STENEX, TENDMP, PROLOG and FILEDE in one MACRO run, then the rest
(`build/asm.sh`).  A one-pass FILEDE (`PASS2`, as PROLOG has) also worked once
but not reliably; not used.

## 3. Build (E)

Build host: System C with its userland (`run-c2.sh full2`), as OPERATOR,
MACRO = `<SUBSYS>MACRO.SAV` (53A), LOADER = `<SUBSYS>LOADER.SAV` (57), PA1050
133.  Sources in by a DUMPER magtape (`mktape.sh`).

* MACRO: 43 assemblies (assaic.cmd order, universals first, PDPDMY for PDP15
  and TV), **all `NO ERRORS DETECTED`**, no `WORDS WASTED` message; ~6 min.
* LOADER 57 with `lodsri.cmd`: `/U` lists nothing; `/G` → `POSTLD 65+20K
  CORE, 581+356 WORDS FREE`, `EXIT.`  (Before PDPDMY and the SCHED tables:
  16 undefined globals.  With undefined globals LOADER 57 at `/G` also says
  `?CANNOT FIND FILE FORLIB`.)
* `SSAVE 0 677 CMON.SAV`, `START` (POSTLD): `LOADER MAP NOT RENAMED` (no map),
  **`447 IS LAST PAGE OF SWAPPABLE CODE`**, boundaries `RES VARS & ASSUMED END
  = 4604`, `SWP VARS & SWP PAGE VARS = 13266`, `SWP VARS & SWPMON = 10000`,
  `SWPMON & MDDT = 120544`, `JSB STRGE & JFN STRG = 3`, `AC BLOCKS & PSB STRGE
  = 2`; `TOP OF SYM TAB IS 174431` (MAXSYM 176000), `MONSYMS.SRI-AI;13323`,
  symbols of EDDT JOBDAT TENDMP DATIME POSTLD STRING removed (no questions in
  1.33), **`SWPCOR= 175`**; `SSAVE 0 677 CMON.SAV` again.  Entry 135304 (EDDT,
  in the low segment: the `/-H` of lodk.cmd works for LOADER 57 too).
* Out by `DUMPER` D to a 7-track tape (it then hangs at `[LPT: Busy-` as on
  C; ^C), `cat36`/`mini-dumper -x` on the host, `ssave2sav.py`, `dump`:
  `tenex.sav` 20-174777, `tenex.swp` 400000-447777.  Files in `fable-run/sri/monitor/`.

Pitfalls met: an EXEC 1.54 `^C` out of MACRO leaves the fork, and the next
MACRO could not write some RELs (`?MCRLRE(2) PROTECTION FAILURE DATIME.REL`):
`RESET` first.  `DELETE *.REL` deletes one version only; `*.REL;*` all.

No original SRI binary exists, so nothing to compare against.

## 4. The emulated hardware, as 1.33 sees it

### 4.1 Boot path (E)

As 1.34 (findings/16 §3.1): simh `load -c` of the resident image, `go 100`
(EDDT), `SYSLOD$G` or `SYSGO1$G`; GETSWM (`swpmon.mac:686`) fetches the
swappable monitor from DECtape by TENDMP (`TENEX.SWP` on DTA0) and writes both
monitors to the reserved tracks; `RLRMON.SRI-AI` (POSTLD, one page at 3000,
**entry 3200** = MNBOOT, `dskpak.mac:2041-2161`) boots from the disk
(`run-sri.sh diskboot`, E).  DBUGSW, DCHKSW, GETSMF at 76, 77, 75 as in 1.34.

No date clock: SPECJL (`swpmon.mac:648ff`) starts a job on the CTY by itself;
on a fresh disk that is the mini-exec (`NO EXEC`, `.`), later the EXEC, which
asks `ENTER DATE AND TIME AS MM/DD/YY HH:MM --` (EXEC 1.51 then prints
`PLEASE RECONFIRM: …` and takes it).  The do-files type today with the year 75.
SRI's mini-exec: `I`NIT BIT TABLE then **`ANY BADSPOTS? (Y OR N)`**
(`dsk.mac:427`, SRI) → `N`; `G`ET FILE asks `[Confirm]`; `H`ALT TENEX wants
`.` (or `,` for "and reload", SRI).  DLUSER ends with `INTERRUPT AT 455`
(harmless, back at `.`).

### 4.2 Disk: RP10 + RP02 (E)

`kx10_dp.c` with eight RP02 drives on DPA (controller 250) works with SRI's
DSKPAK as it is: at every start `DISK PACK STATUS:` lists units 0-7 ONLINE
and 10-17 NOT ONLINE (DRIVTB: logical pack n = drive n of controller 250,
`dskpak.mac:2533`; the second controller 254 is probed and absent: DPB is
disabled).  Refresh, bit table, installation, seven boots including one
after a simulator kill without HALT TENEX: no disk error, no BUGCHK from the
disk code.  Geometry (from `dskpak.mac:164-232`, I): 203 cylinders × 20
surfaces × 10 sectors of 128 words = 50 pages per track, 8 packs = 1624 tracks
(81200 pages).  Swap band NDST 11000 = 4608 pages → DSKNST 96 tracks, 12 in
the middle of every pack (SWPTK 95-106), consecutive swap pages on consecutive
packs; index next to it on pack 0 (DIDSC0); monitor images (6 tracks) and the
core-dump area (11 tracks) at the top of pack 7.  DSKSTAT after the full
install (E): `74864 PAGES LEFT, 686 USED` = 75550 pages of files area, which
is 81200 − 4800 − 17 × 50 as computed.  `tenexfs` was not tried on these packs.

### 4.3 DRMDMY (E)

Every swap address landed in the swap band (no `SWAP ADDRESS IN FILES AREA`
BUGHLT, `dskpak.mac:883`).  Job 0's DRMFRE/DRMIN0 checks ("DRUM SPACE LOW")
never fired.

### 4.4 Terminals (E)

DECDLS with the emulated DC10, 8 lines: GUEST logged in on line 1
(`telnet`/`nc` to 12348+40), SYSTAT, DIRECTORY, LOGOUT at full speed.  Line 0
is held by run-sri.sh; job 0 logs there (`line0-sri.log`).  On the CTY each
line end is followed by five rubouts (fill characters), harmless.

### 4.5 Other devices (E unless marked)

* TM10 with BBN's MAGTAP (substituted): DUMPER loads the 33-file userland
  tape in the install and dumped the build directory (1196 pages, 103 files)
  to a 7-track tape that the host tools read back.
* DECtape TD10: boot tape, DLUSER/EXEC/COPY from DTA0.
* LPT: SRI's physical LP10 plus spooler; DUMPER's listing still hangs at
  `[LPT: Busy-` (as on C; not looked into).
* BBN 1 ms clock: fine.  JTRPSW 1 (resident monitor mapped for trapped
  forks): nothing went wrong; JSYS trapping not exercised.
* Network: below.

## 5. Install, userland, test (E)

`run-sri.sh full` from empty packs, unattended, about 2 minutes: refresh,
bit table, DLUSER (users OPERATOR, GUEST, SYSTEM …, directory protection
777760 = SRI's own IDRPRT), EXEC 1.51 with the date, `setup-sri.do` (EXEC,
DLUSER, DUMPER, ERROR.MNEMONICS, `BUGTABLE.SRI-AI;13323` onto the disk), then
`subsys-sri.do`: DUMPER loads `media/subsys-sri.tap` — System C's tape-free
userland unchanged (`fable-run/sysc/userland/bin`: EXEC 1.54, PA1050 133,
SYSJOB, NETSER, TELNET, FTP, SNDMSG, READMAIL, MAILER, STENEX.UNV/REL, FAIL 12;
TECO, LOADER 57, CCL, RUNFIL, MACRO 50 from build-tenex; MACRO 53A, LINK-10,
UDDT, SDDT, IDDT, SRCCOM, RUNOFF, SOS, PIP, CREF, DELVER, COPYM, FILES from
IMSSS) — and a host table with SRI-AI, `RENAME`s EXEC 1.54 to
`<SYSTEM>EXEC.SAV;15400` and the host table to
`<SYSTEM>HOST-NAME/DESCRIPTOR-FILE.TXT`; ends at `!`.

`test-sri.sh` (boots with `restart`, everything as GUEST except READMAIL and
SYSJOB, halts): PASS TECO, MACRO (SEARCH STENEX from SYS:, /C), LOADER+START
(`HELLO FROM SRI-AI`), UDDT, FAIL, LINK10, SOS, SRCCOM, RUNOFF, SNDMSG,
TELNET+HOSTS (`connection.to ?` lists SRI-AI, SRI-AIC, BBN-TENEX …), FTP (`host
is disconnected`), READMAIL, SYSJOB+NETSER+MAILER (SYSJOB STATUS on line 0:
`0 NETSER IO WAIT AT 3736`, `1 MAILER IO WAIT AT 2214`), EXEC-1.54, HALT.
Final end-to-end run with the scripts as delivered (`run-sri.sh full`, HALT,
`test-sri.sh`): all 16 PASS.  Logs: `/var/tmp/tenex-asri/final-full.log`,
`final-test.out`, `final-test-console.log`, `final-test-line0.log`.  (The
first test runs failed on the script: EXEC 1.54's date prompt is not followed
by `PLEASE RECONFIRM`, the CTY pads line ends with rubouts, READMAIL below.)

Found on the way:

* **READMAIL** given a plain RETURN answers `? Need a date` (on C it printed
  the new mail); `D` and a date works.  Its default is the file's last-read or
  creation date by `GTFDB` (`cusps/readmail.mac:145-158`) on `MESSAGE.TXT;1`;
  the EXEC's `DIRECTORY ,EVERYTHING` shows both dates set.  Not traced (I: the
  GTJFN of `MESSAGE.TXT;1` or that GTFDB behaves differently in 1.33).
* Every start logs two BUGCHKs on the CTY (DBUGSW 1 prints `BUG AT` + ACs) and
  line 0: `430463 ACTINI: Failed to find UACHK.FILE` (no account-validation
  file `<SYSTEM>UACHK.FILE`) and `402054 MAPGRP - FAILED TO GTJFN FOR
  PIE-SLICE-GROUP.DATA` (as on C).  Harmless; `NO CHECKDSK`, `NO AUTOJOBS FILE`.
* Job 0 logs in as `USER SYSTEM, ACCT SYSJ` (SRI's pie-slice group INIGP).

## 6. Emulator

One change, on branch `fable/sri` of the sandbox's `install/ka10-simh`
(commit `660571dc`, not pushed; also `fable-run/sri/build/kx10-dp-attach.patch`):

* **`kx10_dp.c` dp_attach**: the controller number was taken as `dev_num &
  014`, which is 010 for DPA (250) and 014 for DPB (254).  Attaching a drive
  therefore set the unit's controller field to 2/3 (dp_svc then indexes
  `dp_devs[]`/`dp_df10[]` out of range until the next command rewrites it),
  set PI_ENABLE in `dp_df10[8]`/`[12]` (past the end of the two-element
  array) and raised the attention interrupt on device 260/264.  Now
  `(dev_num - DP_DEVNUM) >> 2` as in dp_devio, and the interrupt on 250/254.
  Found by reading the code before the first boot.  **Not observed to fail**:
  a `run-sri.sh install` with the old simulator also went through (the stray
  write landed somewhere harmless in this build, the first DATAO rewrites the
  unit's flags, and TENEX polls the drives at DSKINI).

Otherwise `install/ka10-simh` at 17e24546 as it was: BBN pager, RP10/RP02,
DC10, TM10, TD10, CTY, LPT, IMP.

## 7. Network: what to try later

The NCP and IMP driver are in (NETN, IMPDV at 550, IMPCHN 5, LHOSTN 102 =
host 66 = host 1 on IMP 2).  `run-sri.sh … net` writes `simh/net-sri.do`
(`set imp ncp`, `set imp nodhcp`, `attach -u imp 24052+O:localhost:24051+O`);
seen (E): the UDP socket is connected (`[::1]:24092 → [::1]:24091` at
PORTOFFSET 40), the system starts clean, NETSER sits in its IMP-dead wait
(PC 3736), TELNET/FTP report `host is disconnected`.  Nothing was connected.

To do (I): an IMP 2 for the H316 simulator (`imp.sh` runs IMP 5 for the 1.29
systems; IMP 5's host interfaces are hiN = host N-1, so SRI-AI is `hi2` of an
IMP with `set imp num=2`, `attach -u hi2 24051+O:localhost:24052+O`), and a
modem line between IMP 2 and IMP 5 (or SRI-AI on a free port of IMP 5 with
LHOSTN changed to 1xx5 octal — then it is not host 66 any more).  Host tables:
SRI-AI's `<SYSTEM>HOST-NAME/DESCRIPTOR-FILE.TXT` (made by mkmedia-sri.sh) has
`102,SRI-AI` (`SRI-AIC` nickname) and the BBN systems 361, 105, 205; System C's
file needs a line `102,SRI-AI,SERVER,USER,TENEX,NEW`; the 1.29 systems keep
their host names in the monitor (B's `file.brl` HSTNAM), so they would reach
it by number (TELNET `102`).  Then check: line 0 `NETWORK ON`/NETSER leaving
its wait, TELNET to SRI-AI from C (socket 1 old / 23 new TELNET), FTP, SNDMSG
`user@SRI-AI` and MAILER.  The SRI SETNT JSYS (603, "turn net on or off") and
the SRI-specific IMPDV edits are untested.

## 8. Open

* IIT (JSYS 630) is inert and JOBACT stays zero (storage only, section 2);
  SRI's scheduler code for them is in the 135-tenex line if wanted.
* READMAIL's default date (section 5); `<SYSTEM>UACHK.FILE` (account
  validation, ACTINI) not made; no CHECKDSK, no PIE-SLICE-GROUP.DATA, no
  AUTOJOBS (SRI's NAUTO 6 auto-start jobs unused).
* LPT: DUMPER's listing blocks.
* Not exercised: PTYs (SRI's 360-363 JSYSes), MDDT, `OTYLNE` line 3's
  privileges, DECtapes beyond DTA0, JSYS trapping, the network itself.
* DC10: 8 lines instead of SRI's 64 (the emulator has at most 32 and puts the
  modem control at 32 up).

## 9. How to run

`fable-run/sri/README.md`.  In short, in a `fable-run` with `sri/run/*` and
`sri/monitor` (as `boot-sri/`) and `sysc/userland/`, simulator with the fix:
`./mkmedia-sri.sh; PORTOFFSET=40 ./run-sri.sh full` (2 min, ends at `!` as
OPERATOR), later `./run-sri.sh restart` / `diskboot` (`net` to reserve the IMP
link), `PORTOFFSET=40 TMUXSOCK=x ./test-sri.sh` for the smoke test; shut down
with `QUIT`, `H`, `.`, Ctrl-\, `q`.
