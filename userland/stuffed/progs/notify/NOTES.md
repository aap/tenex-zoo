# NOTIFY (1970)

"NOTIFY" (header: `31 OCT 70, 1730`, "LOAD AT 1000"; IMSSS copy of an early TENEX
operator program, author not named): sends a message to chosen terminals,
and keeps trying until each terminal's output buffer is empty.

**How to use it.**  `@RUN NOTIFY`.  It turns off the control-A, control-D and
control-X echo, enables all the capabilities it may (RPCAP/EPCAP), asks the system for
the number of terminals (SYSGT TTYJOB) and prompts `TTYS:` (`-1 FOR ALL`): terminal numbers in octal,
separated by commas, ended by RETURN (a bad number gets `?`).  Then `MESSAGE:`: type
the text, control-A deletes a character, control-X the whole text, control-D ends
it (at most 512 characters).  The program writes the message to each
terminal in pieces of 60 characters (SOBE: only when its output buffer is empty); a terminal
that is not ready is retried every tenth of a second, every minute the list
`WAITS: n n` of those still waiting is typed; when all are served it halts
back to the EXEC.  Writing to other users' terminals needs WHEEL
or OPERATOR capabilities; GUEST can name its own.

* Source: `imsss/files/sources/notify.mac.1` (174 lines, MACRO).  A newer, different
  NOTIFY of 1975 uses GTBLT (F16, not here).
* Files of ours: `notify.mac` is that file cut after `END` (the tape copy
  ends with a padding of NULs and high bytes that the FTP path rejects: "not a
  36-bit file"); `notsrc.mac` is `SEARCH STENEX` and `RELOC 1000`.
* Build (`build.rcp`): `MACRO *NOTIFY_NOTSRC,NOTIFY`; LOADER `NOTIFY$`;
  `SSAVE 0 777 NOTIFY.SAV`.  `NO ERRORS DETECTED`, no undefined, about 35 s.
* Why NOTSRC: the 1970 MACRO knew the JSYS names; the source has no SEARCH:
  20 `UNASSIGNED, DEFINED AS IF EXTERNAL` (PSOUT, SOUT ...) and LOADER's
  `?CANNOT FIND FILE FORLIB`.  `RELOC 1000` is the "LOAD AT 1000": the
  source puts its tables with `LOC 140` and returns to relocatable code,
  which LOADER 57 places at 140 as well: the program overlapped its data
  (EVEC = NLNS = 140 in DDT) with no warning.  The relocatable part now
  begins at 1140.
* Edit (`edits.diff`), one: `END` becomes `END EVEC`, so that LOADER records a
  start address (otherwise `@START`: `NO START ADDRESS`, and the saved file has no
  entry vector).
* Check (`test.exp`): the check's own terminal (TTY 11) is named, the text is typed and ended
  with control-D; the text comes back from the program on the terminal (a second
  copy after the echo of the typed one) and the EXEC prompt returns: the
  program halted.  PASS.  Not tried: two terminals, `-1` for all, the retry loop.
* Not compared with the installed IMSSS `notify.sav.1`.

RESULT: DONE
