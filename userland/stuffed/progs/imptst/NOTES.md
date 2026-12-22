# IMPTST (Tomlinson/Lieb, 5 Apr 1975), MACRO

Source: `tenex/cusps/imptst.mac` ("IMP TESTER", R.S. Tomlinson 14 Sep 1972;
edits Burchfiel 1973, Tomlinson 1973-74, Lieb 5 Apr 1975 "correct PION not to
assemble for TENEX").  A diagnostic that exercises the 1822 interface of the
IMP: sends and receives messages in patterns (up to 4 links, RFNM wait, data
checking, summaries every 10 minutes), types `IMP TESTER`, asks its options,
and prints error counts.  It speaks to the interface with CONI/CONO/DATAI/DATAO
(user I/O, `USRIO` JSYS: WHEEL), so the system's network must be off.

Recipe: `MACRO` (`*IMPTST_IMPTST`), `LOADER`, `SSAVE 0 777 IMPTST.SAV`.
Build 39 s.  `NO ERRORS DETECTED`.

## Edit (edits.diff)
1. `BLOCK FOOF-.` commented out.  After the 16-word offset definitions
   (`PHASE 0` / `DLNK()` / `DEPHASE`) the source backs up the location counter
   with a negative BLOCK; MACRO 53A flags it (`A` error) and takes the line as
   if it were not there.  Commenting it out gives the same assembly (the
   sixteen words stay reserved: harmless) and no error.

## Check (test.exp), and why it stops short
Run as GUEST (no WHEEL needed up to that point): the program does `RESET`,
`SYSGT NETRDY`/`GETAB`, and says `NETWORK BEING USED BY SYSTEM.  RESET NETON
FIRST.` and halts.  That is what the real program does on a TENEX with its network on,
and the test expects it.  Its real function (sending test messages through
the IMP) needs `NETON` reset (OPERATOR, WHEEL), which cuts the very link
this session (and every build) depends on, so it was not run.  Not run as
OPERATOR: the first thing it checks is the network, so the result would be the same
message.

Difference from what is installed: nothing like it (a diagnostic for the
operator who has taken the IMP interface from the system).

RESULT: PARTIAL (builds with one edit; starts and correctly refuses with the network on; the IMP tests were not run, they would cut the network)
