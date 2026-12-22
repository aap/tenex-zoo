# RUNFIL

"COMMANDS FROM FILE PROGRAM - D. MURPHY  7 FEB 71" (edit `8 FEB 72, 1554`).
Asks `COMMANDS FROM FILE:` (a RETURN ends: output on the terminal; a comma:
`OUTPUT TO FILE:` follows), starts `<SYSTEM>EXEC.SAV` in a fork, and types
the file at it a character at a time (STI, waiting for the buffer to drain;
CR LF becomes CR; `^^` + a control character types it, `^^NNNN` waits NNNN ms);
at the end it prints `FINISHED.`.  It is what runs the userland rebuild
(`mksrc.sh` BUILD.CMD) on System C.

* Source: `tenex/cusps/runfil.mac` (276 lines), byte-identical to
  `build-tenex/install/sources/runfil.mac`, `SEARCH STENEX`.  (`runfil.mac.2`
  in cusps is the older one of 9 Feb 1971: no RFCOC, `MLON`; not built.
  `imsss/files/sources/runfil.mac.1` not built.)  `runfil.runfil` is binary
  garbage as `copym.runfil` (see COPYM): the recipe is the plain one.
* Build (`build.rcp`): MACRO 53A, LOADER 57, `SSAVE 0 777`.  No edits.
  NO ERRORS DETECTED, no undefined.  27 s over the network.
* Check (`test.exp`): the command file (made with COPY TTY:)
  `DIRECTORY RFT.CMD` / `TYPE RFT.CMD`: first run with the output on the
  terminal (EXEC banner, the directory line, the TYPEd file, `FINISHED.`),
  then with a comma after the file name and `OUTPUT TO FILE: RFT.OUT`: nothing
  comes to the terminal until `FINISHED.` (slow: about a minute under load;
  the check waits up to 240 s), and TYPE RFT.OUT shows the EXEC's output.
  Do not type anything on the terminal during the file-output run: it goes
  to the EXEC in the fork (and the terminal does not echo).  The whole check
  took about 2.5 minutes with other networks running.
* Comparison with the installed binary (`<SUBSYS>RUNFIL.SAV` =
  `build-tenex/install/subsys/runfil.sav`, read as .a5; `cmpcore.py`): the code
  and data from 140 to the program break (520) are IDENTICAL.  Differences, 91
  words: 20-32, 45-46, 116-133 (the JOBDAT-like words at the bottom of the
  page: the installed file is a SAVE with its own header, ours an SSAVE), 760,
  762 and 1233-1347 (past the break: what was left in the page's unused part:
  loader leftovers).  So the installed RUNFIL is this source built by the
  same MACRO/LOADER; ours differs only in the file format and the leftovers.

RESULT: DONE
