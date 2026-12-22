# PIP 33A(132), rebuilt from source: a seed

DEC's Peripheral Interchange Program for TOPS-10, a 10/50 program run under
PA1050.  Copies, lists (`/L`), deletes files (`dev:file`, `OUT_IN` command
syntax).

* Source: `tenex/deccusps/pip.mac`, `TITLE PIP V.033A(132)`, VJC/PMH/AK-DAG/DMN
  8 Apr 1974 (`VPIP==33`, `VUPDATE==1`, `VEDIT==132`).  4920 lines.  The
  source has TENEX features of its own (`SEARCH STENEX` at GETT10: TENEX
  directory names `<DIR>` -> numbers).  `pip.ctl` (DEC's build) is a plain
  `.LOAD /COMPILE PIP.MAC` + `.SSAVE`: no `.REQUEST`.  No edits.
* Recipe (`build.rcp`): MACRO 53A `PIP_PIP`, LINK10 `PIP/G`, `SAVE 20
  677777 PIP.SAV`.  **MACRO 53A, not MACRO 50**: MACRO 50 does not find
  STENEX.UNV (`?MCRCFU CANNOT FIND UNIVERSAL STENEX`), 53A does.  Output:
  `%1 WARNING GIVEN`, `NO ERRORS DETECTED`: the warning is a `Q` at DISPTA+13
  (`DISP ),0`, line 1895 of the source: a DEC macro call with an unmatched
  parenthesis, as in DEC's source; left alone).  Two segments, high segment
  to 410067.  49 s.
* Check (`test.exp`): `COPY TTY:` makes PIPA.TXT (two lines); `RUN PIP.SAV`:
  `PIPB.TXT_PIPA.TXT` (copy), `TTY:_PIPB.TXT` (the two lines come back),
  `TTY:_DSK:*.TXT/L` (listing: PIPA, PIPB, `Total Blocks 02`), `DSK:_PIPB.TXT/D`
  (`Files deleted: PIPB.TXT, 01 Blocks freed`), listing again without PIPB;
  the EXEC's DIRECTORY agrees.  PASS.  (Wild cards in the name part of a
  /L pattern other than `*.TXT` gave `PIP command error`: `DSK:PIP*.TXT` not
  accepted; `X.TXT/D` without `DSK:_` also is an error.  TTY output line ends
  show as `^_` in the log.)
* Comparison with the installed PIP (`imsss/files/subsys/pip.sav.1`, as .a5):
  **installed is another version**: `.JBVER` 33(2)260 ("33B", edit 260),
  ours 33(1)132.  Same entry (400010) but the images differ throughout
  (6551 words): different code, as 33B has the later edits (and its own
  SSAVE format); no source for 33B in hand (`pip.old`, `pip33*.doc/rnd` in
  deccusps not examined as sources).  Ours is the 33A source we hold and
  behaves the same on the check lines.

RESULT: DONE
