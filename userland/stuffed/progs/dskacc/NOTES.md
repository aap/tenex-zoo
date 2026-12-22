# DSKACC

"DSKACC - totals storage by default account" (Michael A. Heathman, SUMEX, May 1975): asks for an account name (terminal in raise mode, ends at a space) and an output file, then lists every directory whose default account is that, with allocation, number of files and pages, and totals.

* Source: `tenex/cusps/dskacc.mac`.
* Status: **WAITING-B1**.  The program uses the JSYS PSTIN (611), which System C
  (1.34) lacks, at line(s) 33 of the source; STENEX 1.34 does not define it, so MACRO
  reports `PSTIN UNASSIGNED, DEFINED AS IF EXTERNAL` and LOADER stops with
  `?CANNOT FIND FILE FORLIB` (seen on MHALT, same pattern).  No substitute is invented here
  (work list item B1).  Everything else the program needs: GDACC, GTDAL (check against 1.34); an UACHK fork.
* Not built, no check.  The `build.rcp` is the intended recipe (as the siblings).

RESULT: BLOCKED (WAITING-B1: PSTIN)
