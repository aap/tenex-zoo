# PCSAMP

"PCSAMP" (J. Burchfiel, 10 Jan 1972, BBN): a program-counter sampler, the
poor man's profiler of TENEX.  It runs another program as its inferior fork
and, every INTERVAL milliseconds of that program's run time, reads its PC (RFSTS)
and stores it; at the end it tells in a file where the program spent its time.

**How to use it.**  `@RUN PCSAMP`.  Questions: `PROGRAM TO BE SAMPLED:` (a
.SAV file, GTJFN, confirm with RETURN), `FILE TO STORE SAMPLE PCS:` (a new
file, confirm), `SAMPLING INTERVAL (MSEC) =` (decimal).  The program is loaded into
an inferior fork and started at its entry vector.  Sampling goes on (up to 10000
samples) until the program stops or you type control-Z (`SAMPLING MAY BE FINISHED
BY CNTL-Z`); the supervisor then freezes the fork, sorts the samples and prints
`n (DECIMAL) PC SAMPLES`, rings the terminal and writes the file: date, the program,
the interval, the number of samples, the program's run time in ms, the
percentage in user mode, and the table `LOC INST SAMPLES PCT` of
each distinct PC with the instruction found there (the fork's page is mapped
read-only to read it; `#` marks a sample in monitor mode, accepted only
at a JSYS), twice: sorted by location and sorted by number of samples.  Then it kills the fork.
(`pcsamp.runfil` in the collection is a compiled RUNFIL command file, a binary: not used.)

* Source: `tenex/cusps/pcsamp.mac` (`SEARCH STENEX`).
* Build (`build.rcp`): MACRO of PCSAMP and of SPIN (ours); LOADER, `SSAVE 0 777` for
  each.  No errors, no undefined; about 50 s.  No edits.
* `spin.mac` (ours): `LOOP: AOS COUNT / JRST LOOP`, the program to watch.
* Check (`test.exp`, 100 s): PCSAMP is told SPIN.SAV, `SPIN.PCS`, 20 ms; after 12 s of sampling control-Z; then TYPE of the file:
  heading with SPIN.SAV, the interval, about 120 samples, 100 percent user mode, the table
  with `000141  350000,,000143` (the AOS) and the two sort labels.  PASS.  The loop's other
  instruction is shown at 140 with `#` (the sample-PC back-up of the program makes the JRST
  appear as the instruction before; the `RESET`).  Odd but the program's own behaviour.

RESULT: DONE
