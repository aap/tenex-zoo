# 23. LISP on the zoo systems (System C 1.34, SRI-AI 1.33)

Survey of every LISP-related item in the public collections, and a trial on
the running systems.  Done 27 Nov 2026 in the sandbox `/var/tmp/tenex-zoo-fresh`
(PORTOFFSET=320); scratch, tools and logs in `/var/tmp/tenex-lisp-agent`.
Marks: **(E)** seen/run, **(I)** inferred.

## Result in one paragraph

**INTERLISP-10 of 21 January 1976 (the IMSSS tape's `<SUBSYS>LISP.SAV;5`) runs
on System C and on SRI-AI** (E), with interpreter, DWIM spelling correction,
CLISP iterative statements, prettyprinter, compiler, MAKEFILE/LOAD.  It needs
two things: a small bootstrap `<LISP>BOOT.SAV`, which we assemble on the system
from the public `tenex/other/lisp/unknown/boot.mac`; and **a two-word fix in
the monitor's pager-trap code**, without which the job hangs for ever in the
monitor at its first write-protect trap.  That hang is an emulator/monitor
mismatch (the simulator saves the PC of a faulting write, TENEX expects PC+1 for
one particular nested trap), it is in every TENEX monitor we have, and it is
very probably also why BBN's 1972 `lispx.sav` "starts but prints nothing" on our
1.29 systems (I).  Restoring a SYSOUT does not work yet (`ILLEG INST 47655 AT
4012`).  No DOCTOR/ELIZA, LIFE or chess program for TENEX exists in the public
material; there are PARRY sources (Colby's paranoid patient, DOCTOR's famous
partner), and IMSSS's IMLAC loader carries Imlac display games (Life,
Checkers, Spacewar).

## 1. Inventory

### Binaries (all on the IMSSS tape, `imsss/files/subsys/`)

| File (listing date) | What it is | Needs | Verdict |
|---|---|---|---|
| `lisp.sav.5` (13-Feb-76, 526 pp) | **INTERLISP-10, herald `INTERLISP-10  21-JAN-76 ...`**, a MAKESYS file with CLISP, DWIM, record package, HELPSYS, compiler, editor, file package (strings: "Sysout and inform W. Teitelman", "MASINTER@PARC"). Not BBN-LISP of 1972 but its direct successor (E) | `<LISP>BOOT.SAV` (not on the tape; source public, see 2.1); the pager fix (3); JSYSes: 77 distinct, all present in 1.34 and 1.33 (scan of `JSYS n` words against `jsys.json`; the 14 `JSYS 0` are data) (E) | **runs** (E) |
| `ilisp.sav.8` (21-Mar-76, 69 pp) | **UCI-TENEX LISP** (`UCI-TENEX LISP`; Bobrow/Burton/Lewis, UCI LISP = Stanford LISP 1.6 descendant), with ILISP help system; refers to `<ILISP>TNXLSP.LOD/.SYM/.DDT` (E) | **PSTIN** (611) for terminal input and **RAND** (612): IMSSS/SUMEX-local JSYSes, absent from 1.33 and 1.34 (E) | starts, then loops `622036 ILLEGAL INSTRUCTION TRAP FROM NOPROMPT` (the PSTIN at 622035) (E) |
| `nilisp.sav.80604` (5-Jun-78), `jlisp.sav.2` (11-Jul-79) | later ILISP variants with `<JIM>INIT-...` files (E) | same as ILISP (I; their JSYS scan is swamped by a built-in JSYS name table) | not tried; same PSTIN problem expected (I) |
| `slisp.sav.41` (22-Dec-81, 361 pp) | **Standard LISP** ("SLISP -- Tue 22-Dec-81", Utah REDUCE support, "VANILLA VERSION", "USE IMSSS BREAK/TRACE") built on the IMSSS UCI LISP (E) | as ILISP (I) | not tried |
| `nlisp.sav.60830` (1976, 2 pp) | stub: asks a SYSTAT name, then runs `<LISP>LISP.SAV;60830` (E) | that file, not held | useless |
| `maclisp.sav.2` (1980, 1 p) | stub that runs `<MACLISP>LISP.EXE` ("No MACLISP Interpreter?") (E) | MACLISP, not held | useless |

Nothing LISP in `build-tenex`, `FOONEX`, `tenex-its` (searched by name and
content) (E).

### Sources and documents (`tenex/other/lisp/`)

| Where | What | Notes |
|---|---|---|
| `unknown/lisp.mac` | INTERLISP-10 kernel, `<NEWLISP>` edits to **3-May-77** (Lewis, Hartley; TOPS-20 merge "20LISP") | newer than the binary |
| `unknown/lisp.mac.1`, `gc.mac`, `swap.mac` | the same kernel at 18-Oct-74, GC, swapper (Sep/Oct 74) | older than the binary |
| `unknown/boot.mac` | `<LISP>BOOT.MAC;7 5-JUL-74` Lewis: **the bootstrap a MAKESYS/SYSOUT needs**; its file format (map words from word 36, 1st file page in word 35, 48-word block below 1000) matches the 1976 binary and the 1977 kernel exactly (E) | used here |
| `unknown/sysin.mac`, `mylisp.mac`, `runfil.pdq`, `lisp.pdq` | SYSIN program, a small start-up, loader command files | |
| `unknown/*.` (advise, break, clisp, clispify, comp, compile, dwim, dwimify, edit, filepkg, hist, lap, loadup, bootstrap, pretty, record?, spelling, transor, undo, wedit ...) | INTERLISP Lisp-level system sources, Sep-Oct 1974; `loadup.`/`bootstrap.` = the make-system procedure | a from-scratch INTERLISP build would need these + the 1974 kernel + a running LISP to compile with; not attempted |
| `unknown/manual/*.tty` | INTERLISP Reference Manual chapters 2-23 + appendices (text) | |
| `unknown/xforms.*` | TRANSOR transformation files (LISP 1.6, MIT LISP, SRI LISP -> INTERLISP) | |
| `ilisp/` | UCI-TENEX LISP support: manual source `tnxlsp.pub`, `.rnf`, LAP files (`tnxfns.lap`, `scanfns.lap`, `subsys.lap`), `tnxlsp.lod` (a SUMEX 1977 session log), `tnxlsp.ddt` | **no kernel source**; the binary is the only form |
| `mlisp/` | **MLISP** (Stanford meta-LISP) translator in LISP (`mlisp.lsp`, `imlisp.doc` "how to put MLISP on INTERLISP") and **PARRY**: `all.doc` (PARRY UUO/IO documentation), `pmem.all`/`data.all` (MLISP sources and belief/inference data, concatenated), `paranoia.`, `pp.fai` (a front end offering "Parry2, Parry3, Doctor" that runs `<PARRY>DOCTOR.SAV`), `parryonguest.fai`, `parryonparry.fai`, `sumex.report` (1976 SUMEX report of the Higher Mental Functions project) | the respeller/pattern tables PARRY reads (`*.ALF`, `*.PAT`, `*.SEL`) are not there (I, by name); `DOCTOR.SAV` not there |
| `tenex_doc/TenexLispRef_Aug72.pdf` (+ OCR text) | BBN-LISP Reference Manual, Aug 1972 | documents the 1972 dialect; INTERLISP 1976 is mostly upward compatible |

Private, for orientation only: `bbn-tenex/files/subsys/lispx.sav.1` is a BBN-LISP
1972 MAKESYS (an ordinary multi-group SSAVE, entry 2,,31440, "(MAKESYS (QUOTE
LISPX.SAV]", self-contained by its page map); it uses GTRPW/SPACS like
INTERLISP, i.e. the same write-trap scheme (E for the JSYSes, I for the rest).

## 2. Getting INTERLISP onto the system

### 2.1 What is needed

* `<LISP>LISP.SAV`: `imsss/files/subsys/lisp.sav.5` copied unchanged (file page
  0 is the 1-entry SSAVE header `1000,,1 / 520000,,1 / 1,,140`, word 3 SIXBIT
  `MAKSYS`, word 4 the date, word 35 = 1 (first file page), from word 36 the map
  words `count,,forkpage`: 54,,0 ... 32,,503 for the main fork and 435,,1001 for
  a second fork (pages 1-435 of an inferior that INTERLISP uses as backing
  store).  All 526 pages are in the archived file (E).
* `<LISP>BOOT.SAV`.  Page 0 of every MAKESYS/SYSOUT is a stub (at 140: RMAP its
  own page 0 to get the file's JFN, GTJFN `<LISP>BOOT.SAV`, GET it, JRST 777000)
  (E, disassembled; source in `lisp.mac` `BBOOT`).  BOOT maps the MAKESYS (and
  for a SYSOUT, the SYSOUT on top of its "daddy" MAKESYS) page by page with PMAP,
  creating the second fork, and starts the world at 141.  Built on the system:
  `MACRO` `BOOT=BOOT` (MACRO 53A, `SEARCH STENEX` finds `<SUBSYS>STENEX.UNV`;
  "NO ERRORS DETECTED"), `LOADER` `BOOT<esc>`, `START` -> `SAVE TO FILE:`
  `BOOT.SAV` (BOOT's BLAST routine SSAVEs page 777 itself) (E).
* `<LISP>` must be world-accessible: BOOT's name is absolute and the stub fails
  otherwise.  Created as OPERATOR with `^ECREATE LISP LISP,` / `GUESS` / `DISK
  20000` / `PROTECTION 777777` (the default 776000 gave GUEST `OPNX23` "directory
  access does not permit opening files"); files `PROTECTION ... 777752` (E).
* Transport: a DUMPER tape made with the zoo's mini-dumper + cat36 (as
  `userland/mktape.sh`), files under `lisp/`, DUMPER `L`/`N`/`Y`/`0`.  The
  1.34 `DIRECTORY` and DUMPER afterwards show LISP.SAV as **15 pages** although
  the tape header says 526 and all 269312 words are there (dumping it back gives
  the identical file) (E); harmless here, cause not looked into.

### 2.2 The hang, and the fix

Unpatched, `RUN LISP.SAV` prints nothing; ^C, ^T and the DC10 lines get no
answer.  Diagnosis (E, from simh history and the monitor's symbol table):

* job 1's fork 8 loops in the monitor: page trap at `PGMV1` (`UMOVEM 2,0(3)`,
  PAGEM's untrap code that performs the saved write of an earlier write trap),
  status `402004,,037000` = illegal write (write-protected page 37, user map),
  `ILWR` requests the PSI and restarts, `PGU1` returns to the UMOVEM, which traps
  again, for ever.  The scheduler meanwhile only sees the clock.
* `PGRT4` (PAGEM.MAC, all versions: tenex-its, 1.29 `pagem.mac.124`, 1.33,
  1.34) recognises exactly this case, a trap on the write done to finish a
  write trap, by `CAIE 7,PGMV1+1` / `CAIN 7,PGMV2+1` on the trap PC, and then
  treats it as *iterative* (re-handles it as a top-level trap, so the illegal
  write goes to the user as a PSI).  The simulator saved TRAPPC = `PGMV1`
  itself (`300000,,077734`), not `PGMV1+1`: it restarts a faulting write
  (`f_pc_inh`) instead of counting it as done, as the BBN pager apparently did
  (the saved write data in PSB 572 and this `+1` test only make sense that way).
  So the test fails and the trap is taken as recursive.
* INTERLISP provokes it by design: it maps its MAKESYS pages read/execute only
  and catches the illegal-write PSI (`WTRP` in lisp.mac: GTRPW, SPACS to
  RWX+CW, do the write, mark the page private for the next SYSOUT).

Fix used (deposited into the running monitor, nothing written to disk):

| System | Word | Was | Now |
|---|---|---|---|
| System C (seed monitor) | 76605 / 76606 (`PGRT4+2/+3`) | `CAIE 7,77735` / `CAIN 7,77757` | `CAIE 7,77734` / `CAIN 7,77756` (PGMV1, PGMV2) |
| SRI-AI (seed monitor) | 104157 / 104160 | `CAIE 7,105306` / `CAIN 7,105330` | `CAIE 7,105305` / `CAIN 7,105327` |

Deposited while the job was stuck, the loop resolved at once and INTERLISP
printed its herald (E, both systems; on SRI-AI the unpatched hang and the same
UMOVEM/TRAPPC loop were reproduced first).  As a source change: in PAGEM.MAC
`PGRT4` compare with `PGMV1` and `PGMV2` instead of `+1` (two lines in
`sysc.diff` / `sri.diff`).  The alternative is to make the simulator save PC+1
for write traps (a change of its model of the BBN pager, would need checking
against "Technical Details of the BBN Pager Model 701" and everything else that
works now).  Nothing else that ran on the zoo so far hit this path (I: it needs a
nested trap on the completion write, i.e. a write trap whose page turns out
write-protected only after a first, other, trap).

### 2.3 Transcripts (E)

System C, as GUEST, after the patch (console, `/var/tmp/tenex-lisp-agent/guest-transcript.txt`):

    @RUN <LISP>LISP.SAV
    INTERLISP-10  21-JAN-76 ...
    Good afternoon.
    _(PLUS 2 3)
    5
    _(DEFINEQ (SQUARE (X) (TIMES X X)))
    (SQUARE)
    _(MAPCAR (QUOTE (1 2 3 4 5)) (QUOTE SQUARE))
    (1 4 9 16 25)
    _(REVERSE (QUOTE (HELLO FROM SYSTEM C)))
    (C SYSTEM FROM HELLO)

Earlier session as OPERATOR (abridged):

    _(DEFINEQ (FACT (N) (COND ((ZEROP N) 1) (T (TIMES N (FACT (SUB1 N)))))))
    (FACT)
    _(FACT 10)
    3628800
    _(FACCT 5)
    =FACT
    120
    _PP FACT
    (FACT
      [LAMBDA (N)
        (COND
          ((ZEROP N)
            1)
          (T (TIMES N (FACT (SUB1 N])
    _(FOR X IN (QUOTE (1 2 3 4)) COLLECT (ITIMES X X))
    (1 4 9 16)
    _(COMPILE (QUOTE (FACT)))          listing? No  redefine? Yes  save exprs? Yes  output file? No
    (FACT redefined)
    _(CCODEP (QUOTE FACT))
    T
    _(SETQ MYFNSCOMS (QUOTE ((FNS FACT))))
    _(MAKEFILE (QUOTE MYFNS))
    <LISP>MYFNS.;1
    _(LOAD (QUOTE MYFNS))
    FILE CREATED 27-NOV-75 17:14:38
    _(GETD (QUOTE DOCTOR))
    NIL

`(FACT 30)` gives 22884122624: fixnum overflow, no bignums in this
INTERLISP-10 (E).  The same `PLUS`/`DEFINEQ`/`FACT 10` worked on SRI-AI
("Good evening.") (E).  `(LOGOUT)` returns to the EXEC without logging out (E).
The job's terminal is in upper case (the console), so CLISP words come out as
`FOR`/`COLLECT` and are still understood.

### 2.4 What does not work yet

* **SYSOUT restore.**  `(SYSOUT 'T2.SYSOUT)` writes a plausible file (header
  `SYSOUT`, daddy name `<LISP>LISP.SAV;1`, map words, 66 pages after a session)
  (E), but `RUN T2.SYSOUT` and `(SYSIN 'T2.SYSOUT)` both end in `ILLEG INST
  47655 AT 4012`, on both systems, also for a SYSOUT taken right after start-up
  (E).  The restored fork has `0,,47655` at 4011 where the MAKESYS has `XCT
  32335`; no page of either file has that word there, so it is written at run
  time after the restore; page 32 itself is restored correctly (E).  Not
  resolved.  Suspects (I): the write-trap path again (stale GTRPW address/data
  handed to `WTRP`, or a restarted instruction under the simulator's
  restart-the-write model), or a TENEX difference the 1977 kernel fixes ("FIX
  SYSOUT BECAUSE OF CROCKS IN BOTH TENEX AND TOPS20", 15-Mar-77).  So for now
  work is kept with MAKEFILE/LOAD, not SYSOUT.
* UCI LISP family: needs PSTIN/RAND (below).

## 3. Ranking

1. **INTERLISP-10 21-Jan-76 (`imsss lisp.sav.5`)** — runs on 1.34 and 1.33
   with the two-word pager fix and a BOOT.SAV assembled from public source.
   Best candidate by far; SYSOUT restore open.
2. **UCI-TENEX LISP (`ilisp.sav.8`) and its descendants NILISP, JLISP, SLISP
   (Standard LISP 1981)** — starts, but terminal input is the IMSSS JSYS PSTIN
   (611) and RAND (612) is used too.  Feasible: add PSTIN/RAND to the zoo monitors
   (IMSSS implementation in `imsss/files/mon/isys.mac.2`, `.PSTIN`, `.RAND`) or
   trap them in user space; ILISP probably also wants `<ILISP>` files for HELP.
3. **INTERLISP from source** (1974 kernel + Lisp sources + loadup) — a large
   bootstrap project; only worth it to get a version matching `lisp.mac` (1977).
4. **PARRY on MLISP** — sources and part of the data; needs MLISP running on
   INTERLISP/UCI LISP and missing tables.  Fragments.
5. NLISP/MACLISP stubs, BBN-LISP 1972 — targets not public.

## 4. DOCTOR, LIFE, chess (RFC 369's list)

* **DOCTOR/ELIZA: not in the public material.**  `(GETD 'DOCTOR)` = NIL in the
  INTERLISP sysout; no file named or containing DOCTOR except PARRY's front end
  `mlisp/pp.fai`, which runs `<PARRY>DOCTOR.SAV` (not held), and PARRY's data
  (beliefs "ABOUT DOCTOR") (E).  Binaries were searched by their 7-bit strings
  (`an.py str`, all of `imsss/files/subsys`, `system`, `build-tenex/install/subsys`,
  and, privately, `bbn-tenex/files/subsys`): no DOCTOR or ELIZA program (E).
* **LIFE: no TENEX program.**  But `imsss/files/subsys/imload.sav.24` (IMSSS
  "IMLAC Loader", 10-Dec-71) carries a menu "IMLAC games! N - New spacewar, O -
  Old spacewar, S - Snarf, C - Checkers, L - Life": display programs for an
  Imlac PDS-1 terminal, embedded in the save file and sent down a terminal line
  (E for the strings, I for the rest).  A side road for an Imlac emulator, not
  for TENEX.
* **Chess: none as a program**; `tenex/other/emacs/142/chess._ej` is an EMACS
  library (compiled TECO; by name a chess-board editing library, I).  Checkers:
  the Imlac one above.
* Nearest substitutes: PARRY (fragments, above); the INTERLISP sysout itself
  (DWIM's "=FACT" corrections are a demo of their own).  A DOCTOR in INTERLISP
  could be typed in from a published ELIZA listing, but that is not period
  material from these tapes.

## 5. Shipping a LISP in the zoo userland

1. Monitor: the PGRT4 change in `system-c/src/sysc.diff` and `sri-ai/src/sri.diff`
   (or a simulator change, 2.2); rebuild the seed monitors.
2. Install: `^ECREATE LISP` with `PROTECTION 777777` in `install.do`; put
   `ext/imsss/files/subsys/lisp.sav.5` on the userland tape as
   `<LISP>LISP.SAV` (copied raw: it is a single-group SSAVE with file page 1
   present, so `ssave2sav.py -p` must leave it unchanged, which it does) and
   perhaps a copy or a link as `<SUBSYS>LISP.SAV`; protection 777752.
3. Build `<LISP>BOOT.SAV` from `ext/tenex/other/lisp/unknown/boot.mac` in
   `userland/rebuild.sh`'s BUILD.CMD (MACRO, LOADER, START answering
   `BOOT.SAV`), add it to the seed.
4. A test in `userland/test.sh`: `RUN <LISP>LISP.SAV`, expect `INTERLISP-10`,
   `(PLUS 2 3)` -> `5`.  The do-file must wait for the `_` prompt and type slowly.
5. Document that SYSOUT restore is broken until 2.4 is solved.

## 6. Open points

* SYSOUT/SYSIN failure (2.4).
* Which side to fix for the trap PC: simulator (PC+1 on BBN write traps, as the
  hardware presumably did) or monitor (accept PGMV1/PGMV2).  The monitor edit
  is proven here; the simulator change is cleaner but needs a review of other
  write-trap paths.
* BBN's 1972 `lispx.sav` on Systems A/B (private): with the same two words
  patched in the 1.29 monitors (`PGRT4` there too) it may well come up (I, not
  tried: A/B were not run).
* PSTIN/RAND for UCI LISP.
* The page count 15 vs 526 that the 1.34 system keeps for the DUMPER-loaded
  LISP.SAV.
* Not measured: whether the simulator idles while INTERLISP waits for input.

## Files

* `/var/tmp/tenex-lisp-agent/`: `an.py` (save-file header/strings/JSYS scan),
  `dis.py`, `vm.py`, `sym.py` (monitor symbol lookup from `seed/*/tenex.sav`),
  `trace.py`, `hist.log`/`trace.txt` (the hang), `hist2.log` (same on SRI-AI),
  `lisp.tap` (the tape used: LISP.SAV, BOOT.MAC, ILISP.SAV), `out1/` (files
  dumped back: BOOT.SAV, TEST.SYSOUT, MYFNS), `guest-transcript.txt`.
* The `<LISP>` directories now exist on the System C and SRI-AI packs in
  `/var/tmp/tenex-zoo-fresh` (the monitor patch was in memory only).
