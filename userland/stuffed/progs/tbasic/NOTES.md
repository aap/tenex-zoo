# TENEX BASIC (BCOM, BRTP, BDBG)

BBN's BASIC for TENEX (BASIC, 6th edition language): `BCOM` the compiler
(`TBASIC.SAV`: reads `NAME.BAS`, optionally writes `.REL` and a `.SAV`), `BRTP`
the run-time package (`<SYSSUP>BRTP.SAV`: code at 600000, transfer vector in
page 762, mapped into the program at its first call), `BDBG` the debugger (in
BRTP's segment).  Source: `tenex/cusps/{bcom,brtp,bdbg,bgbl,brsyms}.mac` and
`tbasic.run` (Lieb, 15 Oct 1974: BCOM edit of that date).  Manual:
`tenex/doc/tbasic.manual`, `tbasic.help`, test run `tbasic.sample`.

RESULT: DONE

**How to use it.**  `@TBASIC`, then `NAME/G` to compile `NAME.BAS` and run
it, `NAME/D` to run it under the debugger (`*?` prompt: `BREAK line`,
`CONTINUE`, `PRINT`, `LET`, `TRACEON` ...), `/SAV/BIN=NAME` to write
`NAME.SAV` (and `NAME.REL`), which then runs by itself (`RUN NAME.SAV`);
`/HELP` types `<DOC>TBASIC.HELP`.  The language: `tenex/doc/tbasic.manual`
(statements need `LET`).

## Third round (the lead, 22 Dec 2026): it runs

* **The block below was the simulator's**, not the monitor's: the KA10
  simulator changed AC and PC before JSA's store, so a page fault on that
  store (the copy-on-write trap) restarted it wrongly.  Fixed in arpanet-zoo
  (patch 0008) and in tenex-zoo's `lib/simh-patches` (`setup.sh` applies
  it).  With it, saved programs run (`RUN DEMO.SAV`).
* **Compile and go (`/G`) and debug (`/D`)** ended `Unassigned JFN / Compiler
  system error in 400` (400: the line of `END`).  BCOM's fault handler keeps
  the interrupted PC in FLTLOC: in DDT, `FLTLOC/` gave `.PTWD+2`, the BOUT of
  PUTWD to the binary file.  With `/G` there is none (BINJFN 0), and OTPRGM
  writes the header word of the code block with an unguarded PUTWD (its
  other words go through OTBFR, which tests BINJFN first); BOUT to JFN 0 is
  `Unassigned JFN` on 1.34, an instruction trap without an error return.
  **Edit** (`edits.diff`, one line in `bcom.mac`): `SKIPE BINJFN` before that
  PUTWD.  Then `/G` and `/D` work.  (Whether BOUT to JFN 0 did no harm on
  SUMEX's 1.31, where the program was used, is not known.)
* `TIME: 1000 SEC.` after each run (the sample of 1976 shows `.325 SEC.`):
  BRTP takes RUNTM at INIT. and at the end and divides with FLOUT of
  `FDVM R1,R2`; why it comes out as 1000 here was not looked into.
* Check (`test.exp`): `DEMO/G` prints the squares, `TENEX BASIC 11`, `IN
  SUB`, `BACK`, `Program halted in 400`; `/SAV/BIN=DEMO`, `RUN DEMO.SAV` the
  same; `DEMO/D`, `BREAK 170`, `CONTINUE` -> `BREAK in 170`, `PRINT I` -> 5,
  `CONTINUE` to the end.  PASS (on the installed system, and on a worker
  after `syssup.exp`).  The build: about 4 minutes.
* Installed: `<SUBSYS>TBASIC.SAV`, `<SYSSUP>BRTP.SAV`, `<DOC>TBASIC.HELP`
  (the collection's help text of 1976, which `/HELP` types).

## The second round's notes (before the simulator fix)

## What works (seen)

* `tools/stuffed build tbasic` (build.exp, 3 min 20 s on a loaded laptop): MACRO
  53A assembles BGBL, BRSYMS (universals), BCOM, BRTP (about 60 modules, each
  `NO ERRORS DETECTED`) and BDBG; LINK-10 makes BCOM.SAV and BRTP.SAV.
* `<SYSSUP>` made (`syssup.exp`, as OPERATOR, the `^E CREATE` way of
  progs/sail-t6/setup.exp, protection 777777), `BRTP.SAV` copied there,
  BCOM.SAV to `<SUBSYS>TBASIC.SAV` (both protection 777752).
* `@TBASIC`, `*DEMO/CO` compiles ("Done"); `*/SAV/BIN=DEMO` writes DEMO.SAV and
  DEMO.REL ("Core image saved"); compile errors are reported properly (it says
  `Illegal statement` for `A$=...` without LET: this BASIC wants LET).
* Compile-and-go (`*DEMO/G`, `/D`) ends "Unassigned JFN / Compiler system error
  in 400" and `RUN DEMO.SAV` ends `ILLEG INST 0 AT 600530`: both are the first
  call of the run-time package.

## The recipe (tbasic.run by hand)

RUNFIL not used, CREF not run (listings only).  MACRO: `BGBL_BGBL`,
`BRSYMS_BRSYMS`, `BCOM_BCOM`, `BRTP_BRTP`, `BDBG_BDBG`; `LINK10`
`/SYMSEG:HIGH,BCOM/G`, `SSAVE 0 500 BCOM.SAV`; `LINK10`
`/SYMSEG:HIGH/SEGMENT:HIGH/SET:.HIGH.:600000,BRTP,BDBG/G`, `START` (BRLOAD moves
the code from 400000 to 600000 and SSAVEs `BRTP.SAV` itself).  The XBRTP
(DDT-patch) copy of tbasic.run is not made.  LOADER 57 (`/S/1B/1H/600000H`, the
alternative in brtp.mac's comments) gives a BRTP.SAV with the code pages empty: not used.

## Edits

(Second round: none to the sources; third round: one, above.)  (KI10 stays 1: BGBL says `KI10== 1`; with 0 the KA10
branch needs `R.FIX`, which BCOM does not define, and the compiler uses the
KI10 `FIX` instruction only in the compiled program: not tried on the KA10.
Compiled programs use FIX for INT etc.: the simulated KA10 may trap it: untested
because BRTP does not start.)  Things of ours: `numtext.py` and `brtp.a5`.
**brtp.mac is an SOS-numbered file** (6637 of its 8636 lines begin with five
digits and a TAB: the archive copy lost the bit 35 that made them line numbers).
Sent as text, MACRO takes the digits for code (`?MCRNES`, thousands of U
errors).  `numtext.py` puts them back as words (digits, bit 35 on, TAB in the next
word, each numbered line starting a word); `build.exp` sends that as `a5`.
Not an edit of the source text.

BCOM has one assembly error that is in the source (`EXP %TIME.` in `R.TIME:RTP
TIME.`; BGBL's transfer vector list has `TIM.`, no `TIME.`): `?1 ERROR DETECTED`,
`%TIME.  UNASSIGNED` and LINK-10 says `%TIME. 0` undefined; harmless unless the
TIME statement is compiled.  The BRTP+BDBG link says `?LNKUGS 4 undefined global
symbols` and prints no names (BDBG alone: 23, all defined by BRTP); the 4 are not
identified (LNKUGS lists names only sometimes).

## The block, and what was found

`RUN DEMO.SAV` / `*DEMO/G`: the compiled program's first call is
`JSA 16,@762017` (INIT.): the transfer vector word is `JRST 600527`, and 600527
is the Z word of INIT. in BRTP.SAV's first code page, which is mapped
`R, CW, E` (`MEMSTAT`).  The JSA writes there (the first write to that page) and
continues at 600530.  Result: `ILLEG INST 0 AT 600530`.  Reproduced without
BASIC (GUEST, after `GET <SYSSUP>BRTP.SAV`):

    @DDT
    100/  JSA 16,@762017      101/  HALTF      100$G
     ILLEG INST 0 AT 600530

but it works if page 600 was written before (`600532/ HALTF` first: DDT's write
makes the page private; also `JSA 16,600527` after patching 600530).  A plain
`MOVEM` into the pristine page from another page works.  So: first write to a
copy-on-write page by an instruction whose execution then continues in that
same page fails on this monitor/emulator (KA10 + BBN pager emulation, the
"dirty page" area of the project).  Making every code page private first
(DDT loop of `AOS 0(2)`/`SOS 0(2)` over 600-626, then `START 167` with
`760061` set) moves the failure on to `ILLEG INST 1000602346 AT 602315`
(data executed after a return): not understood, perhaps a second problem
(JSA return linkage with the CW pages) or a consequence of the DDT start.
SSAVE flags 720600 instead of 520600 in BRLOAD (W): no change (`MEMSTAT`
still `R, CW, E`); reverted.

Smallest next steps: (1) find the 4 undefined globals (LINK10 map: `/MAP`
syntax not found; or load with LOADER `/S/1B/1H/600000H` and read the rel);
(2) ask whether the COW + JSA behaviour is a monitor bug (look at
the page-fault restart of JSA: the KA10 simulator changes AC before the store);
(3) if so, a workaround: have `RTGTCD` (bcom.mac, "THIS IS THE CODE WE ARE
INSERTING") or BRLOAD touch the pages (write each page's first word), a
small justified edit; (4) then run test.exp (written, not yet passing), and
time a benchmark (the TIME line `TIME: .325 SEC.` that every run prints).

## Install notes

`<SYSSUP>` does not exist on System C: `syssup.exp` creates it (OPERATOR,
`STUFFED_USER=OPERATOR STUFFED_PASSWORD=OPERATOR tools/stuffed session
progs/tbasic/syssup.exp`; it also installs `work/out/brtp.sav.a5` and
`bcom.sav.a5`).  For the userland rebuild: DLUSER/`mkmedia.sh`'s user list needs
`SYSSUP` (`u SYSSUP '' 1000 700000 8 777777`).  Use the `.a5` products:
`put work/out/X.sav` without `.a5` is the ITS format, a SAVE file sent that way is short.
A worker network that has been up a while and had a failed first telnet may refuse
every connection: `rt remove`, `rt make`, `rt up` fixed it.
