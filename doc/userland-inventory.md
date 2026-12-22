# The userland that could be: an inventory of every program in the collections

What System C (BBN TENEX 1.34, KA10) could run beyond what it runs today,
program by program: where its source is, what it needs to build and to run,
whether a binary exists and runs on 1.34, and how hard "builds from source on
1.34 and works" looks.  Made for the "stuffed TENEX" effort
(`../userland/stuffed/`, `stuffed-tenex-plan.md`).  State 22 December 2026.

**State of the third round (22 December 2026)**: the status column says
**installed** for what the stuffed System C carries (`STUFFED=1
system-c/run.sh install`, `../userland/stuffed/MANIFEST`), each checked on
the installed system; "built" for what was built and checked but is not
installed; `stuffed-tenex-plan.md` has the summary.  The rest of this file
is the inventory of the first round.

**E** = seen on System C (a check ran); **I** = inferred from the source or
the binary, not run.  Sizes are source lines.  Difficulty 1-5:
1 assemble, load, save, done; 2 a small edit or an unusual recipe; 3 a
missing piece we can make (a universal, a JSYS substitute, a library build
first); 4 a missing tool or runtime that has to be found or reconstructed
first; 5 out of reach with these collections.

Paths: `tenex/` = `ext/tenex` (github PDP-10/tenex), `imsss/` =
`ext/imsss/files` (the IMSSS 1.31 tape of 1985), `build-tenex/` =
`ext/build-tenex/install` (Lars Brinkhoff's SUMEX build), `FOONEX` =
github PDP-10/FOONEX (not a submodule of this repository).  A machine
catalogue of all 776 source files of these trees (language, lines, TITLE,
first comment, dates, SEARCHes, the JSYSes they name that 1.34 lacks) is
made by `../userland/stuffed/tools/scansrc.py ext`; the per-binary JSYS scan
is in `findings/18` of the research workspace.

## The numbers

Counted from the tables below (a row is one program, or a family of small
programs that go together, such as the DIS* display package or the IMSSS
personal tools) and from the trees:

| | count |
|---|---|
| Source files in the collections (`tools/scansrc.py`) | 776: 365 MACRO, 133 FAIL, 116 SAIL, 107 BLISS, 18 LISP/LAP/MLISP, 8 FORTRAN, 6 MIDAS, 1 BCPL (old versions counted too) |
| **Rows with source** (programs or families) | **133** |
| of these installed on System C today (built from source or as a binary) | 29 rows (10 marked only "installed", the rest also as seeds to rebuild) |
| of these done in this round's pilots | 6 (TYPREL, TYPBIN, CLEAN, SOS; MACRO 50 and FAIL 12 were done before) |
| difficulty 1 / 2 / 3 / 4 / 5 | 22 / 36 / 25 / 19 / 10 (the rest: done, installed, part of EMACS, out) |
| **Rows of binary-only programs** that matter (compilers, editors, mail) | **21** |
| IMSSS programs (distinct names in `subsys` and `system`) | 212; 129 have no source of the same name; about a dozen of those have it under another name (LINK10, UDDT, SDDT, FLOAD, TNXFAIL, IFAIL, AIFAIL, TV75 ...): **about 115 IMSSS programs are binary only** |
| build-tenex binaries | 10 (CCL, DLUSER, DUMPER, EXEC 1.51, FAIL 10, LOADER, MACRO 50, PA1050, RUNFIL, TECO): **all have source** |
| Installed on System C today, all origins | 38 files: 15 built from source on System C, 23 binaries (`../userland/README.md`) |

About 80 rows (difficulty 1-3) look reachable with the tools that exist
(MACRO, FAIL, LOADER, LINK-10, PA1050, MIDAS 419); most of the 19 rows of
difficulty 4 wait for SAIL (section 1.3) or a missing tool.

## The JSYS question

1.34 has 205 JSYSes (findings/18 §1; `../userland/stuffed/tools/impl134.txt`).
What the collections' programs most often need and 1.34 lacks:

| JSYS | Where from | Used by | What to do |
|---|---|---|---|
| 611 PSTIN | SUMEX/IMSSS: read a string with editing | ALIAS, DO, GUESTS, HELP, MHALT, SIGN, DSKACC, SUBMIT, many IMSSS tools; FAIL (switched off in FAIL 12) | most use it only for a command line: a 20-line subroutine of ours with PBIN/RDTTY-style editing (one `.MAC` file, like `JOBDAT.MAC`), or the program's own non-SUMEX switch where it has one |
| 634 GTBLT | SUMEX: block of a monitor table | GWATCH, LOGGER, NOTIFY, FINGER, IMSSS WATCHes | GETAB (1.34 has it) table by table; edits in each program |
| 625 DELCH | SUMEX/IMSSS: delete a character on a display | SNDMSG (`SUMEX=1`), PA1050 (IMSSS), SUBMIT | the non-display path (switch), as done for SNDMSG |
| 612 RAND, 613 KLGOT, 614 PTINF, 615 GTINF, 630 IIT | SUMEX/IMSSS | games, LOADER's CCL entry, HISAIL's end, EMACS's TECO (IIT, switchable) | per program: switch, substitute, or patch out (only in binaries) |
| 360-363 ASPTY, RLPTY, PSTI, PSTO; 626 SJPCT, 627 RJPCT | PTY JSYSes of 1.33 SRI / SUMEX | BATCON, SUBMIT, RECORD, NLINK, FREEZE | out: 1.34 has no PTYs (BATCH stays out) |
| 72 CSYNO, 166 GFRKS | older TENEX | EXEC 1.54 (harmless), IDDT (GFRKS) | IDDT: a small edit |
| TOPS-20 numbers (500-777, MONSYM) | TOPS-20 | MM, EMACS 142's TWENEX side, TOPS-20 MIDAS paths | use the TENEX (`10X`) conditionals where they exist (TECO, MIDAS do) |

The 10/50 programs (DEC's TOPS-10 CUSPs: PIP, RUNOFF, CREF, MACRO, F40,
BASIC, SOS's UUO side ...) need no JSYS: PA1050 133 (installed, built from
source) emulates the UUOs.

## 1. Languages, assemblers, loaders and their runtimes

### 1.1 Assemblers and loaders (the tool chain)

| Program | What (from its header) | Lang | Source | Date / version / authors | Lines | Builds with | Binary (collection), runs on 1.34? | Diff |
|---|---|---|---|---|---|---|---|---|
| MACRO 50(334)-1 | DEC MACRO-10 with BBN's TENEX changes | MACRO | `tenex/cusps/macro.mac` (+ `deccusps/helper.mac`, `c.mac`) | 21 May 1975, Crossland (DEC 50(272) + edits 274, 334) | 10571 | MACRO 50 + LINK-10 | build-tenex `macro.sav` (installed as MACRO50), IMSSS `exec/macro.sav.1`: yes (E) | **done**: arpanet-zoo `examples/tenex-build/macro`, rebuilt itself identically (E) |
| MACRO 47(113)-3 | BBN TENEX MACRO, the 1974 one | MACRO | `tenex/cusps/macro.10x` (`macro.par`; `macro.run` damaged) | 28 Mar 1974, Plummer, Murphy, Tomlinson | 7810 | MACRO 50 or itself | none | 2 |
| MACRO 50(272) | DEC's MACRO-10 before the TENEX merge (TOPS-10, under PA1050) | MACRO | `tenex/deccusps/macro.mac` | 10 Oct 1974, DEC | 5141 | MACRO, LINK-10 | none | 2 |
| **MACRO 53A(1152)** | DEC MACRO-10 v53A: the assembler of every build here | - | **no source anywhere** | DEC 1977 | - | - | IMSSS `xmacro.sav.1`: yes (E, installed as MACRO) | binary seed (section 7) |
| FAIL 12 | Stanford's one-pass assembler, TENEX version | FAIL | `tenex/cusps/fail.fai` (`build-tenex/sources/fail.fai` is FAIL 10) | REG 12/27/76 (FAIL 10 4/74) | 13788 | FAIL | built from source, installed (E) | **done** |
| MIDAS 419 | MIT's assembler (ITS, TENEX, TWENEX, TOPS-10) | MIDAS | `tenex/other/midas/midas.mid` (version from its file name) | MIT | 11948 | MIDAS + `TNXDFS`, `TWXBTS` .INSRT files (**absent**; CVT makes TNXDFS from a MONSYM) | IMSSS `midas.sav.1` "NOTPUR MIDAS.419": **yes (E: assembles a program and EMACS's TECO, pilot 4)** | 4 |
| LOADER 57 | DEC LOADER with BBN's TENEX changes and directory names | MACRO | `tenex/deccusps/loader.mac` (= `build-tenex/sources/loader.mac`) | 1 Jun 1973 | 6484 | MACRO | build-tenex `loader.sav`, installed: yes (E) | 2 (seed: rebuild and compare) |
| LOADER 52 (Stanford, SAIL segments) | DEC LOADER 52 with FAIL and SAIL switches ("ADDITIONS FOR SAIL (SHARED EXECS)", "SAISEG VERSION 1") | MACRO | `imsss/sources/loader.522.5` | 7 Sep 1970 Gruen et al., SAIL edits 24 Jan 1971 (DCS) | ~6000 | MACRO; TOPS-10 UUOs (PA1050) | the IMSSS `fload.sav.1` (used by `rebuild.sh` for FAIL) is LOADER 55(64), another version | 3 |
| LINK-10 V2 | DEC's linking loader | MACRO | `tenex/deccusps/lnk*.mac` (= `build-tenex/sources/lnk*`), with SCAN 7/WILD (`deccusps/scan.mac`, `wild.mac`, `scnmac.mac`) | Jul-Oct 1974, Nixon | ~25000 | MACRO 50, LINK-10 (or LOADER) | IMSSS `link10.sav.4`: yes (E) | 3 |
| HELPER, SCAN, WILD, JOBDAT | DEC subroutine libraries for the CUSPs | MACRO | `tenex/deccusps/` | 1973-75 | small | MACRO | - | 1 (part of others) |
| JOBDAT (BBN 1.29) | job data area symbols, old `JOBxxx` and new `.JBxxx` | MACRO | `imsss/sources/jobdat.mac.1` | 13 Dec 1973, Taft | 328 | MACRO | IMSSS `jobdat.rel.1` | 1 (used by the SOS pilot) |
| MAKLIB, FUDGE2 | library maker | MACRO | `tenex/deccusps/maklib.mac` | 10 Jan 1975 | 1797 | MACRO, SCAN | IMSSS `fudge2.sav.2`, `libmak.sav.11` (SAIL) | 2 |
| MACN11 | PDP-11 cross-assembler on TENEX (used for ELF) | MACRO | `tenex/pdp11/macn11.mac.426`, `.427` | 1976/78 Koda | 10178 | MACRO | none here (PDP-10/11-tools has builds) | 2 |
| DDT10X: UDDT, SDDT | TENEX DDT | MACRO | `tenex/cusps/ddt10x.mac` (+ `.par`, `.run`, `ddtnew.run`), `imsss/sources/ddt10x.mac.1` | 18 Feb 1971 | 3120 | MACRO | IMSSS `uddt.sav.8`, `sddt.sav.7`, installed: yes (E) | 2 (seed) |
| IDDT | invisible DDT (a fork) | MACRO | `tenex/cusps/iddt.mac` (`iddt.runfil`, `iddt.infile`) | 1 Apr 1974, Plummer | 5219 | MACRO; GFRKS (166) absent in 1.34 | IMSSS `iddt.sav.1`, installed, starts (E) | 3 (seed) |
| MDDT, EDDT | monitor DDTs | MACRO | `imsss/sources/mddt.mac.1`, `mddt56.mac.1`, `eddt.mac.1` | 1976-79 | 3200 | MACRO | IMSSS `system/mddt*.sav` | 3 (monitor work, not userland) |
| CREF 51 | cross-reference lister | MACRO | `tenex/deccusps/cref.mac` (TENEX features), `imsss/sources/cref.mac.2` (FAIL/Stanford) | 12 Mar 1974 | 2153 | MACRO | IMSSS `cref.sav.2`, installed: yes (E) | **installed** as CREF52 (52(21) of deccusps, beside the IMSSS 51(20)) (E) |
| CCL / COMPILE V22 | compile-load-go command processor | MACRO | `tenex/cusps/ccl.mac` (= build-tenex), DEC `deccusps/compil.mac` 22B | 29 Jan 1974, Clements | 3839 | MACRO | build-tenex `ccl.sav`, installed (E starts) | **installed** (replaces: code identical) (E) |
| RUNFIL | commands from a file | MACRO | `tenex/cusps/runfil.mac` (+ `.2`, `imsss/sources/runfil.mac.1`) | 8 Feb 1972, Murphy | 276 | MACRO | build-tenex `runfil.sav`, installed (E) | **installed** (replaces: code identical) (E) |
| EXTR | extract the labels of MACRO/FAIL sources | FAIL | `tenex/cusps/extr.fai` | - | 467 | FAIL | none | **installed** (E) |
| CRSREF | cross-referenced listing | MACRO | `tenex/cusps/crsref.mac` | 11 Dec 1974, Lieb | 1069 | MACRO | none | **installed** (E) |
| GLOB | global cross-reference | MACRO | `tenex/deccusps/glob.mac` | DEC 1972 | 1564 | MACRO, PA1050 | none | 2 |
| TYPREL | analyses a REL file | MACRO | `tenex/cusps/typrel.mac` | Burchfiel 1970 | 447 | MACRO | IMSSS `typrel.sav.1` | **installed** (E) |
| TYPBIN | octal dump of a file | MACRO | `tenex/cusps/typbin.mac` | Burchfiel 1971 | 162 | MACRO | IMSSS `typbin.sav.1` | **installed** (E) |

### 1.2 Compilers and their libraries

| Program | What | Lang | Source | Date / authors | Lines | Needs to build | Needs to run | Binary, runs? | Diff |
|---|---|---|---|---|---|---|---|---|---|
| **TENEX BASIC** (TBASIC): BCOM compiler, BRTP run-time, BDBG debugger | BBN's BASIC for TENEX | MACRO | `tenex/cusps/bcom.mac`, `brtp.mac`, `bdbg.mac`, `bgbl.mac`, `brsyms.mac`, `tbasic.run` (the RUNFIL build); `doc/tbasic.manual`, `tbasic.help`, `tbasic.sample` | Lieb, 15 Oct 1974 | 13288 + 8636 + 2088 | MACRO, CREF, LINK-10, UDDT | `<SYSSUP>BRTP.SAV` | none | **installed**: compile and go, save, debugger (one edit; the simulator needs the JSA fix) (E) |
| DEC BASIC V17E | DEC's BASIC (10/50, PA1050) | MACRO | `tenex/deccusps/basich.mac`, `basicl.mac` | 2 Oct 1974 | 14064 | MACRO | PA1050 | IMSSS `basic.sav.1` (I: a 10/50 program) | 2 |
| F40 V27 | DEC's FORTRAN IV compiler (10/50) | MACRO | `tenex/deccusps/exec.mac`, `fx1.mac`, `f.2.mac` (FX2), `fx3.mac`, `fx4.mac`, `f40.ctl` (the build) | 12 Nov 1974 | 14700 | MACRO, LINK-10 | PA1050, a library | IMSSS `f40.sav.3` (I) | 3 |
| FOROTS 4A + LIB40 functions | DEC FORTRAN object-time system (also F40 programs) | MACRO | `tenex/deccusps/forots.mac`, `for*.mac` (17 modules), `forots.ctl` | 16 Oct 1974 | ~20000 | MACRO, MAKLIB | PA1050 | IMSSS `lib40.rel.4`, `forlib.rel.1` | 3 |
| FORTRAN-10 v4 | DEC FORTRAN-10 compiler (BLISS-10) | BLISS | `tenex/deccusps/*.bli` (incomplete: `fortra.dir` lists modules that are not there, e.g. DOXPN, ALCBLO, FAZ1, ACT0) | 1974 | ~45000 | BLISS-10 (none) | PA1050 | TOPS-10 `fortra.shr/.low`, `forte/fortf/fortg.shr` (high segments; I: PA1050 GETSEG) | 5 from source; 4 as binary |
| BLISS-10 | CMU/DEC BLISS-10 compiler (BLISS) | BLISS | `tenex/deccusps/h1*.bli`, `h2*`, `h3*`, `lo*`, `blis10.cmd` | 1973-74 | ~25000 | a BLISS-10 binary: **none in any collection** | - | none | 5 |
| FLECS | structured FORTRAN preprocessor | F4+MACRO | `tenex/deccusps/10c.f4`, `10s.mac` | - | 3500 | F40 | FOROTS | none | 4 |
| PLOT library | DEC plotter subroutines | MACRO, BLISS | `tenex/deccusps/plt*.mac`, `pltovl.bli` | 1973-74 | 4000 | MACRO | a plotter | none | 3 (no plotter) |
| **SAIL 8.1** compiler | Stanford ALGOL with LEAP, TENEX version | (FAIL) | **no source** | 20 Sep 1979 | - | - | runtime segment, `HLBSA8.REL` | IMSSS `hisail.sav.6`: **runs and compiles (E, pilot 3)**, ends at PTINF (614); `sail.sav.29` needs absent `T-7-SAISG8` | 4 (section 1.3) |
| SAIL runtime | the shared segment `<SAIL>T-n-SAISGm.SAV` / `HGHSG` and the library `HLBSA8.REL` | - | **no source**; IMSSS `lowtsa.rel.18` (transfer vector of `T-7-HGHSG8` at 725000), `saisg5.sav.8` (an older segment at pages 650-671) | - | - | - | - | T-6-SAISG8 taken from HISAIL's pages 630-671 runs MSG, TMERGE, CSEARCH (E) | 4 |
| BCPL | - | BCPL | `tenex/cusps/ntlprm.bcp`, `telprm.bcpisi` (TELNET parameters), IMSSS `bcplb2.rel.4` (a library) | 1975 | 814 | a BCPL compiler: **none** | - | none | 5 |
| SNOBOL4 3.4.3 | DEC SNOBOL4 (10/50) | - | **no source** | 16 Jan 1971 | - | - | PA1050 | IMSSS `snobol.sav.1` (I: 10/50, no JSYS) | binary only |
| AID | DEC's JOSS-like interpreter | - | no source | - | - | - | PA1050 | IMSSS `aid.sav.1` (I) | binary only |
| LOGO | IMSSS LOGO | - | no source | - | - | - | PSTIN, RAND, KLGOT | IMSSS `logo.sav.14` (I: will trap) | binary only |
| MIX | (MIX assembler/simulator? I) | - | no source | - | - | - | - | IMSSS `mix.sav.2` | binary only |
| MAINSAIL, PASCAL | - | - | no source | - | - | - | - | stubs/empty files | out |
| STP, SPSS, MDS6, MLAB | statistics packages (FORTRAN), MLAB (LISP-based) | - | no source (`doc/spss.doc`, `spss.examples`) | - | - | - | FOROTS/LIB40 | IMSSS binaries | binary only |

### 1.3 SAIL: what we have and what a working SAIL on 1.34 needs (pilot 3)

So much of the collections is SAIL (TV, BBD, PUB-era tools, MSG, DIABLO,
MEDIA, the IMSSS personal tools: 116 source files) that SAIL decides a
third of the "stuffed" userland.  Measured on System C:

* **HISAIL** (`imsss/subsys/hisail.sav.6`): "Tenex SAIL 8.1 9-20-79".
  Runs on 1.34 as it is, compiles `BEGIN "HELLO" PRINT("HELLO FROM SAIL")
  END` to `HELLO.REL` ("End of compilation."), then stops with `ILLEG INST
  104000000614 AT 500300` (PTINF, SUMEX's JSYS for passing a command to the
  next program; reached only after the compilation).  It carries its runtime
  in its own pages 630-671.
* **The runtime segment**: `GET HISAIL.SAV`, `SSAVE 630 671
  <SAIL>T-6-SAISG8.SAV` gives a segment with which the IMSSS SAIL binaries
  that ask for `T-6-SAISG8` start: MSG ("MSG -- version of 15 June 1977"),
  TMERGE ("Text page merger!"), CSEARCH ("LIBRARY search routine (compiled
  24-AUG-76)") (E).  Its transfer vector is 332 JRSTs at 630013-630526.
  Programs that ask for `T-7-HGHSG8` (EDIR, TV, TVEDIT, 2SIDES, FINGER, and
  45 more) or `T-4/T-5-SAISG8` do not: `saisg5.sav.8` put in as
  `T-7-HGHSG8` gives `ILLEG INST 0 AT 725244` (it sits at 650-671; HGHSG8's
  vector is at 725000).
* **Linking**: the compiled `HELLO.REL` requests the library
  `DSK:<SAIL>HLBSA8` and needs `$PSTR`, `BEXIT`, `.UINIT`.  `HLBSA8.REL` is
  in no collection.  `LOWTSA.REL` (IMSSS) defines 308 entry points of
  `T-7-HGHSG8`'s vector (725013-725510) and 100 data symbols, but T-6's
  vector is longer (332), so its order differs: rebasing LOWTSA onto T-6 is
  not safe.
* **No SAIL source** (compiler, LIBSAI/HLBSAI runtime) is in the
  collections.  They exist elsewhere (the SAIL sources of SAILDART `[S,AIL]`,
  github PDP-10/sail, with TENEX conditionals), not reachable from here.

What a working SAIL on 1.34 needs, in order of cost: (a) a T-6 link
library: reconstruct `HLBSA8.REL` from the segment (the vector order from
the runtime's own source, or by matching T-6's targets against LOWTSA's
names via the code they reach) -- Opus work, days; (b) or the SAIL sources
from outside the collections: then the whole chain (runtime from source, a
segment of our own, the compiler with PTINF switched) is ordinary work.
Until then: the IMSSS SAIL binaries that use T-6 can be installed with the
extracted segment (binary-only, like INTERLISP).

## 2. LISPs

| Program | What | Source | Binary, runs? | Diff |
|---|---|---|---|---|
| INTERLISP-10 | BBN/Xerox INTERLISP | `tenex/other/lisp/unknown/`: `lisp.mac` (12173 lines, Lewis, 3 May 1977; `.1` 18 Oct 1974), `gc.mac`, `swap.mac`, `sysin.mac`, `boot.mac`, `mylisp.mac`, and the Lisp sources of the system (`advise.`, `break.`, `dwim.`, `edit.`, `clisp.`, `compile.`, `filepkg.`, `pretty.`, `spelling` ...) | IMSSS `lisp.sav.5` (21 Jan 1976): **installed, runs (E)**; BOOT built from source (E) | 5 from source (MAKESYS from source needs a running INTERLISP and the compiled files; the 1977 `lisp.mac` is later than the 1976 binary) |
| ILISP (UCI-derived), JLISP, NILISP | Stanford ILISP | `tenex/other/lisp/ilisp/` (LAP and LSP files: `tnxfns.lap`, `allfns.lsp`, docs `tnxlsp.rnf`) -- not the interpreter | IMSSS `ilisp.sav.8`, `jlisp.sav.2`, `nilisp.sav.80604`: PSTIN, RAND (I: trap on input) | 4 (binary patch) / 5 |
| SLISP | (Stanford LISP, 1981) | none | IMSSS `slisp.sav.41` (174K words): PSTIN, RAND | binary only |
| MACLISP, COMPLR | MIT MACLISP | none | IMSSS `maclisp.sav.2`, `complr.sav.1`: stubs that run `<MACLISP>LISP.EXE` (absent) | out |
| MLISP and **PARRY** | Colby's paranoid-patient simulation in MLISP/LISP 1.6, with FAIL front ends | `tenex/other/lisp/mlisp/`: `mlisp.lsp`, `macro1.lsp`, `parfns.fai`, `pp.fai`, `parryonparry.fai`, `parryonguest.fai`, `pindex.`, data `data.all`, `words.`, `pmem.all` (SAIL) | none (needs Stanford LISP 1.6/UCI LISP: absent) | 5 |

## 3. Editors

| Program | What | Lang | Source | Date / authors | Lines | Needs | Binary, runs? | Diff |
|---|---|---|---|---|---|---|---|---|
| TECO 1.29 | BBN TENEX TECO | MACRO | `tenex/cusps/teco.mac` = `other/teco/teco-129.mac` = build-tenex | 7 Jun 1974, Plummer | 4224 | MACRO | build-tenex `teco.sav`, installed (E) | **installed** as TECO129 (code identical to the binary) (E) |
| TECO 1.30 | later BBN TECO | MACRO | `tenex/other/teco/teco-130.mac` (26 Jan 1976), `nteco-130.mac` (19 Sep 1977) | Plummer | 4388 / 4911 | MACRO | IMSSS `teco.sav.2` is 1.29.03 | **installed** as TECO.SAV;2 (E) |
| DEC TECO 23B | TOPS-10 TECO (PA1050) | MACRO | `tenex/other/teco/teco-162.mac` | DEC 1975 | 4721 | MACRO | none | 2 |
| **ITS TECO 886 / 783 / 714 / 877** | MIT TECO, the engine of EMACS, with TENEX (`10X`) and TWENEX conditionals | MIDAS | `tenex/other/emacs/142/teco.mid.886`, `teco.mid.783`, `teco.mid`; `tenex/other/teco/teco-714.mac`, `teco-877.mac` (MIDAS sources despite the name) | MIT, 1978-80 | 21000-23000 | MIDAS (IMSSS 419 runs, E) | IIT optional (answer 0) | none | **installed**: 886 as ITECO and EMACS's TECO (E) |
| **EMACS 142** | EMACS for TWENEX/TENEX | TECO libraries | `tenex/other/emacs/142/`: `emacs._ej` (the main library, compiled), 25 more `._ej` libraries (DIRED, KBDMAC, WORDAB, PAGE, GRIND, CHESS, MAZLIB, PL1LIB ...), sources of a few (`einit.`, `page.`, `wordab.`, `kbdmac.`, `intermacs.`, `datamedia.`, `record.`, `qp.`, `newwin.`, `tvedit.`, `patch.`, `enews.`), `emacs.init`, `teco.init`, docs (`teach-emacs.txt`, `emacs.odoc`, `nemacs.doc`, `twenex.instal`, `teco.files`, `emacs.ctl`) | Rubenstein et al., MIT, 1979 | - | TECO 886 built for 10X; IDDT; `PURIFY.:EJ` (named in `emacs.ctl`, **absent**); the EMACS1 sources of `emacs._ej` (absent: the compiled library has to serve) | display terminal types (GTTYP) | none | **installed**, partial: EMACS 133 (no INFO/TAGS/RMAIL) (E) |
| SOS | Son of Stopgap, line editor (TENEX version) | FAIL | `tenex/cusps/sos.fai` (8652), `imsss/sources/sos.fai.1` (7514, line-numbered) | (TENEX SOS) | 8652 | FAIL 12 (one edit), BBN JOBDAT | PA1050 not needed | IMSSS `sos.sav.5` installed (E) | **installed** (replaces) (E) |
| NSOS | (newer SOS) | - | none | - | - | GTINF | IMSSS `nsos.sav.1` | binary only |
| TV / TVEDIT | Kanerva's display editor (Datamedia/TEC/Imlac) | SAIL + FAIL | `tenex/tv/*.sai` (19 files), `dpy.fai`, `tvpsi.fai`, `iosym.fai`, `tv.manual.1`, `tv.update.3`; IMSSS `sources/tvedit..3` (FAIL, the PDP-10 part) | 1976-80 | ~14000 | SAIL (section 1.3) | T-7-HGHSG8 | IMSSS `tv.sav.13`, `tv75.sav.39`, `tvedit.sav.46` (need HGHSG8: no) | 4 |
| DED | display editor | - | none (`tenex/doc/ded.manual`, `ded.info`) | - | - | - | IMSSS `ded.sav.1` "DED VERSION 2" (I) | binary only |
| EDIT | (line editor) | - | none | - | - | GTINF | IMSSS `edit.sav.7` | binary only |
| RD, ORD | mail reader written as TECO macros | TECO | `tenex/cusps/rd.tecomacros`, `ord.tecomacros`, `rd.instructions` (how to build: load Q-registers, ;H, SSAVE) | 1975 (I) | - | TECO 1.29 | IMSSS `rd.sav.1` | **installed**, partial: RD (source reconstructed) (E) |

## 4. Mail

| Program | What | Lang | Source | Date / authors | Needs to run | Binary | State / Diff |
|---|---|---|---|---|---|---|---|
| SNDMSG | send mail | MACRO | `tenex/cusps/sndmsg.mac` (`SUMEX=0`) | 20 May 1975 Hedberg | MAILER for the net | - | installed, built (E) |
| SNDMSG (1974) | Durham's SNDMSG | MACRO | `tenex/cusps/osndms.mac`, IMSSS `sources/sndmsg.mac.2` (21 Feb 1975), `sndmsg.new.1` | 1974-75 | DELCH (IMSSS one) | IMSSS `sndmsg.sav.8` | **installed** as OSNDMS (E) |
| READMAIL | read `MESSAGE.TXT` | MACRO | `tenex/cusps/readmail.mac` | 12 Apr 1975 Cower | - | IMSSS `readmail.sav.3` | installed, built (E) |
| MAILER | network mail daemon | MACRO | `tenex/cusps/mailer.mac` | 23 Dec 1974 Sussman | SYSJOB, net | - | installed, built (E) |
| MSG | the MSG mail reader | SAIL | none | 15 Jun 1977 | T-6-SAISG8 (from HISAIL), DELCH in some commands | IMSSS `msg.sav.7`: **starts (E)** | binary only; 2 to install with the extracted segment |
| MM | MM 1.6(247) mail system | MACRO | `tenex/other/mm/mm.mac` (`doc/mm.*`) | TOPS-20 (Crispin), `SEARCH MONSYM` | TOPS-20 JSYSes (GTBLT, SFPOS ...) | none | 5 (a port, not a build) |
| MAILBOX | NIC ident lookup (not mail) | MACRO | `imsss/sources/mailbox.mac.1` (+ `subsys/mailbox.build.1`, `.hash`, `.text`) | IMSSS | its data files | IMSSS `mailbox.sav.3` (starts, E) | blocked: the tape's source is a disassembly with undefined literals |
| XMAILR, NETMSG, ADDMSG, MSGFIX, POST, BBD/BBNEWS/BBREAD | IMSSS mail daemon, bulletin board (BBD, SAIL), POST | SAIL / - | `tenex/bbd/*.sai` (Rindfleisch), `bbd.help`, `.info`, `.impl` | 1979 | SAIL, PSTIN | IMSSS binaries | 4 (SAIL) |
| RD | see 3 | | | | | | **installed**, partial (source reconstructed) (E) |

## 5. Network programs

| Program | What | Lang | Source | Date | Needs | Binary | State / Diff |
|---|---|---|---|---|---|---|---|
| TELNET 3.5 | user Telnet | MACRO | `tenex/cusps/telnet.mac` | 14 Jun 1974 Dodds | net | - | installed, built (E) |
| TELNET (1976), NTELNE | later SUMEX TELNET; Dodds's new TELNET | MACRO | `tenex/cusps/telnet.mac.5` (8 Jul 1976), `ntelne.mac` (28 Jun 1974), `telnet.ptr`, `ntelnet.runfil`, `telnet.rnfisi` | 1974-76 | net | - | 1976: **installed** as TELN76 (E); NTELNET: blocked (BCPL) |
| FTP 1.22 | user FTP | MACRO | `tenex/cusps/ftp.mac` | 24 Jun 1975 Clements | net | - | installed (E) |
| FTPSRV 1.43 | FTP server | MACRO | `tenex/cusps/fts*.mac` | 1975 | net | - | installed (E) |
| NETSER | network server (job 0) | FAIL | `tenex/cusps/netser.fai` | 19 Jun 1975 | net | - | installed (E) |
| IMPTST | IMP interface test | MACRO | `tenex/cusps/imptst.mac` | 5 Apr 1975 Lieb, Tomlinson | the IMP, privileges | - | built; refuses while the net is on: not installed (E) |
| TIPCPY | copy files to/from a TIP | MACRO | `tenex/cusps/tipcpy.mac` (`tipcopy.runfil`, `doc/tipcpy.rno`) | 8 Aug 1975 Lieb, Levin | a TIP (none on the net) | - | 2 (runs, nothing to talk to) |
| FINGER | who is logged in (AI project style) | FAIL | `imsss/ron/finger..1` | 30 Jul 1975 | GTBLT (634) | IMSSS `finger.sav.10` is a SAIL FINGER (HGHSG8) | built (GTBLT stand-in); needs SUMEX's SYSDAT.PMAP: not installed |
| TYMSTA | Tymnet response measure | MACRO | `tenex/cusps/tymsta.mac` | - | Tymnet | - | 5 (no Tymnet) |
| HOSTS2 | host table compiler (MIT format) | MIDAS | `imsss/sources/hosts2.mid.1` (+ `hosts.txt.2`, `host-*.txt`) | MIT | MIDAS 419 | IMSSS `hosts2.sav.1` | 3 |
| XNETLD | EXEC's network load command (I) | MACRO | `imsss/exec/xnetld.mac.1` | IMSSS | EXEC build | - | 3 |
| CHAT, PUPFTP, PUPSRV, EFTP, LEAF | PUP (Ethernet) programs | MACRO | `tenex/alto/*` (1979-83), `tenex/pup/` (monitor + 11 code) | SUMEX/PARC | a PUP monitor and an Ethernet | IMSSS `chat.sav.3`, `pupftp.sav.1` | 5 (no PUP in 1.34) |

## 6. System utilities (the bulk of `cusps`)

All MACRO unless noted, all `SEARCH STENEX` (on 1.34 `SYS:STENEX.UNV`).
"SUMEX" = Hedberg, Cower, Lieb, Heathman, Rindfleisch, 1974-77.

| Program | What (its header) | Source | Date / authors | Lines | Needs to run | Binary | Diff |
|---|---|---|---|---|---|---|---|
| CLEAN | clean up a directory, file by file | `cusps/clean.mac` | SUMEX 5/75 Heathman | 311 | - | IMSSS `clean.sav.1` (SAIL, other program) | **installed** (E) |
| DELVER | delete old versions | `cusps/delver.mac`, `imsss/sources/delver.mac.1` | 12 Sep 1974 Mann | 256 | - | IMSSS `delver.sav.2`, installed (E) | **installed** as DELVER-BBN, beside IMSSS's (E) |
| COPYM | copy many files | `cusps/copym.mac` (`copym.runfil`) | 1972-74 | 582 | - | IMSSS `copym.sav.1`, installed | **installed** as COPYM-BBN, beside IMSSS's (E) |
| FILES | file commands (rename, copy, protect ...) | none | 8 Feb 1977 | - | - | IMSSS `files.sav.2`, installed (E) | binary seed |
| PIP 33A | DEC PIP (10/50) | `deccusps/pip.mac` (`pip.ctl`, `pip33.doc`) | 8 Apr 1974 | 4920 | PA1050 | IMSSS `pip.sav.1` (33B), installed (E) | **installed** as PIP33A, beside 33B (E) |
| SRCCOM | compare sources | `cusps/srccom.mac` (MACRO, Clements 1974), `imsss/sources/srccom.fai.1` (FAIL 1970) | 1970-74 | 986 | - | IMSSS `srccom.sav.1` "TENEX SRCCOM." installed (E) | **installed** as SRCCOM-BBN, beside IMSSS's (E) |
| RUNOFF 10 | DEC RUNOFF (10/50) | `deccusps/runoff.mac` | 15 Jan 1975 | 7605 | PA1050 | IMSSS `runoff.sav.2` (V7), installed (E) | **installed** as RUNOFF10, beside V7 (E) |
| FILEX | file transfer between formats (DECtape, disk) | `deccusps/filex.mac` | 29 Jun 1975 DEC | 6077 | PA1050, SCAN/WILD | IMSSS `filex.sav.1` | 3 |
| MTCOPY | copy and verify magtapes | `deccusps/mtcopy.mac` | 13 Oct 1974 | 938 | PA1050 | - | 2 |
| SORT 6A | DEC SORT | `cusps/sort.mac` (`sort.doc`, `sort.ctl`) | DEC 1972 | 1823 | PA1050 | - | 2 |
| DUMPER | file dump/restore to magtape | `cusps/dumper.fai` (12 Dec 1975 Cower), `build-tenex/sources/dumper.fai` (1971 Murphy), `imsss/sources/dumper.fai.2`, `imsss/nor/dumper..3` (1983, PSTIN) | 1971-83 | 2684 | magtape; LPT for listings | build-tenex `dumper.sav` (MINI-DUMPER 13 APR 71), installed (E) | 2 (seed) |
| DLUSER | dump/load the user list | `cusps/dluser.mac` = build-tenex | 15 Apr 1975 Clements | 447 | privileges | build-tenex `dluser.sav` (boot DECtape) | **installed** in `<SYSTEM>` (code identical) (E) |
| CHECKD | disk check | `cusps/checkd.mac`, `checkd.old`, `imsss/sources/checkd.mac.2` | 1972-75 | 2567 | the monitor's disk parameters; IIT | IMSSS `system/checkdsk.sav.11` | 4 (findings/18: 201 errors, swap bands) |
| SYSJOB | system job | `cusps/sysjob.mac` | 1975 | 1001 | job 0 | - | installed (E) |
| PA1050 | 10/50 compatibility | `cusps/pat.mac.10` | 1975 | 5097 | - | - | installed (E) |
| ALIAS | log in under another name (SUMEX) | `cusps/alias.mac` | 9 May 1975 Hedberg | 286 | PSTIN | - | **installed** (PSTIN stand-in) (E) |
| DO | (SUMEX command macro) | `cusps/do.mac` | 19 Jun 1975 Hedberg | 563 | PSTIN | - | **installed** (PSTIN stand-in) (E) |
| HELP | help system | `cusps/help.mac` | 9 Jul 1975 Cower | 804 | PSTIN; help files | - | built (PSTIN stand-in); needs BUILD's index: not installed (E) |
| BUILD | (keyword file builder) | `cusps/build.mac` | 9 Jul 1975 Cower | 381 | - | - | blocked: loops on 1.34 (E) |
| CRFILE | create a file | `cusps/crfile.mac` | 16 Sep 1974 Allen | 120 | - | - | **installed** (E) |
| MATRIX | matrix file alter and display | `cusps/matrix.mac` | 2 Oct 1974 Allen | 981 | - | - | blocked: universal MATPRO and five routines missing |
| MY-ACCOUNTS | tell a user his accounts | `cusps/myaccounts.mac` | 7 Nov 1974 Lieb | 227 | 1.34 account JSYSes (I) | - | **installed**, with `<ACCOUNTS>NAMES.TXT` (E) |
| GROUPS | (group membership) | `cusps/groups.mac` | Hedberg | 311 | 1.34 group JSYSes | - | **installed** (E) |
| GUESTS | keep track of visitors | `cusps/guests.mac` | 10 Jun 1975 Hedberg | 449 | PSTIN | - | built (PSTIN stand-in); needs SUMEX's EXEC: not installed (E) |
| GLUP | guest log updater | `cusps/glup.mac` | 27 Jun 1975 Hedberg | 52 | - | - | **installed** (E) |
| LOGGER | log logins | `cusps/logger.mac` | 10 Jun 1975 Hedberg | 300 | GTBLT | - | built (GTBLT stand-in); SUMEX's EXEC calls it: not installed (E) |
| GWATCH | (watch the system) | `cusps/gwatch.mac` | 25 Jun 1975 Hedberg | 199 | GTBLT | - | **installed** in `<SYSTEM>` (GTBLT stand-in, one edit) (E) |
| NOTIFY | notify users | `cusps/notify.mac`, `imsss/sources/notify.mac.1` (31 Oct 1970) | 1970-75 | 296 / 174 | GTBLT (1975 one) | IMSSS `system/notify.sav.1` | **installed**: the 1975 one as NOTIFY (GTBLT stand-in), 1970 as NOTIFY70 (E) |
| MHALT, SHALT | operator: halt the system with messages | `cusps/mhalt.mac`, `shalt.mac` | 1975 Hedberg, Cower | 623 / 187 | PSTIN; WHEEL | - | **installed** (PSTIN stand-in); the refusal checked (E) |
| SETTIM | set the time | `cusps/settim.mac` | 10 Jun 1975 Hedberg | 319 | WHEEL | - | **installed**, partial (no time server on the net) (E) |
| SETMRP | set minimum CPU percentage | `cusps/setmrp.mac` | 9 Apr 1971 Murphy | 93 | WHEEL | - | **installed** (E) |
| SIGN | (sign-on banner?) | `cusps/sign.mac` | 12 May 1975 Hedberg | 1140 | PSTIN | - | **installed** (PSTIN stand-in) (E) |
| SUBSYS | indirect subsystem maker | `cusps/subsys.mac` | 28 Jun 1974 | 188 | - | - | **installed** (E) |
| RUNDET | run a detached system job | `cusps/rundet.mac` (`rundet.runfil`) | - | 67 | WHEEL | - | **installed** (E) |
| `_` (SYSJOB communicator) | send commands to SYSJOB | `cusps/_.mac` | - | 62 | PSTIN | - | **installed** as SJ (`_` at SUMEX; PSTIN stand-in; ENABLE first) (E) |
| ACCESS, TALK, MULTI, ERSTR | small tools | `cusps/access.mac`, `talk.mac`, `multi.mac`, `erstr.mac` | - | 10-136 | (ERSTR: PSTIN) | IMSSS `talk.sav.2` | **installed** (MULTI partial; ERSTR with the PSTIN stand-in) (E) |
| PCSAMP | PC sampling of a fork | `cusps/pcsamp.mac` (`pcsamp.runfil`) | - | 483 | - | IMSSS `pcsamp.sav.1` | **installed** (E) |
| GCRASH | save the image of a crashed monitor | `cusps/gcrash.mac` | 10 Jul 1974 | 275 | WHEEL, monitor layout | - | 3 |
| BACKUP, DITTO | (backup helpers) | `cusps/backup.mac`, `ditto.mac` | - | 159 | - | IMSSS `backup.sav.1` (another) | 2 |
| SAVEID / RSTORE | (save/restore disk ID) | `cusps/saveid.mac` | 1974 Heathman | 288 | disk | - | 4 |
| DPKCPY | copy disk packs | `cusps/dpkcpy.mac` | 1973-74 | 538 | RP02/03 | - | 4 |
| MONPAT | SA10 patch for the monitor | `cusps/monpat.mac` | 17 Jun 1976 | 755 | monitor | - | out (monitor) |
| SA10F, SACOPY, SAIO, SATIMR | SA-10 diagnostics (SUMEX) | `cusps/sa10f.mac` ... | 1977-78 Rindfleisch | 12000 | the SA-10 (System C has an SA-10!) | - | 4 (stand-alone, interesting) |
| DTBOOT, TENDMP, BOOTS | bootstraps | `cusps/dtboot.mac`, `build-tenex/sources/tendmp.mac`, `tenex/boot/sumex-boots/` | 1971-78 | - | stand-alone | build-tenex | 2 (not userland) |
| MTACPY, TAPCNV, IBM, CASET, RUNCNV, TABLE | tape and code conversions (10/50 tapes, IBM tapes, cassette, FLEXO) | `cusps/` | 1970-74 | 120-1308 | devices | - | 2-3 |
| DSKACC | storage by account | `cusps/dskacc.mac` | SUMEX 5/75 | 314 | PSTIN | - | built (PSTIN stand-in); needs SUMEX's UACHK.SAV: not installed (E) |
| ACCT10, BUDGET | accounting reports | `cusps/acct/acct.mac` + `acct10.f4`, `budget.for` | - | 2994 / 1654 | F40 + FOROTS | - | 4 |
| BATCON, SUBMIT, SUBCTL, VACCT | the batch system | `cusps/batch/` | 1975-77 | 20000 | PTY JSYSes (not in 1.34) | IMSSS `batcon.sav.10` | 5 |
| SPOOLR, PRINTR, SPOOL, SPLSYS, LPTDRV, LINEPR | line printer spooling | `cusps/spoolr.mac.11` (1980), `printr.mac` (1974-75), IMSSS `spool.fai.3`, `splsys.fai.2`, `lptdrv.sai`, `linepr.sai` | 1974-80 | 500-2400 | LPT (System C's spooled LPT hangs, findings/18) | IMSSS binaries | 3 |
| BSYS | archive/backup system | `tenex/bsys/` (12 modules, `make-bsys.run`, `bsys.manual`) | 1974 | 9500 | magtape | IMSSS `bsys.sav.2` | 3 |
| CHGACC, LOOKUP | account change; lookup | `tenex/bsys/chgacc.mac`, `lookup.mac` | 1973 | - | - | - | 2 |
| EXEC 1.51 | the 1.31-era EXEC | `tenex/151-exec/` | 1974 | ~15000 | - | build-tenex `exec.sav`, installed | 2 (seed) |
| EXEC 1.54 | the system EXEC | `tenex/154-exec/` | 1975 | ~16000 | - | - | installed (E) |
| EXEC (IMSSS, SUMEX, SRI) | other EXECs | `imsss/exec/` (`sumxec`, `srixec`, `xfing`, `xlist`, `.smx`, `.ims`) | 1975-79 | - | 600-group JSYSes | IMSSS `exec.sav.30` (no) | 4 |
| MFEXEC | Foonly's EXEC | FOONEX `mfexec/` | 1980 | - | FOONEX JSYSes | - | 4 |
| CERBERUS | (Foonly login guard) | FOONEX `inquir/cerber.fai` | - | - | - | - | 4 |
| IMSSS personal tools (Nor, Ron directories) | ~70 small FAIL/SAIL tools: tape copies (TAPER, TCOPY, THCOPY), disk pokers (PAKPOK, SYSDMP, SYSLOD, BARSAV), watches (DWATCH, JWATCH, KINTIM), M68 (6800 cross tools), PFAST/PP4 (printer), QG (display), XTEXT ... | `imsss/nor/*..N`, `imsss/ron/*..N` (FAIL mostly, extension-less names) | 1972-84 | 20-5800 | many PSTIN/GTBLT, devices | most have IMSSS binaries | 3-5 (site-specific) |

## 7. Documentation tools

| Program | Source | Binary | Diff |
|---|---|---|---|
| RUNOFF 10 (DEC) | `deccusps/runoff.mac` | IMSSS V7 installed | 2 |
| PUB, PUB2 (Stanford document compiler) | none (SAIL) | IMSSS `pub.sav.8`, `pub2.sav.8` (T-5-SAISG8: no segment) | binary only, 4 |
| SPELL (Gorin) | `cusps/spell.mac` (FAIL syntax), `spell.bbnversion`, `imsss/sources/spell.mac.1`; `doc/bbn-spell.manual` | IMSSS `spell.sav.1` (PSTIN) | 2 (needs its dictionary: in the binary only? I) |
| 2SIDES, UNDERL, XPRT, DIABLO, NDIABL, MEDIA, PMEDIA | printing aids (SAIL) | `cusps/2sides.sai`, `diablo.sai`, IMSSS `sources/*.sai` | IMSSS binaries (HGHSG8) | 4 |

## 8. Games, demonstrations, fun

| Program | What | Source | Binary | Diff |
|---|---|---|---|---|
| CHESS (EMACS library) | chess board editing in EMACS | `other/emacs/142/chess._ej` | - | with EMACS |
| MAZLIB, MAZE | maze solving in EMACS | `other/emacs/142/mazlib._ej`, `maze.` | - | with EMACS |
| PARRY | Colby's paranoid patient (1970s) | `other/lisp/mlisp/` | - | 5 (no LISP 1.6) |
| Z | quotations ("It is a random universe to which we bring meaning.") | none | IMSSS `z.sav.11`, `zz.sav.2`, `zd.sav.2` (RAND) | binary only, 3 (RAND) |
| BOOM | (SAIL game, I) | none | IMSSS `boom.sav.1` (T-4, RAND) | binary only |
| POET | (poetry generator? "POET 9-FEB-74 DSR") | none | IMSSS `poet.sav.1` | binary only |
| MORSE | Morse code (SAIL) | `imsss/nor/morse..1` | IMSSS `morse.sav.1` (HGHSG8) | 4 |
| VOICE, VOCAL, OVOICE | IMSSS speech synthesis (IMSSS's teaching machines) | none | IMSSS binaries (IMSSS JSYSes, voice hardware) | out |
| ADVENT, ZORK, LIFE, DOCTOR | - | **not in any collection** | - | - |

## 9. Display and special hardware

| Program | Hardware | Source | Diff |
|---|---|---|---|
| DIS* display package (DIS340, DISGT4, DISIND, DISARD, DISTK1 ...) | DEC 340, GT40, Imlac, Tektronix, ARDS | `cusps/dis*.fai` (FAIL, FORTRAN/SAIL drivers), `disdoc.rno`, `disman.rno` | 4 (no such terminals; Tektronix 4010 emulators exist on Linux: the TK1 driver could work over TELNET) |
| TTYTST | terminal test | `cusps/ttytst.fai` | 1 |
| PIP11 | PDP-11 DOS DECtape files | `cusps/pip11.mac`, `doc/pip11.doc` | 2 (a DECtape) |
| PLOTX, LPTPLT, LPTPLOT | plotting on the line printer | `cusps/plotx.sai`, `lptplt.f4` | 4 |
| WATCH, WTCHIO | system watch (FORTRAN + MACRO) | `cusps/watch.f4`, `wtchio.mac` (1970-71) | 3 (F40) |
| F4IER | FFT (FORTRAN-callable) | `cusps/f4ier.mac` | 2 |

## 10. What is in the collections but is not userland

Monitor sources (128-135-tenex, FOONEX, build-tenex `monitor/`,
`imsss/mon`), the PUP and Alto network code (`tenex/pup`, 593 files;
`tenex/alto`), Foonly microcode (FOONEX), the `pager/` photographs,
`pdf/`, `ctls/` (monitor build control files).  The documentation in
`tenex/doc` is used by the programs above (`tbasic.manual`, `sos.manual`,
`fail.manual`, `midas.doc`, `ded.manual`, `bsys.manual`, `mm.*`,
`spss.doc`, `pascal.doc`, `cobol.hlp`: COBOL and PASCAL themselves are
not here).

## The ten most exciting things that look reachable

1. **TENEX BASIC** (BCOM/BRTP/BDBG, 24000 lines of MACRO with its own
   RUNFIL build and manual): a language system of BBN's own.
2. **EMACS 142 on TENEX**: TECO 886 assembles on 1.34 with the IMSSS
   MIDAS (pilot 4); the libraries exist compiled.
3. **SOS** from source (done in pilot 2), and with it the line editor of
   the period no longer a binary.
4. **SAIL programs from IMSSS** with the runtime segment taken from HISAIL:
   MSG (the mail reader everyone used), TMERGE, CSEARCH run (E).
5. **DEC BASIC V17E and F40 + FOROTS** from source under PA1050: FORTRAN on
   TENEX, as at every TENEX site.
6. **LINK-10, LOADER 57, TECO, DDT, CREF, DUMPER, RUNFIL, CCL, DLUSER from
   source**: only MACRO 53A would remain a binary in the tool chain.
7. **RD**, the mail reader written in TECO macros.
8. **FINGER** (1975 FAIL) with GETAB instead of GTBLT, and the SUMEX
   operator/user tools (HELP, ALIAS, DO, GUESTS, LOGGER, SHALT) with a
   PSTIN substitute.
9. **MIDAS-built HOSTS2**, the later SUMEX TELNET, IMPTST: more for the
   network side.
10. **DIS* display package** with the Tektronix driver, for a Tek emulator
    over TELNET.

## The ten that look out of reach, and why

1. **SAIL from source** -- the compiler and runtime sources are not in the
   collections (section 1.3).
2. **BLISS-10** -- source only, and no BLISS binary to start from.
3. **FORTRAN-10 from source** -- written in BLISS, and modules missing.
4. **INTERLISP from source** -- a MAKESYS needs compiled INTERLISP files
   that are not there; the 1977 source is newer than the binary.
5. **PARRY / MLISP** -- needs Stanford LISP 1.6 or UCI LISP.
6. **MACLISP** -- only a stub that runs an absent `<MACLISP>LISP.EXE`.
7. **BATCH** (BATCON, SUBMIT) -- PTY JSYSes that 1.34 does not have.
8. **MM** -- TOPS-20 MM 1.6, a port, not a build.
9. **PUP programs** (CHAT, PUPFTP, PUPSRV, LEAF) -- no PUP in 1.34, no
   Ethernet.
10. **MACRO 53A from source** -- the assembler of every build here has no
    source in the collections (DEC's later MACRO sources are elsewhere).
