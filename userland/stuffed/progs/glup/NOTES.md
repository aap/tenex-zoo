# GLUP

"GUEST LOG UPDATER" (edit by Hedberg, 27 Jun 1975, a SUMEX-style site
program): meant to be run every day (by a batch job or the operator's
timetable).  It asks the date (ODCNV) and does nothing unless it is Monday.
On Monday it looks for `<SYSTEM>GUESTS.LOG`; if there is one it is renamed
(RNAMF) to `<SYSTEM>GUESTS.OLDLOG` and `Guest log file renamed` is printed;
then a fresh `<SYSTEM>GUESTS.LOG;P777744` is created (a one-character file,
a space, in the protection that lets everyone append) which the system's guest
login code appends to.  All errors end quietly with RESET, HALTF.

**How to use it.**  `@RUN GLUP` as WHEEL/OPERATOR on Mondays; as an ordinary
user it stops at the first GTJFN that fails.

* Source: `tenex/cusps/glup.mac` (`SEARCH STENEX`).  Build (`build.rcp`): MACRO,
  LOADER, `SSAVE 0 777 GLUP.SAV`; no errors, no undefined; 26 s.  No edits.
* Check (`test.exp`), GUEST: runs, prints nothing, no `?`, the EXEC prompt.  PASS.
* Privileged run (not a `test.exp`; OPERATOR, `@ENABLE OPERATOR`, on the
  private network; the simulated date is Monday 22 Dec 1975): first run
  creates `<SYSTEM>GUESTS.LOG;1`; the second prints `Guest log file renamed`
  and `DIRECTORY <SYSTEM>GUESTS.*` shows `GUESTS.LOG;2` and `.OLDLOG;1`.

RESULT: DONE
