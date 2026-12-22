# SETTIM

"SYSTEM JOB TO SET TIME FROM NETWORK" (Geoff, Feb-Mar 1975, SETTIM and the
TELSER started combined; Hedberg, May-Jun 1975): run by the operator at system
startup, usually as a detached job, to set the clock when the machine comes up
without a date.

**How to use it.**  `@RUN SETTIM` (or detached at system startup, see RUNDET).  It
prints ` *** SETTIM HERE ***` (waits 30 s first if the job is detached, for the
network to come up) and enables its capabilities.  For each host in its list (SRI-AI,
BBN, ISI, UTAH-10) it opens the network connection `NET:<local>.<host>-15;T`
(the host's time server: socket 15), reads the time with IDTIM (the other end sends
the date and time as text) and prints `Time from <host> -> <time>`.  When it has some
times it averages them (with three or more, the one furthest from the
average is `thrown out` first); GTAD tells whether the clock is already set: if
not, STAD sets it to the average and the program prints `Time (...) set.`; if so
it says `Time ... averaged, but already set correctly.`  If no host answers it prints
` Trying ...` every few seconds; after 90 s it gives up only if someone
else has set the clock (`Couldn't find time but someone set it`), otherwise it tries
for ever.  When it is done it halts, or, if detached, starts `<SYSTEM>BATCON.SAV` (the
batch controller) with a small piece of code in the accumulators.  STAD needs
WHEEL or OPERATOR.

* Source: `tenex/cusps/settim.mac` (`SEARCH STENEX`).
* Build (`build.rcp`): MACRO, LOADER, `SSAVE 0 777 SETTIM.SAV`: no errors, no undefined; 27 s.  No edits.
* Check (`test.exp`): the banner and two or more ` Trying ...` (no host of this
  network offers the time service, so none answers: the simulated TENEX
  has its clock set and a time server would need a host of the real network); no
  error; then control-C.  PASS.  Not seen: a host answering; the setting of the clock.

RESULT: PARTIAL (builds and runs; time source not available on the simulated network)
