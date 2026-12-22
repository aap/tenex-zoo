# GUESTS

"GUESTS -- TO KEEP TRACK OF OUR VISITORS" (Hedberg, 10 Jun 1975): a service for the guest login of SUMEX: records the names of guests, with ^C and ^X handlers (PSI channels), waiting-messages; works with <SYSTEM>GUESTS.LOG (see GLUP).

* Source: `tenex/cusps/guests.mac`.
* Status: **WAITING-B1**.  The program uses the JSYS PSTIN (611), which System C
  (1.34) lacks, at line(s) 316, 323 of the source; STENEX 1.34 does not define it, so MACRO
  reports `PSTIN UNASSIGNED, DEFINED AS IF EXTERNAL` and LOADER stops with
  `?CANNOT FIND FILE FORLIB` (seen on MHALT, same pattern).  No substitute is invented here
  (work list item B1).  Everything else the program needs: <SYSTEM>GUESTS.LOG (see GLUP).
* Not built, no check.  The `build.rcp` is the intended recipe (as the siblings).

RESULT: BLOCKED (WAITING-B1: PSTIN)
