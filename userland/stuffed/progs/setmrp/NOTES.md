# SETMRP

"SET MINIMUM CPU PERCENTAGE" (D. Murphy, 9 Apr 1971): the scheduler can
guarantee a job a minimum share of the processor; this operator tool sets
it.

**How to use it.**  `@ENABLE` (WHEEL or OPERATOR; the program tests the
enabled capabilities with RPCAP and otherwise says `MUST HAVE WHEEL OR OPERATOR
ENABLED.` and halts), `@RUN SETMRP`.  `JOB NUMBER:` (decimal), `DESIRED CPU
PERCENTAGE:` (0-99, anything else: `MUST BE 0-99.`), each ended with RETURN
(a bad number: ` ?` and ask again).  The program calls SJPRI with the job number in AC 1 and
the percentage in the left half of AC 2, and halts back to the EXEC; if SJPRI fails it prints
`SJPRI FAILED.`  It then tries to confirm with `SETMRP: JOB n, p` (see below).

* Source: `tenex/cusps/setmrp.mac` (`SEARCH STENEX`).
* Build (`build.rcp`): MACRO, LOADER, `SSAVE 0 777 SETMRP.SAV`: no errors, no
  undefined; 26 s.  No edits.
* Check (`test.exp`), GUEST: told `MUST HAVE WHEEL OR OPERATOR ENABLED.`, no `?`.  PASS.
* Privileged run (OPERATOR, `@ENABLE OPERATOR`, private network; not in a `test.exp`):
  job 2, 30 percent: accepted, no `SJPRI FAILED.`, back to the EXEC.  The
  confirmation line `SETMRP: JOB 2, 30` was **not** printed: the program writes it with SOUT to
  designator 400000 ("TTY 0 designator" in 1971), which on 1.34 is not the terminal; left as is.
  The effect on scheduling was not measured.

RESULT: DONE
