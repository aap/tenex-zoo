# SOS

"SOS SON OF STOPGAP": the line-numbered editor of DEC's 10/50 systems, in
its TENEX version (assembly switches `TENEX__1`, `PARCSW__1`, `BASIC__1`;
JSYSes for files and terminal, `STPAR` = JSYS 217).  System C has had SOS
as a binary from the IMSSS tape (`imsss/files/subsys/sos.sav.5`, "TENEX
SOS 7-JUN-74"); this is SOS built from source, a seed replaced.

* Source: `tenex/cusps/sos.fai` (8652 lines, FAIL).  The IMSSS tape has an
  older line-numbered copy (`imsss/files/sources/sos.fai.1`, 7514 lines).
* Build (`build.rcp`): FAIL 12; MACRO for JOBDAT; LOADER 57 `JOBDAT,SOS$`;
  `START` (GO: creation date, SEVEC of the entry vector, HALTF); `SSAVE 0
  777`.  About 90-110 s.
* Edit (`edits.diff`), one: the label `SEARCH` (the search command, `^SEARCH:`
  and its entry in the command table CMD2) becomes `SEARC`.  FAIL 12 (1976)
  has a `SEARCH` pseudo-op for universals, which takes the word in the table
  as a pseudo-op and stops with `SEARCH - NO ID`; the FAIL of 1974 that
  assembled SOS had none.  The block name in `BEGIN SEARCH` is harmless and
  stays.
* JOBDAT: SOS's EXTERNs are the old job-data names (JOBSA, JOBFF, JOBREL,
  JOBDDT, JOBSYM, JOBAPR, JOBOPC).  1.34's `<SUBSYS>JOBDAT.REL` (build-tenex)
  and our `../../src/JOBDAT.MAC` define only `.JBxxx`; LOADER then searched
  for a library and said `?CANNOT FIND FILE FORLIB`.  BBN's JOBDAT of 13 Dec
  1973 (Taft; the IMSSS copy `imsss/files/sources/jobdat.mac.1`) defines
  both forms; assembled and loaded first, no edits.
* Check (`test.exp`): a two-line file made with `COPY TTY:`, SOS on it (the
  banner `TENEX SOS  21-DEC-75`: the creation date GO set), `P` prints
  `00100 HELLO`, `00200 WORLD`, `I150` + `THERE` inserts, `E` saves; the
  EXEC's TYPE shows the three numbered lines in order.
* Not compared with the IMSSS binary (other source version).

RESULT: DONE
