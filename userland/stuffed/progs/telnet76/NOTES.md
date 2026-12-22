# TELNET 3.6.03 (SUMEX/Hedberg, 8 Jul 1976), MACRO

Source: `tenex/cusps/telnet.mac.5` (`<SOURCES>TELNET.MAC;2`, 8 Jul 1976, Hedberg and
Cower; header says "User Telnet", edits to the 1974 Dodds TELNET).  The 1976
SUMEX descendant of the TELNET already installed (cusps/telnet.mac, 3.5 of 14
Jun 1974).  Built as `TELN76.MAC` (the six-character name).  Installed as
`<SUBSYS>TELN76.SAV`, beside TELNET.SAV.

## What distinguishes it from the installed TELNET 3.5 (from the edit history)
* Default escape character ^Y (the old ^Z was lost to the terminal); the start-up
  message says so (`... ^Y is TELNET escape.`).
* Default CLEAR.OUTPUT.BUFFER character ^N (^O was lost).
* LINE.BUFFER mode sends ^C down without a RETURN.
* The typescript file is no longer the default.
* SIBE at start-up to flush the greeting if you typed ahead.
* 8-bit binary mode fixed (27 Jun 1976); ACs cleared at start so ALIAS works (8 Jul 1976).

Recipe: `MACRO` (`*TELN76_TELN76`), `LOADER`, `SSAVE 0 777 TELN76.SAV`.
Build 44 s, `NO ERRORS DETECTED`, no undefined globals, no source edit at all.

## Check
From GUEST: `RUN TELN76.SAV`, `CONNECT BBN-TENEX` (the system's own host): NETSER
answers with a new EXEC job on TTY12; `SYSTAT` typed through the
connection lists job 1 (TTY12, not logged in) and job 2 (GUEST); ^Y, `QUIT` returns to the EXEC.
It prints `User Telnet 3.6.03 13-Jun-76.`

RESULT: DONE
