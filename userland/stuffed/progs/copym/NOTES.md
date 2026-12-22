# COPYM

"COPYM": copy many files, by names typed on the terminal or read from a file,
to another device (DECtape in its day: it clears the directory, estimates
the room, truncates names to 6.3; a save file from disk goes by GET and SAVE /
SSAVE so that an SSAVE file that cannot live on DTA becomes a SAV).  Header:
`2 APR 72, 1508`; `SEARCH STENEX` added 06MAR74 SRS.

* Source: `tenex/cusps/copym.mac` (582 lines).  `copym.runfil` in the same
  directory is not text (a binary, the packed words of a RUNFIL command file
  mangled by CR/LF conversion: `od` shows 0d 0a inserted at random); it
  could not be read, and the recipe is the plain one: MACRO, LOADER, SSAVE.
* Build (`build.rcp`): MACRO 53A, LOADER 57, `SSAVE 0 777`.  No edits.
  NO ERRORS DETECTED, no undefined.  29 s over the network.
* Check (`test.exp`): there is no DECtape; the output device is DSK:.  The
  output file gets the input's name AND, for a disk input with a fixed version,
  its version, and goes to the connected directory: a file of one's own directory
  is copied onto itself (`OPENF: File busy`).  So the check copies from other
  directories, typing `<SYSTEM>` (COPYM's "directory coming" input) and a name:
  `<SYSTEM>ERROR.MNEMONICS` (text) and `<SUBSYS>DELVER.SAV` (a save file: the
  GET/SAVE path through CFORK, SSAVE), each reported `(TO)` GUEST's
  copy, then DIRECTORY shows both and the copied DELVER.SAV is run (its first
  question).  `>>^Z` ends the names from the terminal.
* Comparison with the installed binary (`cmpcore.py`, new vs
  `imsss/files/subsys/copym.sav.1`): not identical.  Entry `JRST 400010` (high
  segment) against our 254000000142, a different layout (so addresses differ
  throughout: e.g. `201100000766` vs `201100001005`), 717 non-zero words read
  against 1249 (cmpcore warns that some IMSSS SSAVE files are not read right:
  the installed one holds its strings twice, so its directory is probably
  misread, and the count is not to be trusted).  Same dialog strings, same JSYS
  mix (CFORK, GET, SSAVE, RPACS, PMAP are in both): the same program family, built
  with a different loader/layout and from a source we cannot say.  Not
  identical, no claim beyond that.

RESULT: DONE
