# GWATCH

"sits under sysjob and looks at people" (Hedberg, SUMEX, 25 Jun 1975): a
system job that every 30 seconds reads the monitor's job tables and appends a
record to `<ACCOUNTS>FIB.`: the time, idle, lost, I/O-wait, scheduler and
core time since the last record, then for each job its run time and login
directory and the name of the program it runs.

**How to use it.**  A background job for the operator: run it under SYSJOB
(`_ RUN <SYSTEM>GWATCH`, or a line in `<SYSTEM>SYSJOB.RUN`), or detached.
It cannot be stopped with ^C (it enables every capability it may have,
^C's too).  The records are 36-bit words; nothing on the system reads them.

* Source: `tenex/cusps/gwatch.mac` (199 lines).
* The GTBLT stand-in (work list B2): GTBLT (634) copies a whole monitor
  table; 1.34 has GETAB for one word.  `../../lib/gtblt.mac` (ours, from the
  JSYS's code in SUMEX's `swpmon.mac`) does it with GETAB a word at a time;
  `../../lib/gtbdef.mac` (`DEFINE GTBLT <JSR GTBLT.##>`) goes in front of
  the source, the routine is loaded with it.  The tables GWATCH reads with
  it (SNAMES, JOBDIR, JOBNAM, JOBRT) are all in 1.34's GETAB.  SPTIME, which
  it reads with GETAB, is not: SYSGT gives 0 and the lost time is nonsense.
* Edit (`edits.diff`): the job tables are `block 100` (64 jobs, SUMEX's
  number); 1.34 has 80 jobs (PARAMS.MAC `NJOBS==:^D80`), and GTBLT of a whole
  table wrote 16 words past `jobnam`, over the stand-in that follows the
  program: `ILLEG INST 777777000020 AT 2`.  The seven job tables become
  `block 120`.
* Build (`build.rcp`): no errors; about 40 s.
* Check (`test.exp`, GUEST): it runs 45 s (two rounds) without a fault; as
  GUEST it may not write `<ACCOUNTS>` and goes on quietly.  The session ends
  with it running; the next login logs the job out.  PASS.
* `oper.exp` and `oper2.exp` (OPERATOR, enabled): an empty `FIB.` made, GWATCH
  run 75 s, then the next session logs it out and finds a new version of
  `FIB.` with a page of records.  PASS.

RESULT: DONE
