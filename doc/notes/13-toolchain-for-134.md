# Building BBN TENEX 1.34 on our 1.29 system: the toolchain

Question: can the BBN 1.34.00 monitor (`tenex/134-tenex/`, release of Dec 1975)
be assembled and linked on our emulated BBN TENEX 1.29 ("System A lite"), and
what exactly does the build need?

Everything below marked **E** was done on a fresh `run.sh lite full` system in
the private test copy `/var/tmp/tenex-pub/check` (26 Nov 2026); **I** marks
inference.  Scratch files, scripts, logs and the patched sources are in
`/var/tmp/tenex-a134/` (`sim.sh` tmux helpers, `asm.sh` assembly loop,
`link.sh` LINK/LOADER driver, `build.log`, `link.log`, `patch/`).

## Verdict

**1.34 can be assembled and loaded on 1.29 with DEC MACRO 53A(1152) (IMSSS
`xmacro.sav.1`) and 1.29's own LOADER 55(64), plus seven small source edits
(below).  LINK-10, which BBN used, does not work on our KA10 1.29: the only
KA-runnable LINK in the archive (LINK 1A(104)) loses its place in the REL
files after a few large modules, and the later LINKs are KI10-only builds.**
No new JSYS and no newer PA1050 is needed: PA1050 87 serves MACRO 53A and
LOADER 55 as it is.

The result (all 58 modules of `ASSCL.CMD`, loaded, POSTLD run, `SSAVE 0 677
CMON.SAV`) has the same shape as BBN's `TENEX.SAV` (108 pages each; resident
65–157 vs 65–164, swappable 400–455 vs 400–451) and 97 % (resident) /
100 % (swappable) of BBN's 6-word instruction runs (left halves: opcode, AC,
index) occur in ours, at small offsets (E, comparison script in the session;
the right halves differ because the layout shifted).  It was built for
BBN's own System C configuration (SA-10/3330, no scanner, RTI clock), so it
is a toolchain proof, not a bootable monitor for the emulator; that needs
the parameter changes of the last section.

## 1. What the 1.34 tree asks for

### Build recipe (E)

* `ASSCL.CMD` (50 lines) is a **CCL/COMPIL command file**, not a MACRO
  command list: line 1 `/LINK %/NOINIT/ /MAP:MAP %/SYMSEG:L/ %/SET:.LOW.:200/
  SYS:STENEX.REL`, line 2 `/MACRO %/NOLOCALS/ %/CORE:80K/ DSK:TENDMP.10X`,
  line 3 `PROLOG.CRL=PARAMS.C+PROLOG/COMPILE`, line 4 `%/SET:.LOW.:RESMA0/
  VERSIO.CRL=VERSIO.C+SYSNAM`, then one module per line (`SCHED.CRL=SCHED` …,
  `DSK.CRL=DSK+DSKPAK` :20, `DRM.CRL=DRMDMY` :21, bare `FREE` `FUTILI`
  `GTJFN` `LOOKUP` `NIL` `STRING`, which make `.REL`, not `.CRL`), line 47
  `%/SEGMENT:HIGH/ %/NOLOCALS/ MFLIN,MR,MFLOUT,DATIME`, :48
  `SYS:JOBDAT.REL`, :49 `%/NOSYSLIB/ %/SEGMENT:LOW/ EDDT.10X`, :50
  `%/SEGMENT:DEFAULT/ POSTLD.CRL=POSTLD`.  `%/…/` passes a switch to LINK
  (CCL source `build-tenex/install/sources/ccl.mac:1512,1899`); `/LINK`
  selects LINK-10 as loader (CCL is built with `LINK10==1`,
  `ccl.mac:7`, "USE LINK10 (LOADER HAS PROBLEMS...SPR)").
* `LOD10X.RUN` (RUNFIL script, 25 lines): `REFUSE`, `DAY`, `USE`, `CCL`,
  `LOAD @ASSCL.CMD` (:5), `SSAVE 0 677 CMON.SAV` (:6), `START` (POSTLD, :10),
  `START` again (:14) with EDDT typing (`BUGADR(BUGHLT)8B`, `CHKADR(BUGCHK)7B`,
  `DCHKSW!0`, `DDTFSH/RET`, `HALTFX`, :15–20), `SSAVE 0 677 CMON.SAV` (:21),
  `LIST BUGSTRINGS.BBN-SYSTEM-C`.
* Inputs not in the tree: `SYS:STENEX.REL` (and `STENEX.UNV`) and
  `SYS:JOBDAT.REL`.  `STENEX.MAC` has no `UNIVERSAL`/`END` line of its own;
  it is assembled with a header typed in, as in Lars's
  `build-tenex/install/monitor/stenex.run;2` (`STENEX.REL_TTY:,DSK:STENEX.MAC,TTY:`
  with `UNIVERSAL STENEX`, `INTERF==1` …, `END`).  `INTERF==1` makes the
  error codes `INTERN` (`STENEX.MAC:47-48,282`), which is why STENEX.REL is
  the first file loaded.
* `PARAMS.C` and `VERSIO.C` are the tree's `PARAMS.MAC` / `VERSIO.MAC`
  (header `;<135-TENEX>PARAMS.C;55`, `PARAMS.MAC:1`).  `DRMDMY.MAC` is
  missing (confirmed, E: no `DRMDMY*` in 134-tenex).
* Module list (58 assembly steps): PROLOG(universal) TENDMP VERSIO+SYSNAM
  LDINIT STORAG SCHED PAGEM PISRV JOBINI JOBZRO SYSINI MONJS LOG2JS FORKS
  SIGNAL TTYSRV TNET(=TNTDMY) IMPDV DSK(+DSKPAK) DRM(=DRMDMY) DEVICE DIRECT
  FREE FUTILI GTJFN IO ACCTJS DEVJS FILEJS LOGJS LOOKUP SSASRV DECTAP DISC
  FILINI FILTTY HOSTS LINEPR MAGTAP NETWRK NIL PLOTTE PTP PTR STRING MFLIN MR
  MFLOUT DATIME EDDT(.10X) POSTLD; plus STENEX.  Not used: `DRMDDC.MAC`
  (RES-10/DDC drum driver from another site: its externals DDERLL, DDERST,
  DDERWD, DRMEUT, DDERTP, DDERBP, DSKNOV, DSKOP3, DRPI are defined nowhere in
  the tree, `DRMDDC.MAC:17-24`), `pup*.mac`, `ERRMES.MAC`.

### Assembler features the sources rely on (E unless marked)

| Feature | Where | MACRO 47 (1.29) | DEC MACRO 50(334)/53A |
|---|---|---|---|
| `UNIVERSAL PROLOG`, searched by separate assemblies (`SEARCH PROLOG`, `SEARCH STENEX,PROLOG` in every module) | `PROLOG.MAC:52`; e.g. `SCHED.MAC:156`, `LOOKUP.MAC:13` | universals in core only, one run (SESSION-STATE) | written to disk as `.UNV`, found by later runs (E: T1 searched STENEX.UNV) |
| `TITLE` and `END` redefined as macros (`SYN TITLE,.TITLE`, `SYN END,.END`; `.END ZZZ` from inside `DEFINE END`) | `PARAMS.MAC:285-316` | crashes on END from a macro (SESSION-STATE) | works |
| `.DIRECTIVE XSRCVN %V'S` (source-version symbol) under `IFDEF .DIRECTIVE` | `PARAMS.MAC:302`; announced `TENEX.CHANGES:97-101` (Clements, 25 Apr 75) | – | both know `.DIRECTIVE` but not `XSRCVN`: one `A` error per module (E). BBN's own MACRO had it; it is not in the archive. `%V…` is used nowhere else (E, grep) |
| `UMOVE/UMOVEI/UMOVEM/UMOVES` as opcodes 100–103 on KA (no OPDEF for KA in PROLOG, only macros for KI) | `PROLOG.MAC:305-323`; used `PAGEM.MAC:869,2876`, MFLIN, MFLOUT, DATIME | BBN-added (`tenex/cusps/macro.10x:6808-6811`) | TENEX MACRO 50 has them (`build-tenex/install/sources/macro.mac:9136-9139`); DEC 53A does not → `U` errors (E) |
| `SUPPRESS`, `PURGE`, `==:`/`=:` globals, `##`, `::`, `PRINTX` | PARAMS, PROLOG, STORAG | ? | fine |
| `=:` symbols defined relative to an ASSIGNed symbol, `INTERN X` with `X==.-1` at a negative relocatable value → REL polish block with symbol-store operator | `STORAG.MAC:26-30` (`BEGDAT=:GRPFIL+1` …), `SCHED.MAC:515` (`SCDVE==.-1`) | – | emitted as polish; needs LINK (LOADER 55 leaves them undefined, E) |
| ASSIGN pseudo-op (LS/GS/NGS/NGSP storage), REL block type 100 | `PROLOG.MAC:329-351` | as 1.29 | fine, LOADER 55 and LINK 1A both take it |
| Comments naming MACRO 50 | `PROLOG.MAC` edit 133 (24-Jan-75, Clements) "PREPARE FOR MACRO V50"; `DSKPAK.MAC` edit 6 (14-Mar-75) "TO AVOID V ERR IN MACRO 50" | | |

No `.UNV` other than PROLOG/STENEX, no `.PSECT`, no `.ORG`, no `.REQUIRE`.
No MACRO or LINK version number is named in a command file; the only version
statements are the comments above, and that CCL calls LINK-10.

## 2. Candidate binaries (E)

JSYS = distinct `104000,,n` words outside symbol tables (method of findings/09);
"in 1.29" = all in System A's list.  All save files below were brought in by
7-track magtape (`mktape.sh`, DUMPER); SSAVE files were first converted to
plain saves with `ssave2sav.py` (memory images compared equal).

| Binary | Version (JBVER) | Format | JSYS | In 1.29? | On 1.29 KA10 |
|---|---|---|---|---|---|
| `build-tenex/install/subsys/macro.sav` | MACRO 50(334)-1, TENEX build (Lars, from `sources/macro.mac`) | IOWD | 34 40 56 170 (some data) | yes | runs, writes `.UNV`; **crashed** `? ILLEGAL INSTRUCTION 0 AT USER 26755` on PAGEM (after SCHED in the same run; not isolated further) |
| `imsss/files/subsys/macro.sav.2` (= `exec/macro.sav.1`, `mon/macro.sav.2`) | MACRO 50(334), IMSSS build | SSAVE | 50 56 170 | yes | not tried (I: same source as above) |
| `imsss/files/subsys/xmacro.sav.1` | **MACRO 53A(1152)** DEC, "MACRO %53" | SSAVE, entry vector 254000,,0 (start is .JBSA 415515; we patched the entry word) | none | yes | **works**: all 58 assemblies, no crash |
| `imsss/files/subsys/link10.sav.4` | **LINK-10 1A(104)**, TENEX | SSAVE | GTJFN PMAP PBOUT PSOUT DIR CIS RESET HALTF GET SEVEC GEVEC | yes | runs, loads, maps, `/EXECUTE`, `/SAVE` (writes `.HGH`/`.LOW`), sets the TENEX entry vector (EXEC `START`, `SSAVE` work); **fails on the monitor**, below |
| `imsss/files/exec/link.sav.1` | LINK-10 2A(244) | SSAVE | same + STDIR | yes | `? ILLEGAL INSTRUCTION … AT USER 416643`: `DMOVE 1,1(6)` at `LNKWLD&XCTLSW` (KI10 instruction) |
| `imsss/files/subsys/nlink.sav.1` | LINK 4(765) | SSAVE | + GJINF SETNM ODCNV GTDIR | yes | same, DMOVE at 407656 |
| `build-tenex/install/subsys/ccl.sav` | COMPIL V22(143)-4 TENEX (Clements) | IOWD | GTJFN OPENF CLOSF CLZFF SOUT PMAP GTFDB CHFDB DVCHR HALTF | yes | not run (it would start SYS:MACRO = MACRO 47 and SYS:LINK, which we do not have) |
| `imsss/files/subsys/cref.sav.2`, `pip.sav.1` | CREF 51(20), PIP 33B(260) | SSAVE | in 1.29 | yes | not needed for the build; not tried |
| `bbn-tenex/files/subsys/loader.sav.35` (on the system) | LOADER 55(64) | | | | **works** for 1.34 RELs (after the edits below) |
| `build-tenex/install/subsys/loader.sav` | LOADER 57(151) | IOWD | + PTINF GTINF (SUMEX 614/615) | **no** | not tried |
| PA1050: 1.29's 87; `imsss/files/sources/pa1050.sav.5`; `subsys/pa1050.sav.20` | | | 87: fine; .5 adds JOBTM 316, SWTCH 320, 625; .20 many more | .5/.20 no | 87 sufficient for MACRO 53A and LOADER; `.5` merged into LINK 1A (`GET`, `MERGE`, `SSAVE`) did not change LINK's failure |
| `build-tenex/install/subsys/pa1050.sav`, `sumex-run/subsys/pa1050.sav` | | 0 bytes | | | empty files |

Universal files of different MACROs do not mix: MACRO 53A on a PROLOG.UNV
from MACRO 50: `?MCRUVS UNIVERSAL VERSION SKEW, REASSEMBLE UNIVERSAL PROLOG`.
The archive's `.UNV` files (`imsss/.../stenex.unv`, `foonex .../prolog.unv`)
are of other monitors and are not needed.

The KI10-only LINKs: IMSSS ran a KI10; LINK's source has the switch
`FTKIONLY` (default 1, "KI10 D.P. INST (DMOVE, DMOVEM)",
`build-tenex/install/sources/lnkpar.mac:32`, macros for KA at `:639-650`), so
a KA build of LINK 2(202) from `build-tenex/install/sources/lnk*.mac` is
possible in principle (I; not tried: it needs its own universals LNKPAR,
LNKLOW, C, SCNMAC and a working linker to link it).

## 3. Experiments (E)

Text files must have CR LF line ends: the archive's LF-only files made MACRO
give a `P` error on a two-line literal; `sed 's/$/\r/'` before taping fixed it.

* `RUN M50.SAV` → `*`; `T0,TTY:_T0` assembles (`MACRO %50(334)-1`).
  `STENEX_STHDR,STENEX,STEND` → `NO ERRORS`, `STENEX.UNV` and `.REL` on disk;
  `T1_T1` (`SEARCH STENEX`, PSOUT/HALTF by name) → `NO ERRORS`.
* 1.34 with MACRO 50: PROLOG, TENDMP fine; VERSIO, LDINIT, STORAG, SCHED one
  `A` error each (`.DIRECTIVE XSRCVN`); PAGEM → `? ILLEGAL INSTRUCTION 0 AT
  USER 26755` (stack top `MACRO&EVATOM+6`).
* With MACRO 53A (`RUN <T134>M53.SAV`), all of ASSCL.CMD as MACRO command
  lines (`PROLOG.CRL_PARAMS.C,PROLOG`, `DSK.CRL_DSK,DSKPAK`, `EDDT_EDDT.10X`,
  …; script `asm.sh`) — first pass with the unmodified tree:
  everything `NO ERRORS` except one `A` (XSRCVN) per module, PAGEM `U` on
  UMOVEM (`PAGEM.MAC:869,2876`), MFLIN 6, MFLOUT 3, DATIME 13 `U` (UMOVE,
  UMOVEM: these search only STENEX), DSK+DSKPAK 32 `E` errors in the SA-10
  channel programs (`BYTE (WCSZ)-6(ADSZ)DP0SEK`, relocatable address in a
  byte field; SSADF code only, not in an RP/Telefile build).
* Edits that make the 53A assembly clean (all in `/var/tmp/tenex-a134/patch/`):
  1. `PARAMS.C:302` commented out (`;IFDEF .DIRECTIVE,<.DIRECTIVE XSRCVN …`).
  2. `PROLOG.MAC` after `IFN KAFLG,<` (:305): `OPDEF UMOVE [100B8]`,
     `UMOVEI [101B8]`, `UMOVEM [102B8]`, `UMOVES [103B8]`.
  3. the same four OPDEFs in the STENEX header (`STHDR.MAC`) for the modules
     that search only STENEX.
  4. `DRMDMY.MAC` written (below).
* LINK 1A, trivial program: `STENEX,T1,JOBDAT/GO` → `EXIT.` (with
  `%LNKMDS Multiply-Defined Global symbol %JOBDT`), then EXEC `START` →
  `HELLO FROM LINK-10`, `SSAVE 0 777 T1Y`, `RUN T1Y.SAV` works.  Switches
  `/NOINIT/SYMSEG:LOW/SET:.LOW.:200`, `/CORE:80K/LOCALS`, `/SEGMENT:HIGH/NOLOCALS`,
  `/NOSYSLIB/SEGMENT:LOW/SEGMENT:DEFAULT`, `MAP/MAP` all accepted (`/MAP:MAP`
  is CCL syntax: LINK says `? Unknown switch value MAP`).
* LINK 1A, the monitor (`link2.cmd`, the ASSCL order, one file per line;
  lines longer than about 72 characters make LINK wait for more input):
  `?LNKILI Illegal link item type 40003 for DSK:TTYSRV.CRL` after
  STENEX…FORKS, SIGNAL.  Reduced: `TTYSRV,PAGEM,SCHED` → `?LNKILI Illegal
  link item type 624037 for DSK:SCHED.CRL`; `PAGEM,TTYSRV` → fails in
  TTYSRV; each file alone loads.  The bad "item types" are words from inside
  type-2 symbol blocks of the file (offset 2678 of TTYSRV.CRL, 6533 of
  SCHED.CRL), i.e. LINK has lost its place in the input.  The log
  (`TTY:/LOG/LOGLEVEL:1`) shows `[LNKMOV Moving low segment to expand area
  FX]` / `LC` and `[LNKRGS Rehashing …]` before the failures.  Not changed by
  `/CORE:110K` or `/CORE:120K` (`/CORE:200K`: `? ILLEGAL INSTRUCTION 0 AT USER
  411662`), `/HASHSIZE:4001`, leaving SIGNAL out, or merging PA1050 .5 into
  LINK.  Cause not found (I: buffer handling after LINK moves its areas,
  between LINK 1A and PA1050).
* LOADER 55 (`loader`, `lod1.cmd`: `/-S`, `/200O`, STENEX.REL, TENDMP,
  PROLOG.CRL, `/65000O` (= RESMA0, computed from the DX macro at
  `PARAMS.MAC:221-246`, it agrees with TENEX.SAV's first resident page 65),
  VERSIO … STORAG, `/S`, SCHED … STRING, `/1H`, `/-S`, MFLIN MR MFLOUT
  DATIME JOBDAT.REL, `/W`, EDDT, POSTLD.CRL, `/U`): loads everything;
  `/U` → `000007 UNDEFINED GLOBALS`: GDSKAL CPUSED SSHARE BEGDAT GRPNM (the
  polish `=:` of STORAG), SCDVE (polish `.-1` of SCHED), CHKDRM (from DRM).
  Edits 5–7:
  5. `STORAG.MAC:26-30` `=:GRPFIL+n` → `=:NRPLBG+n` (GRPFIL is the first NGSP
     of the load, so GRPFIL = NRPLBG).
  6. `SCHED.MAC:515` `SCDVE==.-1` → `SCDVE==RESMA0-1` (`.` is 0' there: SCHED
     is the first low-segment code at RESMA0).
  7. DRMDMY: `CHKDRM: MOVEM 1,CHKDMC## / RET`.
  Then `/G` → `LOADER 59+23K CORE`, `84+4K MAX 930 WORDS FREE`, `EXIT.`;
  `SSAVE 0 677 CMON.SAV`; `START` (POSTLD) → `455 IS LAST PAGE OF SWAPPABLE
  CODE.`, the boundary table, `NO DRUM-BAD-SPOTS FILE`, `TOP OF SYM TAB IS
  160527`, `SYMBOL TABLE WRITTEN ON FILE MONSYMS.BBN-SYSTEM-C;13400`, 30
  symbol-removal questions (answered Y; `SIGNAL? Y - NOT FOUND`),
  `SWPCOR= 160`; `SSAVE 0 677 CMON.SAV` (108 pages).  The EDDT start-up of
  `LOD10X.RUN:14-20` was not done.  `CMON.SAV;2` was taken off the halted
  disk with `tenexfs get` and compared with `TENEX.SAV` (verdict).
  Note `TOP OF SYM TAB IS 160527` is above `MAXSYM==:160000`
  (`PARAMS.MAC:254`): LOADER keeps local symbols that LINK's `/NOLOCALS`
  would drop for most modules; check before booting (I).

## 4. What else a KA10 build of 1.34 needs (from the sources)

* **DRMDMY.MAC** (missing, `ASSCL.CMD:21`).  1.34 references from DRM:
  DRMIO, DRMINI (DSK, DSKPAK, PAGEM, PISRV), ASDRMS, ASDRM, DRMSEC (DSK,
  DSKPAK), DRMBBT, DRMBST (`POSTLD.MAC:43,176-216`), DRMFRE (JOBINI, JOBZRO,
  MONJS, PAGEM, SCHED), DRMCFE and NDRMEW (`MONJS.MAC:43,47,387`,
  `JOBZRO.MAC:28,273`), CHKDRM (`JOBZRO.MAC:275`, moved "out into individual
  drum drivers", `JOBZRO.MAC:11-12`); DRMRST/DRMSV only under `IFDEF DRMCHN`
  (`PISRV.MAC:113,732`).  DWRBIT and SWPERR are now in PROLOG.
  The 1.29 file `bbn-tenex/files/dlm%temp/drmdmy.mac.8` would need: `SEARCH
  PROLOG` / `TITLE DRM`; drop its DWRBIT/SWPERR (:11-13) and register
  definitions (:57-71); `DRMSEC==NPGTK` (:45) cannot stay (NPGTK is local to
  DSKPAK, `DSKPAK.MAC:242`); add DRMBBT/DRMBST (halfword bad-band table, -1
  terminated) and CHKDRM; keep NDRMEW/DRMCFE/DRMLER (:15-18).  Easier: the
  1978 `<134-TENEX>DRMDMY.MAC;2` (PETERS 10-Sep-78), surviving as
  `tenex/135-tenex/drmdmy.mac` (= `foonex-sorted/foonex/drmdmy.mac.3`, with
  ISI `MAXBND` and 1980 FRENCH edits), plus `NDRMEW==4` / `INTERN NDRMEW` /
  `LS DRMCFE,1` / `LS DRMLER,3` / CHKDRM — that is our stand-in
  (`/var/tmp/tenex-a134/patch/DRMDMY.MAC`, assembles clean, links with no
  undefined globals).  `INTERN` of an LS symbol is an `E` error (LS goes
  through ASSIGN, which already makes it global).
* **Disk**: System C is SA-10 + 3330 (`PARAMS.MAC:96-97,107-118`: NDST 50
  cylinders of 3330, NPACKS 5, NPPCKS 6, `SSAN SSAWCP SA10BF SSATF SSADF SSATC
  SSADC`).  Remove the SSA flags and SSASRV, define `RP02F` or `RP03F`
  (`PARAMS.MAC:178`, `DSKPAK.MAC:79-94,488`) or `DC10F` for the Telefile
  (`DSKPAK.MAC:113,590,821`), recompute NDST and the pack counts.  With SSATF
  gone MAGTAP selects the TM10 (`MAGTAP.MAC:102`) and PARAMS gives it
  MTDCHN/MTACHN (`PARAMS.MAC:183-189`).
* **Terminals**: no scanner (`NSCNLN==:0`, `NDLS==:0`, both DLS flags
  commented out, `PARAMS.MAC:75,87,181-182`); for the emulator's DC10 set
  NSCNLN and `DECDLS` or `BBNDLS` (whether `kx10_dc.c` matches 1.34's DEC
  DC10 code is untested).  NVTs (`NNVTLN 70`) only make sense with the IMP.
* **Clock**: `RTICLK==:1` (`PARAMS.MAC:70`) makes GTAD read `DATAI 600`
  (`LOGJS.MAC:620-626`) and skips the wait-for-time-set code
  (`TTYSRV.MAC:2621`); comment it out (or emulate device 600).
* **JSYS trapping**: `JTRPSW==:2` = "HARDWARE MODIFIED TO DISPATCH JSYS'S
  THROUGH PAGE 600" (`PARAMS.MAC:152-157`); unless the emulator has that
  modification use 1 (map resident monitor for trapped forks; code under
  `IFE JTRPSW-1` in PAGEM, SCHED) or 0.  Not checked against the emulator.
* **Network**: `NETN==:1`, IMP 550 (`PARAMS.MAC:124-128`); the emulator has
  no IMP of that kind; turn NETN off (I: check that the network modules
  assemble out cleanly).  LPT is spooled to the other BBN system
  (`PARAMS.MAC:119-123`).
* `SYSNAM` (`PARAMS.MAC:64`) for the banner.

## 5. Step list for the build

1. On the host: copy `tenex/134-tenex/*.MAC *.10X` (plus `PARAMS.MAC` as
   `PARAMS.C`, `VERSIO.MAC` as `VERSIO.C`) with CR LF line ends, the seven
   edits above, `DRMDMY.MAC`, `STHDR.MAC` (`UNIVERSAL STENEX`, `INTERF==1`,
   the four UMOVE OPDEFs), `STEND.MAC` (`END`), `imsss/files/subsys/xmacro.sav.1`
   (converted, entry word 254000,,415515), `imsss/files/subsys/jobdat.rel.1`
   onto a magtape (`mktape.sh`), and the KA10/emulator parameter changes of §4
   in `PARAMS.C`.
2. On 1.29: create a directory, `DUMPER` L N Y 0, `CONNECT`.
3. `RUN M53.SAV`, then `STENEX_STHDR,STENEX,STEND`,
   `PROLOG.CRL_PARAMS.C,PROLOG`, and the module lines in ASSCL.CMD order
   (`X.CRL_X`, `DSK.CRL_DSK,DSKPAK`, `TNET.CRL_TNTDMY`, `DRM.CRL_DRMDMY`,
   `EDDT_EDDT.10X`, `TENDMP_TENDMP.10X`) (several minutes on the emulator).
4. `LOADER` with the list in §3 (origin `/200O`, then `/65000O` = RESMA0 of
   the new PARAMS — recompute it if NDST/SSPT change), `/U` must say no
   undefined globals, `/G`.
5. `SSAVE 0 677 CMON.SAV`, `START` (answer Y to the removal questions),
   then the EDDT start-up of `LOD10X.RUN:14-20`, `SSAVE 0 677 CMON.SAV`.
6. Check against `TENEX.SAV` first with the unmodified System C parameters
   (as done here), then boot the KA10 variant (needs a 1.34 boot path: the
   tree has `TENDMP.10X`; mkmedia-style images from CMON.SAV would be the
   quick way, I).

Open: the BBN-modified MACRO that knew `XSRCVN` and the LINK BBN used are not
in the archive; a KA build of LINK 2 from `build-tenex/install/sources/` would
remove edits 5–6; why LINK 1A loses sync and why TENEX MACRO 50 crashed on
PAGEM were not traced to the instruction; CCL itself was not run.
