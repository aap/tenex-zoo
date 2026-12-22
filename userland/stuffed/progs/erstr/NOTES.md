# ERSTR

"ERSTR" (no author or date, 25 lines): asks for an error number and prints the monitor's message for it (the ERSTR JSYS), or `ERSTR: Undefined error number.`

* Source: `tenex/cusps/erstr.mac`.
* Status: **WAITING-B1**.  The program uses the JSYS PSTIN (611), which System C
  (1.34) lacks, at line(s) 10 of the source; STENEX 1.34 does not define it, so MACRO
  reports `PSTIN UNASSIGNED, DEFINED AS IF EXTERNAL` and LOADER stops with
  `?CANNOT FIND FILE FORLIB` (seen on MHALT, same pattern).  No substitute is invented here
  (work list item B1).  Everything else the program needs: none.
* Not built, no check.  The `build.rcp` is the intended recipe (as the siblings).

RESULT: BLOCKED (WAITING-B1: PSTIN)
