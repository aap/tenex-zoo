# RUNDET

"TO RUN A DETACHED SYSTEM JOB WITH THE RIGHT PRIMARY IO" (no author, no date;
a small operator tool of the BBN/SUMEX family): starts a program as a detached
job, the way system jobs (SETTIM, BATCON, the spoolers) are started from an operator's
terminal, with the standard I/O designators of a job whose "log" terminal is the
system's.

**How to use it.**  `@RUN RUNDET`, answer `RUN FILE ` with the name of a .SAV (GTJFN,
confirm with RETURN; errors ask again).  The program sets the job's program name
from the file name (SETNM, in SIXBIT upper case), builds four instructions in
AC 10-13 (`GET`, `MOVEI 1,400000`, `GEVEC`, `JRST 0(B)`), finds through SYSGT/GETAB
the table `LOGDES` (the system's log terminal designator), detaches the job (DTACH),
sets its primary I/O to that designator (SPJFN) and jumps to the AC code,
which GETs the program into the fork and starts it at its entry vector.  The
terminal is free again (the connection you ran it from ends) and the job goes on detached.
`rundet.runfil` in the collection is the compiled RUNFIL command file, a binary: not used.

* Source: `tenex/cusps/rundet.mac` (`SEARCH STENEX`).
* Build (`build.rcp`): MACRO of RUNDET and of DETJOB (ours), LOADER, `SSAVE 0 777`
  of each: no errors, no undefined; 45 s.  No edits.
* `detjob.mac` (ours): writes `THIS LINE WAS WRITTEN BY A DETACHED JOB` to
  `DETDON.TXT` and logs its job out (LGOUT).
* Check in two parts, because the job takes the terminal's connection with it:
  `test.exp` runs RUNDET, names DETJOB.SAV and confirms (PASS: the answers were taken, the connection
  ended); `verify.exp` (a new session, a few seconds later) types DETDON.TXT:
  the line is there.  PASS.  (`tools/stuffed test rundet` runs only part 1.)

RESULT: DONE
