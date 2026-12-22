# FINGER (Ron, 30 Jul 1975), FAIL

Source: `imsss/files/ron/finger..1` (IMSSS tape, directory RON; "PROGRAM TO
PERFORM AS FINGER COMMAND AT AI PROJECT", version 1, 30 July 75, /RON), FAIL.
It reads the monitor's job data file `<SYSTEM>SYSDAT.PMAP` (DATSYS) with PMAP
for the time of a user's last logout and the per-job status strings (job, tty,
user, connected directory, subsystem, load averages, runtime), looks up the
JOBDIR table with SYSGT, and fetches it with GTBLT (JSYS 634).  Asks
"FINGER WHO?", takes a user name (recognition with altmode), and prints the
user's logged-in jobs and last logout time.

Recipe: `FAIL` (`*FINGER_FINGER`), `LOADER`, `SSAVE 0 777 FINGER.SAV`.  FAIL
12 builds it with no complaint after edit 1.  Build 33 s.

Source file: the tape copy carries a padding of NULs and high bytes after
`END GO`; the copy here (`finger.fai`) is cut after that line (as for NOTIFY).

## Edit (edits.diff)
1. `DLOGPG __ 100` -> `DLGOPG __ 100`: the source defines DLOGPG and uses
   DLGOPG (twice): FAIL says `UNDEFINED VALUE AFTER_`.  A typo of the 1975 source
   (it was evidently never assembled in this form).

## Check (test.exp)
The program starts and says `CAN'T GTJFN DATSYS FILE` / `GTJFN: Old file
required`: System C has no `<SYSTEM>SYSDAT.PMAP` (an AI/SUMEX file made by their
monitor), and its monitor has no GTBLT (JSYS 634) either (work list B2:
GTBLT -> GETAB).  So the program's own function (what it prints for the
logged-in jobs) cannot be shown.

WAITING-B2: where GTBLT is used: the single `JSYS 634` in `NONREC`, to fetch the
JOBDIR table (job -> logged-in directory number), and the whole data file
SYSDAT.PMAP (logout times, job strings) that only the SUMEX/AI monitor keeps.
A GETAB substitute would give the first, not the second: a FINGER for System C
would need the job strings made from GETAB tables, a different program.

Difference from the installed system: System C has no FINGER (its EXEC's
SYSTAT lists jobs); this is a 1975 IMSSS port of the AI project's FINGER.

RESULT: PARTIAL (builds with one edit; starts; function needs SYSDAT.PMAP and GTBLT: WAITING-B2)
