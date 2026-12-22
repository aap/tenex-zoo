# CCL / COMPILE V22(143)-4, rebuilt from source: a seed

DEC's CCL control cusp "COMPILE V22 -- CCL CONTROL CUSP" (compile, load,
execute, debug user programs: it runs MACRO/FAIL/FORTRAN, LINK10, the
program), Weiher (Stanford AI)/Clements/RCC/PMH/NGP/DMN, with BBN's TENEX
changes (`TENEX==1`, `LINK10==1` at the top of the source: "assembly at BBN").
It starts at `<SUBSYS>CCL.SAV`; EXEC 1.54 has no COMPILE/LOAD/EXECUTE
commands of its own (`@EXECUTE ?`), so it is run as `RUN CCL.SAV` and takes
`.COMPILE ...` lines.

* Source: `tenex/cusps/ccl.mac` (= `build-tenex/install/sources/ccl.mac`,
  byte-identical), `<CLEMENTS>CCL.MAC;6` 29-JAN-74, `VCOMPIL==22`,
  `VEDIT==143`, `VCUSTOM==4`.  (The work list says V22: that is it; the DEC
  `deccusps/compil.mac` 22B is another source, not built.)  3839 lines,
  `SEARCH STENEX`, `PURESW==1` (two segments).  No edits.
* Recipe (`build.rcp`): MACRO 53A `CCL_CCL` (NO ERRORS DETECTED, 9K core),
  LINK10 `CCL/G`, `SAVE 20 677777 CCL.SAV`; no undefined globals.  LOADER 57
  does not do: `?CANNOT FIND FILE FORLIB` (it lacks JOBDAT's `.JBxxx`
  globals; LINK10 finds JOBDAT itself, and the source says LINK10 is meant).
  47 s.
* Check (`test.exp`): `RUN CCL.SAV`, `.COMPILE CCLT.MAC` (a six-line TENEX
  program with `PSOUT`): `MACRO:  CCLT`, `EXIT.`, CCLT.REL exists; `RUN CCL.SAV`,
  `.EXECUTE CCLT.REL`: `LINK:   Loading`, `[LNKXCT CCLT Execution]`,
  `CCL TEST OK`.  PASS.  **Not working, same in the installed binary**:
  compile and load in one command (`.EXECUTE CCLT.MAC`, `.LOAD CCLT.MAC`): after
  `MACRO:  CCLT` the job dies with `? ILLEGAL INSTRUCTION 256000000013 AT
  USER 700174` (an XCT, in PA1050's pages; not investigated: it is the
  chain from MACRO's exit back to CCL).  Reported for whoever works on PA1050.
* Comparison with the installed `<SUBSYS>CCL.SAV` (`build-tenex/install/subsys/ccl.sav`,
  read as .a5): **same version** (`.JBVER` the same), same entry (401552);
  the code and data from 140 to 1332 and the whole high segment are identical
  but for three JOBDAT words (400000, 400002, 400007: `.JBHSM`-like pointers
  the loader sets).  Different: the symbol table (ours starts at 1633, the
  installed at 1333: a newer JOBDAT.REL on this system, 43 words longer) and
  JOBDAT words 20-22, 44, 75, 115-121, 133 (symbol pointers, breaks).  So the
  installed CCL is this source built by the same tools, as far as can be seen.

RESULT: DONE
