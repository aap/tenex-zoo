# SHALT

"READS THE HALT FILE" (Hedberg, 25 Jun 1975; edit by Cower, 5 Aug 1975): the system
job half of the scheduled-halt mechanism.  It maps `<SYSTEM>DOWNTIME.` (written by
MHALT: 3-word entries, down time, up time, flags with the reason code in the low 4 bits;
entries with the cyclic flag are the same hour every week and are converted to
absolute times, ODCNV/IDCNV), sorts them, finds the next halt (merging overlapping
ones), and tells the monitor with `HSYS` (AC 1 start, AC 2 end, AC 3 reason code).  No usable
halt: `*** No useable halt on the file`.  Meant to be run from the system job
at startup or periodically, and loaded together with MHALT; "to load and save only SHALT
(for SYSJOB) set the entry vector to 140".

**How to use it.**  Not here: HSYS schedules a halt of the system.  As GUEST (no
`<SYSTEM>DOWNTIME.` file, no WHEEL) the program stops at its first failing GTJFN.

* Source: `tenex/cusps/shalt.mac` (`SEARCH STENEX`).  `INTERN STAR`.
* `shalts.mac` (ours): an entry vector for SHALT alone (`EVEC: JRST STAR / JRST STAR`,
  `END EVEC`, as NOTIFY's), because SHALT's `END` has none and without it the saved
  file starts at the wrong place (`ILLEG INST 0 AT 1`).
* Build (`build.rcp`): MACRO of both, LOADER `SHALTS,SHALT$`, `SSAVE 0 777 SHALT.SAV`: no errors,
  no undefined; 37 s.  No edits.
* Check (`test.exp`): `RUN SHALT.SAV` as GUEST stops with `ILLEG INST 0 AT 156`, the `0`
  after the GTJFN of `<SYSTEM>DOWNTIME.` (no such file), so nothing is scheduled.  PASS.
  Never run it as OPERATOR: with a DOWNTIME file it would call HSYS.

RESULT: PARTIAL (builds; only the refusal was checked, by design)
