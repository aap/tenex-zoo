# JSYS catalogue across TENEX versions (companion to `jsys.json`)

`jsys.json`: 369 records, one per (number, name): 360 dispatch-table JSYSes of nine
monitors plus 9 names only in user-side STENEX files, with 1973 manual data, per-system
status, cited change notes and usage counts. Octal numbers. **E** = from files or
binaries, **I** = inference. Scripts: `/var/tmp/tenex-jsys/` (`build.py` and helpers).

## Where each mapping came from

| id | System | Basis | JSYSes in build | Mapping read from |
|---|---|---|---:|---|
| its | BBN 1.28, Nov–Dec 71 | source | 163 (+9 B only) | `tenex-its/parmac.mac` `JD` list. A = `parama` (IMPCHN), B = `paramb` (adds DSPCHN) |
| b129 | BBN 1.29 System B | **binary** | 171 | dispatch 1000–1777 of `tenexdlm/bmon.sav.2`, names from `prolog.mac.59` |
| a129 | BBN 1.29 System A, 12 Jun 72 | **binary** | 178 | `dlmtemp/amon.sav.6`, names from `prolog.mac.62` |
| sri133 | SRI-AIC 1.33.23 | source | 214 | `133-tenex/prolog.mac` with `params.ai` (SRIAIC, NETN) |
| bbn134 | BBN 1.34.00 System C | **binary** | 205 | `134-tenex/TENEX.SAV`, names from `PROLOG.MAC` `JDMAC` |
| sumex | SUMEX-AIM 1.31.82 | **binary** | 212 | `build-tenex/install/boot/tenex.sav` (Lars's build), `build-tenex/mon/prolog.mac;5` |
| imsss | IMSSS 1.31.32 | **binary** | 241 | `imsss/files/mon/amon.ims.32` ("IMSSS Tenex 1.31.32"), `prolog.mac.1` |
| foonex | FOONEX 1.34.58 (Symbolics) | **binary** | 233 | raw image `foonex/resmon.img.6`, `prolog.mac.120`, `params.sym.17` |
| aug135 | AUGUST (Tymshare F3, SRI-NIC) | source | 246 | `135-tenex/prolog.mac` with `params.nic` |

Every monitor defines its JSYSes as a `JD name,number` list in PROLOG (PARMAC
in 1.28; inside `DEFINE JDMAC` from 1.34). LDINIT turns it into `XWD FPC,.name`
at 1000+n, gaps `XWD FPC,UJSYS`. STENEX `DEFJS` (user-side) was used only to
name numbers and find renames. For all six binaries the non-UJSYS dispatch
entries equal the source `JD` list with the site's switches applied, exactly
(E). "JSYSes in build" counts every dispatch entry, stubs included.

## How the statuses were assigned

* `yes`: a `JD` entry outside any condition, with a real handler.
* `unimpl`: in the dispatch table, but the handler is a stub (E): 1.28 and
  1.29 B CRJOB/CSYNO/PSIN (`NIY` macro, `JSP 1,NIYET` + ASCIZ name, also
  confirmed in the words of bmon.sav.2); 1.33 CRJOB (`JRST UJSYS`, disabled 16 Dec 74);
  1.34 TNDBG (`TNTDMY.MAC`, `JRST UJSYS`).
* `no`: no `JD` entry, or only under `REPEAT 0` (listed in `notes`). CPRTF 33
  and CSYNO 72 are `REPEAT 0` everywhere. GFRKS 166 is `REPEAT 0` in BBN 1.34
  but present at SUMEX/IMSSS/FOONEX/AUGUST.
* `conditional:SW`: only under `IFDEF`/`IFN SW` (`!` = IFNDEF/IFE); `in_build`
  says whether that system's build has it (binary, or for its/sri133/aug135 the
  conditions evaluated against PARAMS by script, I). The parser counts angle
  brackets inside comments as MACRO-10 does in a body; otherwise the IMSSS list
  parses wrong (`;... Event>` closes a block).
* `local`: under the system's own site switch (IMSSS, SUMEX, SRIAIC), or in the
  SUMEX/IMSSS 600–677 group. All of these are present in the build.
* Alternative entries for one number (e.g. IMSSS 674 VKEEP/MPSPT) are resolved by the binary.

Site-local ranges (`local_groups`): Stanford 600 group (common SUMEX/IMSSS 607,
611–615, 625–634; IMSSS-only 600–677, 711–713: kiddie lab, audio, displays,
touch-tone); SRI-AIC's own 600–606 (other meanings at the same numbers); I4
(ILLIAC IV) 340–366 and SRI-ARC 401–434, never on in any build here; FOONEX's
TOPS-20 lookalikes in DEC's 500 block; AUGUST's TCP/Internet 736–757.

## Documentation tie-in

* `TenexJSYSMan_Sep73.gpt.txt`: 191 headed entries parsed (page marker, section,
  first sentence, ACCEPTS/RETURNS condensed to the first line per AC, skip,
  errors). FFORK 154 is in the index (§6 p.10) but its page is not transcribed.
* The 1973 manual already documents 1.31-level calls that 1.29 lacks: GFRKH/RFRKH/GFRKS,
  WAIT–SWTCH 306–320 (ESOUT, SPLFK, DELNF, JOBTM, …). It marks CRJOB and CPRTF
  "NOT IMPLEMENTED YET". In 1.29, PSIN, FFORK (page lost), MRPAC, TTMSG and
  EXEC are not covered.
* `134.DOC` supplied the 1.34 change notes: CRJOB, ATACH, ATI, SETNM, CRDIR/GTDIR,
  SIBE and the signal JSYSes. TENEX.CHANGES and 134-MESSAGES.TXT have no
  per-JSYS changes; they cover only the JSYS.MAC/SWPMON split. The Feb 72
  monitor summary and the 1977 Users Guide have no JSYS catalogue.
* Purposes for undocumented JSYSes come from handler or `JD` comments,
  with the file named in `purpose_source`. A few are marked "(I)", and 4
  STENEX-only names have none.

## Calling-convention changes found (38 notes, all cited in `changes`)

These matter most for "will this binary run there":

* **CRJOB 2** was never usable before 1.34. In 1.34 it is a different call
  from the 1973 manual's: 1/ flags, 2/ argument block, job number returned in 1.
* **CRDIR 240** went from "+1 always" to skip/non-skip in `<TENEX-132>`, Apr–Jun 74.
  1.34 accepts hashed passwords; GTDIR returns a 36-bit pointer.
* **ATACH 116**: new bits B1/B2 of AC2 in 1.34. **SETNM 210**: ordinary and Insist forms in 1.34.
* **TLINK 216**: bit 17 has different meanings at BBN/SRI (link-message
  control, Dec 73) and in later SUMEX (return link words, 1979).
* Same name at different numbers: SUMEX GTJFN has the long-form LLTBF
  extension. TTYOP is 670 at IMSSS and 677 at SUMEX. CNTSZ is 605 at SRI-AIC
  and 607 at Stanford. TYMOP and its group are at both 640–643 and 651–654 in
  FOONEX/AUGUST.
* Renames: REPTY became RLPTY (Tymshare, Feb 80). EXEC became MEXEC
  (SUMEX STENEX only).

## Usage statistics and the top 40

Sources: name tokens in the opcode field of 130 MACRO/FAIL files in `tenex/cusps`,
`151-exec`, `154-exec` (identical duplicates removed; six DEC-side files excluded:
macro.mac, macro.10x, sort, spell, sa10f, disfor; OPEN CLOSE SEND RECV STAT ABORT
CHANL not counted, DEC UUO collisions). Binaries: 34 programs (39 savesets) in
`bbn-tenex/files/subsys`, JSYS words outside symbol tables; none holds a JSYS
opcode table (longest run of adjacent JSYS words is 4), so none was excluded.

| # | JSYS | src files/uses | bins | # | JSYS | src files/uses | bins |
|---|---|---|---|---|---|---|---|
| 1 | 20 GTJFN | 87/354 | 22 | 21 | 220 ODTIM | 39/80 | 9 |
| 2 | 170 HALTF | 79/241 | 28 | 22 | 42 BKJFN | 38/108 | 14 |
| 3 | 21 OPENF | 76/260 | 22 | 23 | 167 DISMS | 38/114 | 13 |
| 4 | 224 NOUT | 75/326 | 19 | 24 | 107 RFMOD | 37/96 | 15 |
| 5 | 76 PSOUT | 74/678 | 22 | 25 | 63 GTFDB | 36/68 | 7 |
| 6 | 147 RESET | 69/121 | 15 | 26 | 11 ERSTR | 35/45 | 8 |
| 7 | 22 CLOSF | 64/259 | 18 | 27 | 200 GET | 35/52 | 7 |
| 8 | 51 BOUT | 58/446 | 23 | 28 | 13 GJINF | 33/90 | 8 |
| 9 | 53 SOUT | 58/524 | 18 | 29 | 41 DIRST | 33/76 | 7 |
| 10 | 30 JFNS | 53/180 | 11 | 30 | 153 KFORK | 31/62 | 8 |
| 11 | 56 PMAP | 52/242 | 19 | 31 | 152 CFORK | 31/48 | 8 |
| 12 | 50 BIN | 50/152 | 17 | 32 | 225 NIN | 30/43 | 10 |
| 13 | 74 PBOUT | 46/306 | 19 | 33 | 150 RPCAP | 30/53 | 7 |
| 14 | 126 EIR | 46/143 | 14 | 34 | 113 SFCOC | 29/66 | 15 |
| 15 | 131 AIC | 44/53 | 14 | 35 | 16 SYSGT | 29/108 | 13 |
| 16 | 23 RLJFN | 43/144 | 13 | 36 | 110 SFMOD | 29/96 | 13 |
| 17 | 24 GTSTS | 43/91 | 13 | 37 | 10 GETAB | 29/104 | 11 |
| 18 | 73 PBIN | 40/114 | 16 | 38 | 151 EPCAP | 29/52 | 6 |
| 19 | 125 SIR | 40/47 | 12 | 39 | 137 ATI | 28/60 | 10 |
| 20 | 136 DEBRK | 39/126 | 12 | 40 | 52 SIN | 28/61 | 8 |

One-line purposes are the manual's first sentences in `jsys.json`. All 40 are
`yes` at the same number in all nine systems (E).

## What each later system adds (built sets, E for binaries)

* **1.28 → 1.29 B** (+8): RWSET, GETNM, STPAR, CVHST, FLHST, STTYP, GTTYP, BPT.
* **B → 1.29 A** (+10/−3): E&S display 260–270 (DSPCHN) and GTDAL 305. The NIY CRJOB/CSYNO/PSIN are dropped.
* **1.29 A → SRI 1.33** (+45): GFRKH/RFRKH, STO, WAIT…SWTCH 306–320, JSYS traps
  TFORK/RTFRK/UTFRK, SCTTY, CFGRP, OPRFN, accounting 327–335, PTYs 360–363,
  IMP 750–753/766, DSKCV, plus SRI-AIC locals 600–606/630/770. It loses the display.
* **1.33 → BBN 1.34** (+2): SETER 336, TNDBG (stub). It drops the PTYs (I4SW-only
  at BBN) and the SRI locals. GFRKS stays `REPEAT 0`.
* **1.29 A → SUMEX 1.31.82** (+43): GFRKS, WAIT…SWTCH, OPRFN, DRMOP, PTYs + SIBF/SRUBA,
  SFPOS, the Stanford group 607–634, TYMNET 651–654, VKEEP/PRGE, IMP. It **lacks**
  TFORK/RTFRK/UTFRK, SCTTY, the 327–336 accounting JSYSes, STO, CRJOB and DSKCV.
* **SUMEX → IMSSS 1.31.32** (+44/−15): GFRKH/RFRKH, CFGRP, GFACC, PUP 441–443,
  the IMSSS 600–677/711–713 locals. It has no IMP (PUP instead), no CVHST/FLHST, no TYMNET, no ADVIZ.
* **1.34 → FOONEX** (+36/−8): GFRKS, PTYs/SIBF, TOPS-20 lookalikes 507–554, SFPOS,
  DELCH/IIT/GTBLT, TYMNET at 640–643 and 651–654, signals 730–733. No IMP in the Symbolics build.
* **FOONEX → AUGUST** (+25/−13): GTNCP/GTHST, TTXON, WHRUS, BLAST, TCP/Internet
  736–757 and IMP. It drops the TOPS-20 lookalikes.

## Not checked (see `gaps`)

FOONEX column = Symbolics build only; source-only columns not assembled; stubs
found only by the NIY / `JRST UJSYS` patterns; arguments not compared handler
by handler; 1.29 file-system JSYSes (binary only) not compared with the manual;
IMSSS SETNM/STNAM and SUMEX TLINK/CRDIR semantics not examined;
macro-generated JSYS calls missed in source counts.
