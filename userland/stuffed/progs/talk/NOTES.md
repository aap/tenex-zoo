# TALK

Untitled, undated, 8 lines, no author: a terminal test.  It reads characters
with PBIN and, for each rubout (DEL, 177), prints `XXX  `; any other character
is ignored (the terminal's own echo is all you see); control-Z (32) ends it
with HALTF.  Its use: show whether a terminal, or the path to it, sends a
rubout through to a program (the monitor passes DEL to the program in
a plain `RUN`).

**How to use it.**  `@RUN TALK`, type; every DEL gives `XXX`; control-Z to stop.

* Source: `tenex/cusps/talk.mac` (`SEARCH STENEX`).  Build (`build.rcp`): MACRO,
  LOADER, `SSAVE 0 777 TALK.SAV`; no errors, no undefined; 26 s.  No edits.
* Check (`test.exp`): types `ab` and two DEL bytes (0x7f, in the script itself), expects
  `XXX  XXX  `, then control-Z and the EXEC prompt.  PASS.  The monitor
  echoes the typed letters in upper case and `^Z` for the control-Z.

RESULT: DONE
