# RUNOFF 10(232), rebuilt from source: a seed (but a newer program than the installed one)

DEC's text formatter RUNOFF for TOPS-10 (a 10/50 program under PA1050):
`TITLE RUNOFF - PROGRAM TO FORMAT DOCUMENTATION - %10(232)`, R Clements /RCC/
CHP/PFC, 15 Jan 1975 (`RNFVER==10`, `RNFEDT==232`).  Command scanner (SCAN),
wild cards (WILD), HELPER, so a different, much bigger program than the old
RUNOFF V7 (prompts `INPUT FILE:`/`OUTPUT FILE:`) that System C has.

* Source: `tenex/deccusps/runoff.mac` (7605 lines).  `SEARCH JOBDAT,C,SCNMAC`
  (three universal files) and `.REQUE REL:SCAN`, `REL:WILD`, `REL:HELPER`.
  The work list said "10/50: PA1050; check with .TITLE".  Much more than a
  one-file build was needed; everything is from `deccusps/` (no other
  collection), and all of it built by MACRO 50 on 1.34:
  * JOBDAT, C, SCNMAC as universal files (`JOBDAT.UNV`, `C.UNV`, `SCNMAC.UNV`
    in GUEST's directory; MACRO 50 finds them there, not `SYS:`).  C and
    SCNMAC say `%.C==-3` makes them universals: `cdef.mac`/`sdef.mac`
    (ours, one line each) go in front (`*C_CDEF,C`).  JOBDAT.MAC (23-DEC-73,
    427(440)) has no universal mode: EDIT 1 (`edits.diff`): its `TITLE
    JOBDAT` (the user version) becomes `UNIVERSAL JOBDAT`.
  * `vrsn.mac` (ours): the source uses the macro `VRSN.` and the symbol
    `%%JOBD`, which only a JOBDAT newer than the 440 we hold defines (no
    source for it in any collection; searched).  `VRSN. NAME` = the version
    word `NAMEWHO,NAMEVER,NAMEMIN,NAMEEDT` as the `B2+B11+B17+` sum (what
    PIP's own `LOC 137` line does); `%%JOBD` is given JOBDAT's 427(440).
  * SCNMAC: **`scnmac.mac.1a` 7(105)**, not `scnmac.mac` (6(100)): SCN7A
    needs `FS.NCM`, `.CHAND` ...  Library SCAN: **`scn7a.mac` 7A(554)**
    (10 Dec 75 edits), not `scan.mac` 6(370)/7(541): RUNOFF's call of
    `.OSDFS` (edit 206) is only in 7A.  (I tried scan.mac 6(370) first: link
    ends with the undefined `.OSDFS`.)  WILD 7(311) `wild.mac`; HELPER as for CREF.
  * EDIT 2 (`edits.diff`): the three `.REQUE REL:...` lines are commented
    out, because LINK10 on TENEX has no device `REL:` (`%LNKNED Non-existent
    device REL:`); the modules are named in the LINK10 command instead.
* Recipe (`build.rcp`): MACRO 50 for JOBDAT, C, SCNMAC, HELPER (`C,HELPER`),
  WILD, SCN7A, RUNOFF (`VRSN,RUNOFF`); LINK10 `RUNOFF,SCN7A,WILD,HELPER/
  SYMSEG:HIGH/G`; `SAVE 20 677777 RUNOFF.SAV`.  Every assembly ended NO
  ERRORS DETECTED, the link with no undefined symbols.  About 160 s over the
  network; a second build in the same session needs `tools/clean.exp` (the
  intermediate files fill GUEST's quota).
* Check (`test.exp`): `rt.rno` with `.TITLE`, `.PAGE SIZE`, `.LEFT MARGIN`,
  `.CENTER`, `.PARAGRAPH`, text, `.NO FILL`; `RUN RUNOFF.SAV`,
  `RT.MEM=RT.RNO` (prints `RT 1 page`), TYPE of RT.MEM: the centred
  `RUNOFF CHECK`, the paragraph, the unfilled line.  PASS.  The `.TITLE`
  itself gives no visible line in the output without a header request
  (not explored).
* Comparison with the installed binary (`imsss/files/subsys/runoff.sav.2`):
  **a different program**: `RUNOFF V 7` (old DEC RUNOFF, 1724 non-zero words,
  `.JBVER` 7) against ours 10(232) (`.JBVER` 1000000232, 16799 words).  No
  code in common to compare.  Ours is a real upgrade (`.TITLE`, `.HEADER`,
  indexes, switches...); the commands differ (V7 asks `INPUT FILE:`, ours
  takes `OUT=IN`).  Ours has no help file (`SYS:RUNOFF.HLP` missing:
  `/HELP` says so).  Did not install over the installed one: the MANIFEST
  line installs it as `<SUBSYS>RUNOFF10.SAV`.

RESULT: DONE
