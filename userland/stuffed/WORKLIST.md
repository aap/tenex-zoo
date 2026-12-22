# Work list: the stuffed System C

Every program worth doing that has source, in an order where what others
need comes first.  Facts about each are in `../../doc/userland-inventory.md`
(same names); how to work: `PLAYBOOK.md`.  **D** = difficulty 1-5 (inventory);
**W** = suggested worker: S = Sonnet, O = Opus, L = the lead (decisions
for the owner, or the repository's own build).  `[S15]` marks the first
fifteen for Sonnet workers.  Status: `done` / `partial` / `blocked` / open.

## Done in the lead's round (pilots)

| Program | Result |
|---|---|
| TYPREL, TYPBIN, CLEAN | done: MACRO 53A + LOADER, no edits, checks pass (`progs/`) |
| SOS | done: FAIL 12, one edit, BBN JOBDAT; replaces the IMSSS binary |
| TECO 886 (ITS TECO, EMACS's engine) | done: MIDAS 419 (IMSSS binary), one edit (a lost bare CR) |
| SAIL runtime T-6 | partial: segment from HISAIL runs IMSSS SAIL binaries; no link library |

## A. The seeds: binaries installed today that have source

Rebuild, check, **compare with the installed binary** (NOTES: same code?
what differs?).  These make the tool chain self-made except MACRO 53A.

| # | Program | Source | Recipe hints | Needs | D | W |
|---|---|---|---|---|---|---|
| A1 | DELVER `[S15]` | `tenex/cusps/delver.mac` (also `imsss/files/sources/delver.mac.1`: compare both with `imsss/files/subsys/delver.sav.2`) | MACRO, LOADER, SSAVE | - | 1 | S |
| A2 | COPYM `[S15]` | `tenex/cusps/copym.mac`, `copym.runfil` | as the runfil says | - | 1 | S |
| A3 | RUNFIL `[S15]` | `tenex/cusps/runfil.mac` (8 Feb 1972) = `build-tenex/sources/runfil.mac`; compare with build-tenex `runfil.sav` | MACRO, LOADER; check: a command file of EXEC lines | - | 1 | S |
| A4 | SRCCOM `[S15]` | `tenex/cusps/srccom.mac` (Clements 1974, `srccom.runfil`); also `imsss/files/sources/srccom.fai.1` (FAIL, 1970) | compare with `imsss/files/subsys/srccom.sav.1` ("TENEX SRCCOM."): which source is it? | - | 1 | S |
| A5 | TECO 1.29 `[S15]` | `tenex/cusps/teco.mac` (= build-tenex = `other/teco/teco-129.mac`) | MACRO, LOADER, SSAVE; check: `;Y`, search, insert, `;U` (findings/18's test) | - | 1 | S |
| A6 | CREF `[S15]` | `tenex/deccusps/cref.mac` 51(20) (TENEX features); `imsss/files/sources/cref.mac.2` (FAIL/Stanford) | 10/50 program: MACRO 50, LINK-10; check: CREF of a `/C` assembly | PA1050 | 2 | S |
| A7 | CCL / COMPILE | `tenex/cusps/ccl.mac` (V22, Clements 1974) = build-tenex | MACRO, LOADER; check: `COMPILE` and `EXECUTE` of a small MACRO program | - | 2 | S |
| A8 | DDT10X: UDDT, SDDT | `tenex/cusps/ddt10x.mac`, `.par`, `ddt10x.run`, `ddtnew.run` | the .run files say how (UDDT at 770000, SDDT with symbols); check: findings/18's `$B`, `$G`, `$P` | - | 2 | S |
| A9 | IDDT | `tenex/cusps/iddt.mac`, `iddt.runfil`, `iddt.infile` | GFRKS (166) is not in 1.34: find the call, see what IDDT does without it | - | 3 | O |
| A10 | LOADER 57 | `tenex/deccusps/loader.mac` | MACRO 50; check: load and run a program; compare with build-tenex `loader.sav` (findings/18: PTINF/GTINF on its CCL path only) | - | 2 | S |
| A11 | DUMPER | `tenex/cusps/dumper.fai` (Cower, Dec 1975) and `build-tenex/sources/dumper.fai` (Murphy 1971: the installed MINI-DUMPER) | FAIL 12; check: dump two files to a magtape and load them back (needs a tape unit: `MTA0:` is attached on System C; ask the lead) | magtape | 2 | S |
| A12 | DLUSER | `tenex/cusps/dluser.mac` | MACRO; check needs OPERATOR (dump the user list to a file, compare) | privileges | 2 | O |
| A13 | PIP 33A | `tenex/deccusps/pip.mac` (installed is 33B: say so) | 10/50: MACRO 50, LINK-10 (`.REQUEST`s?), check: findings/18's PIP lines | PA1050 | 2 | S |
| A14 | RUNOFF 10 | `tenex/deccusps/runoff.mac` (installed is V7) | 10/50; check: a `.RNO` with `.TITLE` (V7 has none) | PA1050 | 2 | S |
| A15 | LINK-10 V2 | `tenex/deccusps/lnk*.mac` + `scan.mac`, `wild.mac`, `scnmac.mac`, `helper.mac` (`link.ctl`, `lnkbun.cmd`) | many modules and overlays (LNK999 ...): read `link.ctl`; check: link MACRO as arpanet-zoo's example does | PA1050 | 3 | O |
| A16 | EXEC 1.51 | `tenex/151-exec/` | as 1.54 (`../src/userland.diff` shows the XSRCVN edit) | - | 2 | S |
| A17 | MACRO 47 (BBN) | `tenex/cusps/macro.10x`, `macro.par` | `macro.run` is damaged; check: it assembles STENEX programs | - | 2 | S |

MACRO 53A, MIDAS 419, FILES, INTERLISP, HISAIL stay binaries (no source
here); see the plan.

## B. Infrastructure the later items need

| # | Item | What | D | W |
|---|---|---|---|---|
| B1 | PSTIN substitute | **done** (third round): `lib/pstin.mac` (ours, from SUMEX's isys.mac) and the prefix `lib/pstdef.mac` (PSTIN -> `JSR PSTIN.`); ERSTR, DO, ALIAS, SIGN, `_`, MHALT installed; HELP, GUESTS, DSKACC built (they need SUMEX pieces) | 3 | O |
| B2 | GTBLT -> GETAB | **done**: `lib/gtblt.mac` (GETAB word by word) and `lib/gtbdef.mac`; GWATCH (one edit: 80 jobs), NOTIFY 1975 installed; LOGGER built; FINGER needs SYSDAT.PMAP too | 3 | O |
| B3 | MANIFEST -> rebuild | **done**: `STUFFED=1 system-c/run.sh install` installs MANIFEST from `../../seed/userland-stuffed`; `tools/stuffed build-all`, `collect`, `verify-all`, `mktape`, `test-installed` (`../README.md`) | 2 | L |
| B4 | A tape for workers | `MTA0:` on each worker's System C with a scratch tape file, for DUMPER, BSYS, MTCOPY checks | 2 | L |

## C. Languages

| # | Program | Source | Recipe hints | Needs | D | W |
|---|---|---|---|---|---|---|
| C1 | **TENEX BASIC** (BCOM, BRTP, BDBG): **done** (third round: the simulator's JSA fix, one edit for /G) | `tenex/cusps/bcom.mac`, `brtp.mac`, `bdbg.mac`, `bgbl.mac`, `brsyms.mac`, `tbasic.run` | follow `tbasic.run` (RUNFIL: MACRO with CREF, LINK-10, UDDT for XBRTP); BRTP goes to `<SYSSUP>` (make it, or say where); check: `tenex/doc/tbasic.sample` runs | LINK-10, CREF | 2 | O |
| C2 | DEC BASIC V17E | `tenex/deccusps/basich.mac`, `basicl.mac` | 10/50: MACRO 50, LINK-10; check: a program with FOR/PRINT/INPUT | PA1050 | 2 | S |
| C3 | F40 V27 | `tenex/deccusps/exec.mac`, `fx1.mac`, `f.2.mac` (FX2), `fx3.mac`, `fx4.mac`; `f40.ctl` is the build (REENTR.MAC from TECO; `f.2.mac` is FX2) | MACRO 50 and LINK-10 as in `f40.ctl`; check: compile `f40tst.f4`; linking it needs C4 or IMSSS `lib40.rel.4` (say which) | PA1050 | 3 | O |
| C4 | FOROTS 4A / FORLIB | `tenex/deccusps/forots.mac`, `for*.mac`, `forots.ctl`, `forprm.ki` | `forots.ctl`; MAKLIB (C5) for the library; check: an F40 program that prints and reads a file | PA1050 | 3 | O |
| C5 | MAKLIB | `tenex/deccusps/maklib.mac` | SCAN/WILD; 10/50 | PA1050 | 2 | S |
| C6 | SAIL-LIB | a link library `HLBSA8.REL` for the T-6 segment (`progs/sail-t6/NOTES.md`) | reconstruct from the segment and LOWTSA; or a decision to fetch SAIL sources from outside | - | 4 | O |
| C7 | SAIL-PTINF | HISAIL's PTINF at 500300 | owner decides on a binary patch | - | 2 | L |
| C8 | MIDAS from source | `tenex/other/midas/midas.mid` | needs `TNXDFS.MID` (CVT from a MONSYM: `other/emacs/142/monsym.` is TOPS-20's) and `TWXBTS`; MIDAS 419 assembles | - | 4 | O |
| C9 | HOSTS2 | `imsss/files/sources/hosts2.mid.1` + `hosts.txt.2` | MIDAS 419; check: compile the host table | - | 3 | S |
| C10 | MACN11 | `tenex/pdp11/macn11.mac.426` | MACRO; check: assemble a PDP-11 program (arpanet-zoo's ELF build uses a MACN11 from PDP-10/11-tools: compare) | - | 2 | S |

## D. Editors

| # | Program | Source | Recipe hints | D | W |
|---|---|---|---|---|---|
| D1 | TECO 1.30 `[S15]` | `tenex/other/teco/teco-130.mac` (26 Jan 1976) | MACRO, LOADER, SSAVE; check as A5 | 1 | S |
| D2 | TECO 1.30 (1977) | `tenex/other/teco/nteco-130.mac` ("SSAVE copy-on-write") | as D1 | 1 | S |
| D3 | RD `[S15]` | `tenex/cusps/rd.tecomacros`, `rd.instructions` (and `ord.tecomacros`) | TECO 1.29: load Q-register 0 from the file, run it, `;H`, SSAVE (as the instructions say); check: RD reads a `MESSAGE.TXT` that SNDMSG wrote | 2 | S |
| D4 | EMACS 142 | `tenex/other/emacs/142/` | from `progs/teco-its`: PURIFY, `<EMACS>`, TECPUR, the `._ej` libraries, `emacs.init`; `twenex.instal`, `emacs.ctl`, `teco.files` say how on TWENEX; check: EMACS edits and saves a file on a VT100 (STTYP 16) over TELNET | 4 | O |
| D5 | DEC TECO 23B | `tenex/other/teco/teco-162.mac` | 10/50 | 2 | S |
| D6 | TV / TVEDIT | `tenex/tv/` | after C6 | 4 | O |

## E. Mail and network

| # | Program | Source | Recipe hints | D | W |
|---|---|---|---|---|---|
| E1 | TELNET (SUMEX 1976) | `tenex/cusps/telnet.mac.5` | as the installed TELNET (`../mksrc.sh`); check: `connection.to` another host of the net (start SRI-AI too, or the Linux host's server) | 2 | S |
| E2 | NTELNET (Dodds 1974) | `tenex/cusps/ntelne.mac`, `ntelnet.runfil` | the runfil | 2 | S |
| E3 | FINGER | `imsss/files/ron/finger..1` (FAIL, 1975) | FAIL; GTBLT (B2) | 3 | S after B2 |
| E4 | IMPTST | `tenex/cusps/imptst.mac` | MACRO; needs WHEEL to touch the IMP: check as OPERATOR in a session, say so | 2 | S |
| E5 | TIPCPY | `tenex/cusps/tipcpy.mac`, `tipcopy.runfil`, `doc/tipcpy.rno` | builds; check: starts and parses (no TIP on the net) | 2 | S |
| E6 | MAILBOX | `imsss/files/sources/mailbox.mac.1`, `subsys/mailbox.build.1` ... | with its data files | 2 | S |
| E7 | SNDMSG 1974 | `tenex/cusps/osndms.mac` | historical second SNDMSG; check as the installed one | 2 | S |
| E8 | NOTIFY (1970) `[S15]` | `imsss/files/sources/notify.mac.1` | MACRO (`LOAD AT 1000`); check: a message reaches a second terminal (or itself) | 1 | S |

## F. System utilities (MACRO/FAIL, `SEARCH STENEX`)

| # | Program | Source | Recipe hints / check | D | W |
|---|---|---|---|---|---|
| F1 | CRFILE `[S15]` | `tenex/cusps/crfile.mac` | create a file, DIRECTORY shows it | 1 | S |
| F2 | BUILD `[S15]` | `tenex/cusps/build.mac` | read its header for what it builds | 1 | S |
| F3 | MATRIX `[S15]` | `tenex/cusps/matrix.mac` | a matrix file made and shown | 1 | S |
| F4 | EXTR `[S15]` | `tenex/cusps/extr.fai` | FAIL; labels of a MACRO source | 1 | S |
| F5 | CRSREF `[S15]` | `tenex/cusps/crsref.mac` | a cross-reference of a small source | 1 | S |
| F6 | TTYTST `[S15]` | `tenex/cusps/ttytst.fai` | FAIL; what it prints for typed characters | 1 | S |
| F7 | PCSAMP | `tenex/cusps/pcsamp.mac`, `pcsamp.runfil` | sample a running fork's PC | 1 | S |
| F8 | SUBSYS | `tenex/cusps/subsys.mac` | indirect subsystem: read how it is meant | 1 | S |
| F9 | GLUP, ACCESS, TALK, MULTI | `tenex/cusps/` | tiny; one directory each | 1 | S |
| F10 | SETMRP, RUNDET, SETTIM | `tenex/cusps/` | WHEEL: check what GUEST is told, and as OPERATOR in a session | 1-2 | S |
| F11 | MY-ACCOUNTS, GROUPS | `tenex/cusps/myaccounts.mac`, `groups.mac` | 1.34 account and group JSYSes (GDACC, ATGRP ...) | 2 | S |
| F12 | SORT 6A | `tenex/cusps/sort.mac`, `sort.doc` | 10/50 | 2 | S |
| F13 | MTCOPY, MTACPY, TAPCNV | `tenex/deccusps/mtcopy.mac`, `tenex/cusps/mtacpy.mac`, `tapcnv.mac` | after B4 | 2 | S |
| F14 | BSYS | `tenex/bsys/`, `make-bsys.run`, `doc/bsys.manual` | after B4 | 3 | O |
| F15 | ALIAS, DO, HELP, GUESTS, MHALT, SHALT, SIGN, DSKACC, ERSTR, `_` | `tenex/cusps/` | **done** with B1: ALIAS, DO, SIGN, ERSTR, `_`; MHALT, SHALT partial (refusal); HELP, GUESTS, DSKACC built, not installed | 3 | S |
| F16 | LOGGER, GWATCH, NOTIFY 1975 | `tenex/cusps/` | **done** with B2: GWATCH, NOTIFY 1975; LOGGER built, not installed | 3 | S |
| F17 | PRINTR, SPOOLR | `tenex/cusps/printr.mac`, `spoolr.mac.11` | System C's LPT (hangs today: findings/18) | 3 | O |
| F18 | FILEX | `tenex/deccusps/filex.mac` | 10/50, SCAN/WILD | 3 | S |
| F19 | GCRASH, CHECKD | `tenex/cusps/` | monitor parameters (findings/18 §3: CHECKD) | 4 | O |
| F20 | F4IER, WTCHIO+WATCH | `tenex/cusps/` | after C3/C4 | 3 | S |
| F21 | DIS* (Tektronix driver) | `tenex/cusps/dis*.fai` | a Tek 4010 emulator on Linux over TELNET | 4 | O |

## G. After SAIL-LIB (C6)

TV/TVEDIT (D6), BBD, POST, BBCHECK (`tenex/bbd`), DIABLO, NDIABL, MEDIA,
PMEDIA, LINEPR, LPTDRV, RECORD, REKEY, SCC, NDEC, XSEARCH, WRTASC,
REDASC, TMERGE (`imsss/files/sources/*.sai`), 2SIDES, SEARCH, SCAN,
FREQ, TM/TMF/TMG (`tenex/cusps/*.sai`), the SAIL tools of `imsss/nor`,
`imsss/ron`.  Each: S, D 2-3 once the library exists.

## H. Binaries to install as they are (no source anywhere here)

Each needs a check like a built program, and a line `binary` in `MANIFEST`.

| Item | From | Needs | W |
|---|---|---|---|
| SAIL segment T-6 + MSG, TMERGE, CSEARCH, NEWFILES, MULFILES, POST, BBD | `progs/sail-t6`, IMSSS | `<SAIL>` (DLUSER in `../../system-c/mkmedia.sh`, as `<LISP>`) | L |
| MIDAS 419 | IMSSS `midas.sav.1` | - | L |
| SNOBOL4, AID, BASIC (DEC, if C2 fails) | IMSSS | PA1050; check each | S |
| Z (quotations), POET | IMSSS | RAND (612): check what happens | S |

## The worker prompt (template)

Fill in the `{...}` and give it to one worker:

> You are a worker in the "stuffed TENEX" effort: making BBN TENEX 1.34
> (System C) a full installation, each program built from source on 1.34
> and seen working.  Your program: **{NAME}** (work list item {ID} in
> `{ZOO}/userland/stuffed/WORKLIST.md`; inventory entry in
> `{ZOO}/doc/userland-inventory.md`).
>
> Read `{ZOO}/userland/stuffed/PLAYBOOK.md` first, all of it, and look at
> the worked examples it names (`progs/sos`, `progs/typrel`).  Work in
> `{ZOO}/userland/stuffed/progs/{name}/` (make it: `sources`, `build.rcp` or
> `build.exp`, `test.exp`, `edits.diff` if needed, `NOTES.md`).
>
> Your network: worker {N}.  `export ARPANET_ZOO={AZ} TENEX_EXT={EXT}`,
> `eval $(tools/stuffed rt env {N})`, `tools/stuffed rt up {N}` (if `rt
> status {N}` says it is not there: `tools/stuffed rt make {N}` first).
> `tools/stuffed rt down {N}` when you finish, also when you give up.
>
> Hints for this program: {HINTS from the work list row}.
>
> Rules: the sources are historical documents: minimal edits, each with
> its reason in NOTES.md; no modernising.  Nothing from
> `/u/aap/fun/tenex/bbn-tenex` or `/u/aap/fun/tenex/fable-run`.  Commit
> nothing; the lead commits.  Never kill processes by name; only your own
> PIDs.  Scratch in `/var/tmp/{scratch}`.  "Works" only when your check ran
> and passed.  Stop after about two hours on the program and report
> BLOCKED with the evidence.
>
> Report: the RESULT line, the build and check outcome (with the
> `stuffed:` lines), the edits and why, the time the build took, and
> anything the next worker should know.
