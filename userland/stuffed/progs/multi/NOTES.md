# MULTI

"MULTI-FORK SUPERVISOR" (no author or date; a TENEX cusp of the 1973-75 type): lets one
terminal keep up to 15 inferior EXECs (and what runs in them) and switch
between them, like windows without the windows.

**How to use it.**  `@RUN MULTI`.  It prints `MULTI-FORK SUPERVISOR`, `TYPE ? FOR HELP` and
asks `FORK:`.  A positive decimal number n creates fork n (a new inferior EXEC, run from
`<SYSTEM>EXEC.SAV`, with the banner and the `@` prompt) or, if fork n exists,
resumes it with the terminal modes it had when it stopped.  The fork runs until it
halts; the EXEC command `QUIT` in the inferior EXEC halts it, and the
supervisor prints `FROM FORK n` and asks again: the fork is kept, with
everything it has loaded.  A negative number -n kills fork n.  `?` (two
characters, see below) prints a three-line help and the list `EXISTING FORKS ARE: ...`;
anything else not a number prints the list.  Control-C stops the whole job as usual.

* Source: `tenex/cusps/multi.mac` (about 150 lines).  **Its first line is
  `PRINTX <FILE PRSV.MAC REQUIRED>`**: it is the body of a program whose
  prefix, PRSV.MAC, is not in the collections (searched all of ext/).  What it
  needs from the prefix: `START` (the label of `END START`), the stack `P`,
  the accumulator name `AA`, `CALL`, `RETURN`, `PRINT <text>` and `QPASA`.
* `prsv.mac` (ours, in this directory, assembled first: `MACRO *MULTI_PRSV,MULTI`)
  is a **reconstruction**, guessed from the use: `SEARCH STENEX`; `P==17`, `AA==7`;
  `CALL`/`RETURN` = PUSHJ/POPJ; a stack at 700; `PRINT` = a string written with PSOUT after
  CRLF (so each message and the `FORK:` prompt begin on a new line: the program
  never prints a CRLF itself); `START` sets the stack and AC 5 (the source tests
  `JUMPL 5` for "restart").  `QPASA` is a guess too: it clears the terminal input
  buffer (CFIBF), used after errors and after a fork returns, so that
  type-ahead meant for the fork is not read as a fork number.  As the source
  uses it also between `BKJFN` and the `PBIN` that looks for `?`, the `?` must be typed
  twice (once ends the failed number and is thrown away, the next is read): that
  is a consequence of the guess, probably not the original's behaviour.  With
  QPASA doing nothing the supervisor looped printing the list forever after a `?`.
  The `PRINTX` message appears in the assembly twice (once per pass), harmless.
* Build (`build.rcp`): MACRO, LOADER, `SSAVE 0 777 MULTI.SAV`: no errors, no undefined,
  28-33 s.  No edits to `multi.mac`.
* Check (`test.exp`, 100 s): fork 1 is made, runs `DIRECTORY` of TECO, `QUIT`; fork 2 the same;
  fork 1 resumed (no banner) and used; `FROM FORK n` each time; the list
  `1 2`; `-1` gives `FORK KILLED`.  PASS.
* The inferior EXEC will not log out (`LOGOUT` says `[INFERIOR EXEC]`) and has no `POP`; `QUIT` is the way back.

RESULT: PARTIAL (builds and works with a reconstructed PRSV prefix; the original is lost)
