# _ (SYSJOB COMMUNICATOR)

`tenex/cusps/_.mac` (62 lines): "SYSJOB COMMUNICATOR".  A user types
`@_ text` (or runs it): it enables WHEEL (EPCAP), reads one edited line (PSTIN, break
on carriage return, 120 bytes), appends it to `<SYSTEM>SYSJOB.COMMANDS`, and restores
its capabilities.  The system job (the job that runs the operator's
background programs) reads that file for commands.  Its name is the underscore,
which is how the EXEC starts a program named `_`.

**How to use it.**  As OPERATOR or a WHEEL: `ENABLE`, then `SJ` and a SYSJOB
command (`STATUS`, `RUN <SYSTEM>NAME`, `KILL n` ...) and RETURN.  SYSJOB
takes it within 15 seconds; its answer comes on the operator's terminal.
(At SUMEX the command was `_`; BBN's EXEC 1.54 takes `_` for no command,
and `RUN <SUBSYS>^V_.SAV` is no way to call a program, so it is installed
as `<SUBSYS>SJ.SAV`.)

* Source: `tenex/cusps/_.mac`, sent as `UNDSCR.MAC` (the name `_` is no
  MACRO file name); installed as `<SUBSYS>SJ.SAV` (above).
* The PSTIN stand-in (work list B1): `../../lib/pstin.mac`, with the prefix
  `../../lib/pstdef.mac` (`DEFINE PSTIN <JSR PSTIN.##>`), loaded with the
  program.  The program has no stack: the JSR needs none.
* Edit (`edits.diff`), one: the source defines `OPDEF PSTIN [JSYS 611]`
  itself, which would undo the prefix's PSTIN: that line is commented out.
* Build (`build.rcp`): no errors; about 40 s.
* Check (`test.exp`, GUEST): `STATUX`, ^W, `STATUS`: the line shows
  `STATUX__ STATUS`; GUEST cannot write `<SYSTEM>SYSJOB.COMMANDS` and the
  program says `GTJFN: Old file required`.  PASS.
* `oper.exp` (OPERATOR): `ENABLE OPERATOR`, `_ STATUS`: the file is there,
  and gone 40 s later (SYSJOB took it).  PASS.  Without ENABLE it fails as
  for GUEST: the program's EPCAP may enable only what its fork may have, and
  EXEC 1.54 gives a program fork what the user has enabled (FORKS.MAC
  .EPCAP: for itself a fork's enabled set is ANDed with CAPMSK).  At SUMEX it
  enabled WHEEL for any user who had it.

RESULT: DONE
