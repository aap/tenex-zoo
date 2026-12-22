# SIGN

"S I G N   P R O G R A M" (Richard B. Wales, Sept 1974; tables from the Stanford 360/67; Hedberg May 1975): prints a message in large letters on the line printer (banner pages; several signs in succession; upper and lower case, digits, punctuation).

* Source: `tenex/cusps/sign.mac`.
* Status: **WAITING-B1**.  The program uses the JSYS PSTIN (611), which System C
  (1.34) lacks, at line(s) 85 of the source; STENEX 1.34 does not define it, so MACRO
  reports `PSTIN UNASSIGNED, DEFINED AS IF EXTERNAL` and LOADER stops with
  `?CANNOT FIND FILE FORLIB` (seen on MHALT, same pattern).  No substitute is invented here
  (work list item B1).  Everything else the program needs: a line printer (System C's LPT hangs: work list F17).
* Not built, no check.  The `build.rcp` is the intended recipe (as the siblings).

RESULT: BLOCKED (WAITING-B1: PSTIN)
