# CREF 52(21), rebuilt from source: a seed

DEC's cross-reference lister (TOPS-10 "10/50" program, runs under PA1050):
reads the cross-reference file that MACRO writes with `/C` (the listing file
named in the command is, with /C, the raw cref data) and produces the
listing with the symbol cross-reference page.

* Source: `tenex/deccusps/cref.mac`, `TITLE CREF %51.(20)` but `VCREF==52`,
  `VEDIT==21`: **CREF 52(21)**, DEC's CREF with the TENEX-file-system
  changes (CP.OPN... COMPT., TENEX `<DIRECTORY>` names), HPW 12 Mar 74, edit
  21 (long Algol symbols, DGS 13 Mar 75).  (The work list says 51(20); the
  title line says so too, the version word does not.)  2153 lines.
  `STANSW==0`, `SEGSW==1`: two segments (sharable high segment); `TEMPC==1`.
  Needs HELPER (`.HELPR`, DEC's /H routine): `deccusps/helper.mac` and
  `c.mac`, as in arpanet-zoo's MACRO build.  No edits.  `imsss/files/sources/
  cref.mac.2` is the Stanford/FAIL-archive form of 51(20) with `STANSW==1`;
  not built.
* Recipe (`build.rcp`): MACRO 50: `HELPER_C,HELPER`, `CREF_CREF` (NO ERRORS
  DETECTED, 13 pages); LINK10 `CREF,HELPER/SYMSEG:HIGH/G`; `SAVE 20 677777
  CREF.SAV` (LINK10 not LOADER: `.REQUEST REL:HELPER`).  53 s.
* Check (`test.exp`): a 6-line program `crt.mac` (no SEARCH: MACRO 50 finds
  no STENEX.UNV, `?MCRCFU`, not needed) is assembled with `CRT.REL,CRT.LST/C_CRT.MAC`,
  `RUN CREF.SAV`, `CRT.CRL_CRT.LST`, TYPE of the result: listing with
  `SYMBOL TABLE` and the cross-reference page `A 2# 4 6`, `ALPHA 3 5#`,
  `B 2 4#`.  PASS.  (CREF deletes its input .LST; without an output name
  it prints on LPT: `[LPT: Busy-`.)  The output is identical, line for line
  but for the date, to that of the installed `<SUBSYS>CREF.SAV` on the same
  input (tried by hand).
* Comparison with the installed binary (`imsss/files/subsys/cref.sav.2`, read
  as .a5): **the installed one is another version**, 51(20) (`.JBVER` 5100000020 against
  ours 5200000021), entry 400010 against ours 400012, an SSAVE file against
  our SAVE: the images differ from the first code word on (cmpcore: thousands
  of words).  Ours is the newer program (edit 21), functionally the same on
  the check.  The source of the installed 51(20) is not in hand as a MACRO
  file (the IMSSS one is STANSW==1, which this binary is not).

RESULT: DONE
