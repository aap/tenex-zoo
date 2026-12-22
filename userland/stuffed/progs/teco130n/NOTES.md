# TECO 1.30 of 1977 ("NTECO", SUMEX / USC-ECL), copy-on-write SSAVE

The SUMEX-AIM descendant of BBN's 1.30; banner `Sumex-AIM TECO 10.30`.

* Source: `tenex/other/teco/nteco-130.mac`, 4911 lines (CR LF), top edit of
  Lederberg, 19 Sep 1977 ("Fixed the control bits for SSAVE to specify
  copy-on-write!"; "Fix SSA.D bug and remove tail garbage"; ILOAD; GOCCL fix;
  OPNAP/OPNWR/OPNRD fixes).  Below it: USC-ECL V1.30.08 (Wiedel, May 1977,
  DRS mod: file modes reset on exit, DO running TECO), SUMEX edits by Smith
  (Jan-Feb 1976: new `;*x` information commands: date and time, user,
  output file; MOVE/MOVEI bug at STOCOC+5), a block "FIXES ADDED FROM BBN
  [6]" (Plummer's edits 94-99), and below that the whole 1.30 history of
  `../teco130` back to edit 77.  Smith's own 1975 changes: `ET`, `EH` (error
  message length, as DEC's TECO), error messages for "number only" errors
  (macro `UERR`), 1^F default, `;H` restores the file mode and terminal state.
* Recipe: as `../teco129` (MACRO, LOADER, `SSAVE 0 777 TECO.SAV`).  Build
  56 s.  Check: as 1.29.  PASS.

## Edits (`edits.diff`), two, both for MACRO 53A

The unedited source gives `%3 WARNINGS GIVEN` (macro-argument problems in
the source's own `UERR` error messages) and, worse, swallows code:

1. `DQE:` (the `"` command): `UERR ^D40,"- command must have argument.` has an
   unbracketed argument that starts with `"`; MACRO takes it as a quoted
   string that runs on until the next `"`, which is in the comment of the
   routine `NOGO` further down.  The listing showed the macro call eating
   `DQUOTE`'s whole body.  Fix: `<"- command must have argument.>`.
   (The assembly of the unedited file nevertheless said only "NO ERRORS": the
   conditional commands `"G "L "N "E "C` would have been broken or missing.)
2. `GRTH:` (the `>` command): `UERR ^D38,> and no preceeding <.;NO` : the
   argument starts with `>`, and `;NO` is a comment.  Replaced by the macro's
   own expansion written directly with `ASCIZ\...\`:
   `UUOERR [^D38,,[ASCIZ\> and no preceeding <.\]]`.  (The text of the message
   is the same minus the stray `;NO`.)

With both: `NO ERRORS DETECTED`, no warnings, 9K core.  The third warning
(`UERR ^D40,<Illegal character after ">`, in DQE+14, where `">` ends the
argument early) goes away with edit 1 by itself.

## What distinguishes it for a user

Everything of 1.30 (see `../teco130/NOTES.md`) plus: `ET`/`EH`, the `;*`
information commands, ILOAD, file modes restored on exit (DO), and (the
1977 fix) SSAVE saves with copy-on-write access (a TECO with Q-registers
loaded, as RD, can be run by several jobs).  The banner says Sumex-AIM
10.30.  It is a SUMEX-AIM variant (SUMEX/ECL patches), so it is the one for a
site that wants those; the BBN-lineage `teco130` is the plain one.

RESULT: DONE
