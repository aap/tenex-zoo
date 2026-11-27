# TENEX monitor sources and binaries: version history

What monitor source and binary sets exist under `tenex`, how old
they are, and how they relate, so you can pick the best source for a given
binary.

**E** = established from the files (header lines, SVNM values, banners in
binaries, diffs, build files), or one of this week's reproduction results.
**I** = inference. Line counts are LF counts after removing NULs and CRs.
"Δ" means the number of changed lines from `diff` (`<` plus `>` lines).
Version numbers are written as SVNM = `^D13323`, which means 1.33.23.

---

## 1. Collections at a glance

| Collection | Site / system | Monitor version (source) | Dates in headers | Build / assembler | Binaries held | Notes |
|---|---|---|---|---|---|---|
| `tenex-its/` | BBN, System A and System B | **1.28**. `parama.mac` = `BBN-TENEX 1.28, SYSTEM-A`, `paramb.mac` = `SYSTEM-B`, `SVNM==^D128` (E) | 23 Apr 71 – 3 Dec 71. Monitor files carry a single DLM-style first line `;22 NOV 71, 1804:`; file-system files carry a `BEGINP name R.S.TOMLINSON date` line | Monitor group in MACRO. File-system group in **FAIL**: `BEGINP` blocks, `_`/`__` assignments, `fssysa.mac` = "FILE SYSTEM ASSEMBLED FOR BBN SYSTEM A" (E) | none (the tape is `tenex-its.tap`) | `*.collec` are concatenations: `sys.collec` = SWPMON+MON+JSYS+GTJFN+POSTLD, `disk.collec`, `i{o.collec`. **Exception**: `stenex.mac` is `<SUBSYS>STENEX.MAC;57 22-Mar-76`, a 1976 file (E) |
| `tenex/128-tenex/` | same | same | same | same | – | **Byte-identical to `tenex-its/`** (`diff -rq` is empty). The "128" name is right (E) |
| `bbn-tenex/files/tenexdlm/` | BBN TENEX **1.29**, System B build (and System A command files) | `params.a.6/.a.7` = `BBN-TENEX 1.29, SYSTEM-A`, `params.b.4` = `SYSTEM-B`, SVNM 129 (E) | 8 Jun 71 – 9 Jun 72 (DLM-style first lines) | `macmon.a.4` / `macmon.b.5` (MACRO) produce LDINIT/POSTLD/MON/SWPMON `.ARL`/`.BRL`. `lod10x.a.22` / `lod10x.b.19` (LOADER) load `FILE.ARL`/`FILE.BRL` as one module. `macutl.a.1` does the utilities (E) | `bmon.sav.2`, `rlrmon.sav.129`, `monsyms.tbl.129`, `bugtable.img.129`, `file.brl.1`, `ldinit/mon/swpmon/postld.brl.1` | `file.brl.1` is a single REL module named `FILE` with a 2-word name block, unlike the 1-word blocks of the MACRO output (E). That it came from FAIL is I |
| `bbn-tenex/files/dlmtemp/` (= `dlm%temp`, a symlink) | BBN 1.29 **System A**: Telefile DC10 disk plus Bryant drum (`macmon.a.1`: `…DC10PK,DSK,DRMBRY`) | `params.a.2`: 1.29 System A (E) | newest 12 Jun 72 1855 (`prolog.mac.62`) | MACRO, two-segment scheme (`TWOSEG SWPMA0`, `USE`/`SWAPCD` macros, `POSTLD` BLTs SWPMON down at SYSG0). The file system is the 22-module library `filsys.arl.1`, loaded with `/1H` (E) | `amon.sav.3–6`, `filsys.arl.1`, `ldinit.arl.3`, `mon.arl.2`, `swpmon.arl.3`, `swpmon.8.1`, `postld.arl.2` | `filsys.arl.1` modules: FILEDE DEVICE DIRECT FREE FUTILI GTJFN IO JSYS LOOKUP DECTAP DISC DISPLA FILINI FILTTY LINEPR MAGTAP NETWRK NIL PLOTTE PTP PTR STRING (E). These are the module names of all later releases |
| `bbn-tenex/files/subsys/` (= `subsys10x`) | BBN programs | – | `mini-dump.listing.1` = "MINI-DUMP TAPE # 1 SYS FILES AS OF TUESDAY, 13-JUN-72 1834" | – | 39 savesets, e.g. `texec.sav.2` (EXEC 1.28 test copy), `macro.sav.6`, `loader.sav.34/35` | Three listings exist: subsys 1834 (SYSTEM 45 files, SUBSYS 84 files), dlmtemp `.1` 1844 (SUBSYS 85 files, plus `DLM/TEMP` with `AMON.SAV;6` = 142 pages), dlmtemp `.2` 1855 (cut short). `<SYSTEM>` holds `MONSYMS.TBL;129`, `BUGTABLE.IMG;129`, `EXEC.SAV;145-147`, `STENEX.MAC;29-31` (E) |
| `tenex/133-tenex/` | **SRI-AIC** (not SUMEX). `sysnam.mac`: `SRI-AIC Tenex`, `params.ai`: `SYSNAM 'SRI-AI'` | `versio.mac` SVNM `^D13323` = **1.33.23** (E) | base files to 7 May 75 (Lynch, Untulis, Kremers…). Some added files go to 12–16 Dec 75 | `assaic.cmd`: LINK-10 plus MACRO `/COMPILE`. Everything is MACRO, `.REL` (E) | – | **Mixed set** (E, from git history and `cmp`): the first commit (2018-01-18) holds SRI-AIC 1.33. Commits "133-TENEX was incomplete. Fixing" and "Forgot a few more" added `acctjs devjs filejs jobini jobzro log2js logjs monjs stenex storag sysini signal ssasrv plotte`. Eleven of them (acctjs devjs filejs jobini jobzro log2js logjs monjs stenex storag sysini) have **text identical to `134-tenex/`** (ignoring NUL padding). They are 1.34 modules: 1.33 still has `jsys.mac` and `swpmon.mac`, while `filejs.mac` begins from `<133-TENEX>JSYS.MAC;241` (2 Jan 75). `ssasrv.mac` is an IMSSS `<133-SUB>` file of 27 Jul 77. `dsk.mac` = `mdsk.mac` and `dskpak.mac` = `mdskpa.mac` (identical) |
| `tenex/134-tenex/` | **BBN 1.34 release**, `BBN-SYSTEM-C` (`PARAMS.MAC` = `PARAMS.C`) | `VERSIO.MAC` SVNM `^D13400` = **1.34.00** (E) | to 17 Dec 75. The newest edits sit in `<135-TENEX>` working files (Rosenberg, Plummer, Allen) | LINK-10 plus MACRO (`LOD10X.RUN`, `ASSCL.CMD`) | `TENEX.SAV`: banner `BBN-TENEX 1.34.0, BBN-SYSTEM-C` (E) | `134-me.txt`: Allen, **23 Dec 1975, "Release of Tenex 1.34"** to TENEX-SITES, files in `[bbn]<134-tenex>` (E). So the `<135-TENEX>` edits of Nov–Dec 75 belong to preparing the 1.34 release, not to a separate 1.35 (I). No SWPMON: it is split into SYSINI/JOBINI/JOBZRO/FORKS/…JS files (E). `pup*.mac` are PARC (Taft) 1976–81 additions |
| `tenex/135-tenex/` | **Tymshare/SRI "AUGUST" monitor for the Foonly F3**, site file `params.nic` = `SRI-NIC (F3 WITH ARPANET AND TYMNET)` | `versio.mac` SVNM `^D10901` "Updated version number HWM, 14-Jul-82" (E). What that number means is unclear (I) | to 12 May 82 (`<AUGUST>`, `<ISI-TENEX>`, `<EDCMON>`). Bases go back through `<FOONEX>` 1980–81 | MACRO | – | `read-me.txt`: "super-set of TENEX-135 … enhancements made by TYMSHARE for an F3 Foonly", with TCP from BBN, ISI and SRI-CSL (E). **Not a SUMEX or BBN 1.35 tree** (E) |
| `tenex/151-exec/`, `154-exec/` | BBN EXEC | 151: `<N-EXEC>` to 1 Oct 73. 154: `<EXEC>` to 16 Dec 75 (E) | – | MACRO | – | 1.54 went out with the 1.34 release (E, from `134-me.txt`: "A new version of the Exec is also being released") |
| `build-tenex/mon/` | **SUMEX-AIM** (`sysnam.mac`: `SUMEX-AIM Tenex`) | `versio.mac;13182` = **1.31.82** (E) | to 21 Jun 77 (Sweer). Base `<TENEX-131>` Jan 73, `<TENEXDLM>` Aug 72 | `ass10x.smx`/`lodx.smx`, MACRO, `.SRL` files (`doc/monitor-assembly.info`) | Lars's own build | SUMEX stayed on its **own 1.31 line**, merging selected later BBN code (`<TENEX-132>`, `<133-TENEX>`, `<134-TENEX>` entries) (E for the entries, I for the "line" reading) |
| `imsss/files/mon/` | **IMSSS** (Stanford), forked from SUMEX 1.31 (`sysnam.mac.1` has SUMEX and IMSSS conditionals) | `versio.mac.13101` (1.31.01), `versio.ims.13133` (**1.31.33**), `versio.tst.13175` (test 1.31.75) (E) | `.mac`/`.ims` to 9 Aug 78 (Gilmurray). **`.smx` files go further: `params.smx.1` 4 Jan 83, `swpmon.smx.1` 6 May 82, `ttysrv.smx.1` 5 Apr 82, `pagem.smx.1` 24 Aug 81** (E) | `assa.ims.1` (MACRO, `.IRL`). Note it assembles `TTYSRV.IMS`, `DSK.IMS+DSKPAK.IMS`, `MAGTAP.IMS`, `VERSIO.IMS`, `SYSAVR.IMS`, **not** the `.mac` files of the same name (E) | `amon.*` = `IMSSS Tenex 1.31.28 … 1.31.32`, `tmon.*` = `IMSSS Test System 1.31.73/.74`, `rlrmon.*`, `monsyms.*`, `bugtable.*` (E) | `makims.log.51` was written **10 Aug 1985** on a running "IMSSS TENEX 1.31.31, IMSSS-TENEX EXEC 1.51.13" and SSAVEs `AMON.IMS;33`. `maktst.log.64` is from 5 Dec 84 (E). `newmon.13197/13198` = "Changes in Tenex 131.97/131.98" (SUMEX change notes) |
| `FOONEX/` (view: `foonex-sorted/`) | **FOONEX** for Foonly F2/F3. Site files for Foonly Computer Center (FCC), SRI-CSL, Symbolics (SCRC-TENEX), Ampex (AMP) | `versio.mac.13458` = **1.34.58** (E) | `<FOONEX>`/`<PEFMON>`/`<NFOONEX>`/`<SYS.MONITOR>`, Jun 80 – **7 May 81** (MMCM, French, Peters, Dang, Geoff). Bases: Tymshare `<134-TENEX>` 1979–80 (Peters, Lynch) | `assmon.*` = LINK-10 plus MACRO (E) | `swpmon.img.6`: banner `Symbolics, Foonex 1.34.58, SCRC-TENEX`. `resmon.img.6`. `monsyms.{foonly,sri-csl,symbolics}` = 13442/13439/13440, `.scrc-tenex` 45148 (E) | Also: F2 microcode (SLOE sources), MFEXEC (file versions 202xx, some headers `[I4-TENEX]`; I4 also appears in IMSSS files), INQUIR (CERBER.FAI), Tymshare F3 microcode |
| `sumex/` | – | – | – | – | – | **Empty directory** (E) |
| `tensys/` | BBN "TEN-SYS" design memos 1–9 | – | **14 Feb 1969 – 30 Apr 1969** (file structure, terminal service, EXEC, scheduling and core management, forks and pseudo-interrupts, user virtual machine, monitor calls; from DLM, TRS, RST, JDB, ERP) (E) | – | – | Scanned PDFs of the design that predates TENEX. "TEN-SYS" was the working name for the system (E, memo 1) |

---

## 2. Lineage

```
1969 TEN-SYS memos (tensys/)
  |
1971 BBN 1.28  tenex-its/ = 128-tenex/   (monitor MACRO, file system FAIL)
  |    module renames Dec71-Feb72 (section 6)
1972 BBN 1.29  tenexdlm/  (System B, bmon.sav.2)        May-Jun 72
  |            dlmtemp/   (System A DC10+Bryant, amon.sav.6, filsys.arl) 12 Jun 72
  |    <FILESYSTEM> .MAC conversion 29 Jun 72; <TENEXDLM>/<DLM/TEMP> Aug-Oct 72; <DEC/DLM> KISRV Oct 72
  |    <TENEX-130> Nov 72 - Jan 73
  |    <TENEX-131> Jan - Jun 73 ----------------------------+
  |    <SRIMON131> SRI, Jul 73                              |
  |    <TENEX-132> 73 - Jun 74                              |  SUMEX 1.31 line
  |    <133-TENEX> Jul 74 -> SRI-AIC 1.33.23 (133-tenex/)   |  build-tenex/mon 1.31.82 (Jun 77)
  |    <134-TENEX> 75; <135-TENEX> Nov-Dec 75               |  .smx to 1983 (in imsss/)
1975 BBN 1.34.00 release 23 Dec 75 (134-tenex/, TENEX.SAV)  +-- IMSSS 1.31.28-.33 (imsss/), built until Aug 85
  |
1979 Tymshare <134-TENEX> line (Peters, Lynch, French)
1981 FOONEX 1.34.58 (FOONEX/)  Foonly F2/F3, Symbolics, SRI-CSL, FCC, Ampex
1982 AUGUST (135-tenex/)  Tymshare F3, SRI-NIC, TCP
```
Every edge comes from the oldest `;<DIR>` entries in each tree (E). Reading
them as branches is I.

### Source-directory chronology from edit-history lines

Date ranges are pooled over every collection: first and last
`;<DIR>FILE;N date … EDIT BY` line found.

| Directory tag | First – last edit | Main editors | Meaning (I unless marked) |
|---|---|---|---|
| `FILESYSTEM`, `SOURCES` | 29 Jun 72 – 25 Aug 72 | Tomlinson | File system as separate `.MAC` modules. Earliest dated edit-history lines anywhere. `<SOURCES>ERRMES.FAI;12` 29 Jun 72 is still FAIL (E) |
| `TENEXDLM` | 7 Aug 72 – 31 Oct 72 | Murphy, Tomlinson | continues `tenexdlm/` (e.g. `PAGEM.MAC;127` 21 Aug 72 after our 123/124) (E) |
| `DLM/TEMP` | 21 Aug 72 – 31 Oct 72 | Murphy, Tomlinson | continues `dlmtemp/` |
| `DEC/DLM` | 9 Oct 72 – 17 Dec 72 | Murphy | `KISRV.MAC;1` 12 Oct 72: KI10 support starts here (E for the date) |
| `TENEX-130` | 2 Nov 72 – 5 Jan 73 | Tomlinson, Clements | 1.30 |
| `TENEX-131` | 9 Jan 73 – 27 Jun 73 | Clements, Tomlinson | 1.31. The April 1973 EXEC manual shows `BBN-TENEX 1.31.5, BBN-SYSTEM-A EXEC 1.50.34` (E) |
| `SRIMON131` | 1 May 73 – 4 Sep 73 | Kremers | SRI's 1.31 |
| `TENEX-132` | 19 Jan 73 – 25 Jun 74 | Clements, Allen, Plummer, Tomlinson | 1.32 |
| `133-TENEX` | 10 Jul 74 – (Feb 76) | Allen, Calvin, Clements, Lynch, Untulis | 1.33 |
| `134-TENEX` | 7 Jan 75 – (Oct 80) | Clements, Allen, Plummer, Tomlinson. After 1979: Peters, French, Dang (Tymshare) | 1.34. The name was reused at Tymshare 1979–80 with restarted file versions (e.g. `SCHED.MAC;55` 16 Sep 79 vs BBN `;343` in 1975) (E) |
| `135-TENEX` | 13 Nov 75 – (Jun 79) | Rosenberg, Plummer, Allen, Calvin | 1.34 release preparation and later 1.35 work |
| `MON`, `SCHULZ`, `133-SUB`, `XTENEX` | Oct 74 – Jan 83 | Sweer, Heathman, Gilmurray, Dale | SUMEX / IMSSS |
| `PEFMON`, `FOONEX`, `NFOONEX`, `SYS.MONITOR` | Nov 79 – Nov 81 | French, MMCM, Peters, Geoff | FOONEX |
| `AUGUST`, `EDCMON`, `ISI-TENEX` | Oct 81 – May 82 | French, ECarter, BillW | AUGUST (`135-tenex/`) |

---

## 3. Which source for which binary

| Binary | Identifies as | Best source | Status |
|---|---|---|---|
| `bbn-tenex/files/tenexdlm/bmon.sav.2` | `BBN-TENEX 1.29, SYSTEM-B` | `tenexdlm/` with `macmon.b.5`/`lod10x.b.19`: sched 109, pagem 123, pisrv 61, swpmon 121, impdv 92, dc10pk 3, dsk 8, drmdmy 8, prolog 59, ldinit 4, postld 38, params.b 4, **plus `ttysrv.mac.85` from dlmtemp**. File system only as `file.brl.1` | **E**: rebuilt word for word, code identical |
| `bbn-tenex/files/dlmtemp/amon.sav.6` | `BBN-TENEX 1.29, SYSTEM-A` | `dlmtemp/` with `macmon.a.1`/`lod10x.a.2` (prolog 62, sched 111, pagem 124, swpmon 123, postld 39, dc10pk 4, impdv 93, ttysrv 85, dsk 7, drmbry 12, params.a 2) plus `filsys.arl.1` | **E**: ldinit.arl.3, mon.arl.2 and swpmon.8.1 reproduced exactly; swappable part identical. `filsys.arl.1` has two assembly defects (GTJFN char-class table, DECtape CONO PI masks) |
| `dlmtemp/amon.sav.3–5` | `BBN-TENEX 1.29, SYSTEM-A` | dlmtemp, earlier iterations. Sizes: .3/.5 are 366076 bytes, .4/.6 are 363516 | I (not checked) |
| tenexdlm System A (`lod10x.a.22`, Bryant disk `DSKBRY`) | – | `tenexdlm/` with `macmon.a.4`. No AMON binary of this config is held | I |
| `tenex/134-tenex/TENEX.SAV` | `BBN-TENEX 1.34.0, BBN-SYSTEM-C` | `134-tenex/` (SVNM 13400, `PARAMS.C`) | match of version and site **E**; code match **untested** |
| `imsss/files/mon/amon.*`, `tmon.*` | IMSSS 1.31.28–.32, Test 1.31.73/.74 | `imsss/files/mon` with `assa.ims.1` (the `.ims` variants). The VERSIO files are one edit ahead (13133, 13175) | I: closest available; untested |
| `build-tenex` build | SUMEX-AIM 1.31.82 | `build-tenex/mon` | E (Lars built it) |
| `FOONEX swpmon.img.6`/`resmon.img.6` | `Symbolics, Foonex 1.34.58, SCRC-TENEX` | `FOONEX/FOONEX` + `params.sym`/`sysnam.sym`, `versio.mac.13458` | version match **E**; code match untested |
| none held | SRI-AIC 1.33.23 | `133-tenex/` minus the 1.34 add-ins | – |
| none held | AUGUST / SRI-NIC 1982 | `135-tenex/` | – |

The Feb 1972 manual (`MonitorTechSummary_Feb72.txt`, §II) says the monitor
group was assembled by `MACMON` (MACRO), the file system by `ASSFIL` (FAIL,
`FPARAM.installation` first, `FILE.FAI` second, `ZLAST.FAI` last), and the
utilities by `MACUTL`; `LOD10X` loads and runs POSTLD. Its example version is
`BBN-TENEX 1.28, SYSTEM=A` (E). We have the MACMON/MACUTL/LOD10X files but
**no ASSFIL or FPARAM**. The closest are `tenex-its/fssysa.mac` (a FAIL
FPARAM-like file for System A) and `fsdef.mac` (`TITLE FILE SYSTEM`, the
FILE.FAI role) (I).

---

## 4. Per-module timelines

The version shown is the file-name version for the BBN 1972 files and the
newest header version for the others. "–" means the module is absent from that
collection.

### PAGEM (pager)

| Collection | Ver | Header date (newest) | Lines | Notes |
|---|---|---|---:|---|
| tenex-its | – | 10 Nov 71 | 2617 | |
| tenexdlm | 123 | 20 May 72 | 3164 | Δ 1209 vs its. In bmon.sav.2 (E) |
| dlmtemp | 124 | 12 Jun 72 | 3165 | Δ 5 vs 123: only the `CORWB==<Z (CORMB)>` global, "BECAUSE MACRO/LOADER PROHIBIT 36-BIT GLOBALS" (E) |
| 133-tenex (SRI-AIC) | `<133-TENEX>`;9 | 6 May 75 | 3754 | starts from `<TENEX-132>PAGEM;221` 25 Jun 74 |
| 134-tenex | `<135-TENEX>`;254 | 17 Dec 75 | 3748 | Δ 402 vs 133-tenex |
| build-tenex (SUMEX) | `<SCHULZ>`;7 | 23 Nov 76 | 4086 | oldest entry `<TENEXDLM>PAGEM;127` 21 Aug 72. Δ 2651 vs 133-tenex: a separate line (I) |
| imsss `pagem.mac.1` / `.v23.1` | `<133-SUB>`;4 | 9 Aug 77 | 4698 / 4667 | Δ 35 between the two |
| imsss `pagem.smx.1` | `<MON>`;7 | 24 Aug 81 | 4184 | later SUMEX. Δ 270 vs build-tenex |
| FOONEX | 271 (`PAGEM.PEF;19`) | 8 Jul 80 | 3839 | base `<133-TENEX>`/`<134-TENEX>`. Δ 1731 vs 134-tenex |
| 135-tenex (AUGUST) | `<AUGUST>`;283 | 28 Jan 82 | 3924 | Δ 449 vs FOONEX |

### SCHED

| Collection | Ver | Date | Lines | Notes |
|---|---|---|---:|---|
| tenex-its | – | 22 Nov 71 | 2233 | `TITLE MON` |
| tenexdlm | 109 | 19 May 72 | 2441 | Δ 850 vs its |
| dlmtemp | 111 | 12 Jun 72 | 2465 | Δ 28: `TWOSEG SWPMA0`, new DISE/DISN dismiss tests (E) |
| 133-tenex | `<133-TENEX>`;295 | 21 Dec 74 | 3887 | |
| 134-tenex | `<135-TENEX>`;343 | 17 Dec 75 | 4299 | Δ 934 vs 133 |
| build-tenex | `<MON>`;12 | 19 Apr 77 | 3460 | from `<TENEXDLM>SCHED;116` 8 Aug 72 |
| imsss | `<MON>`;12 | 19 Apr 77 | 3533 | **same header as build-tenex** but Δ 402: unlogged `IFN IMSSS`/`IFE SUMEX` conditionals (E) |
| FOONEX | 85 (`<FOONEX>`;81) | 18 Mar 81 | 3580 | history restarts at Tymshare `<134-TENEX>SCHED;55` 16 Sep 79. Δ 3804 vs BBN 134 |
| 135-tenex | `<AUGUST>`;110 | 14 Apr 82 | 3679 | Δ 628 vs FOONEX |

### SWPMON (split up in 1.34: SYSINI, JOBINI, JOBZRO, FORKS, *JS files)

| Collection | Ver | Date | Lines | Notes |
|---|---|---|---:|---|
| tenex-its | – | 2 Dec 71 | 3091 | |
| tenexdlm | 121 | 9 May 72 | 3229 | Δ 572 vs its |
| dlmtemp | 123 | 9 Jun 72 | 3242 | Δ 31: TWOSEG, `SWPPC==SWPMPC` dropped, new **GTDAL** JSYS, `LOGDES` 400000→377777 (E) |
| 133-tenex | `<133-TENEX>`;40 | 7 May 75 | 3842 | history restarts at `;274` 10 Jul 74 |
| 134 / FOONEX / 135 | – | – | – | absent |
| build-tenex | `<MON>`;13 | 21 Jun 77 | 4929 | from `<TENEXDLM>SWPMON;134` 22 Aug 72 |
| imsss `.mac.3` / `.v23.1` | `<133-SUB>`;2 | 9 Aug 77 | 5888 / 5525 | Δ 396 between them |
| imsss `.smx.1` | `<MON>`;64 | 6 May 82 | 5711 | latest SUMEX |

### TTYSRV

| Collection | Ver | Date | Lines | Notes |
|---|---|---|---:|---|
| tenex-its | – | 22 Nov 71 | 1705 | |
| dlmtemp | 85 | 5 Jun 72 | 1812 | Δ 697 vs its. **Also used for bmon.sav.2** (E). No ttysrv in tenexdlm |
| 133-tenex | `<133-TENEX>`;27 | 6 May 75 | 2799 | from `<SRIMON131>TTYSRV;1` 19 Jul 73 |
| 134-tenex | `<134-TENEX>`;217 | 2 Dec 75 | 2896 | Δ 1048 vs 133 |
| build-tenex | `<MON>`;10 | 20 May 77 | 2758 | from `<TENEXDLM>TTYSRV;88` 7 Aug 72 |
| imsss `.mac.1` | `<MON>`;4 | 26 Oct 77 | 3038 | |
| imsss `.ims.2` / `.v23.1` | `I4-TENEX:<TENEX-131>TT.MAC;131` | 27 Jun 73 | 3923 / 3513 | the variant `assa.ims` actually assembles |
| imsss `.smx.1` | `<MON>`;46 | 5 Apr 82 | 4046 | |
| FOONEX | 120 (`<FOONEX>`;114) | 27 Apr 81 | 3539 | `ttysrv.diffs.1` compares 87 and 94 |
| 135-tenex | `<AUGUST>`;107 | 23 Mar 82 | 3501 | Δ 1478 vs FOONEX |

### GTJFN (file system)

| Collection | Ver | Date | Lines | Notes |
|---|---|---|---:|---|
| tenex-its | – | `BEGINP GTJFN … 13 OCTOBER 1971` | 1709 | **FAIL** |
| bbn 1.29 | – | – | – | binary only: inside `file.brl.1` (tenexdlm) and `filsys.arl.1` module GTJFN (dlmtemp, char-class table defect) |
| (history) | `<FILESYSTEM>GTJFN.MAC;59` | 29 Jun 72 | – | oldest `.MAC` entry in every later tree |
| 133-tenex | `<133-TENEX>`;84 | 25 Sep 74 | 1814 | |
| 134-tenex | `<134-TENEX>`;93 | 29 Sep 75 | 1825 | Δ 31 vs 133 |
| build-tenex | `<SCHULZ>`;2 | 23 Nov 76 | 3149 | Δ 2039 vs 133: SUMEX rewrite (I) |
| imsss | `<SCHULZ>`;2 | 23 Nov 76 | 3217 | Δ 97 vs build-tenex |
| FOONEX | 13 (`<FOONEX>`;10) | 18 Mar 81 | 2296 | "SUMEX GTJFN ADDITIONS" plus `gtjsmx.mac` |
| 135-tenex | `<AUGUST>`;12 | 23 Feb 82 | 1866 | Δ 1144 vs FOONEX |

### Disk and drum drivers

| Collection | File (ver) | Date | Lines | Role / notes |
|---|---|---|---:|---|
| tenex-its | `dskind.mac` | 2 Dec 71 | 524 | becomes DSK (Δ 20 vs dsk.mac.7) |
| tenex-its | `rp2drv.mac` | 2 Dec 71 | 697 | RP02 pack driver, becomes DSKPAK (Δ 806) |
| tenex-its | `brydrv.mac` | 14 Oct 71 | 550 | Bryant drum, becomes DRMBRY (Δ 26) |
| tenex-its | `dumdrv.mac` | 22 Nov 71 | 292 | dummy drum, becomes DRMDMY (Δ 11) |
| tenex-its | `dskdev.mac` | `BEGINP DISC … 22 SEP 1971` | 1259 | file-system disk device (FAIL), later DISC |
| tenexdlm | `dsk.mac.7` / `.8` | 12 Apr 72 / 9 Jun 72 | 534 / 537 | Δ 13: `.8` has `TLO 1,(DSKABT)` (wrong) and computes the address via CVDSK; `.7` has `TLO 1,DSKABT`. bmon.sav.2 = `.8`, amon.sav.6 = `.7` (E) |
| tenexdlm | `dskpak.mac.30` / `.31` | 9 Jun 72 1154 / 1404 | 953 / 955 | RP10 pack, Δ 12. Listed in `listsources.rnf` but not in any macmon |
| tenexdlm | `dc10pk.mac.3` | 5 Jun 72 | 1002 | **Telefile DC10**, used by System B (E). Δ 1204 vs dskpak 31: a separate driver |
| tenexdlm / dlmtemp | `dskbry.mac.30` | 12 May 72 | 763 | Bryant **disk**, used by old System A (`macmon.a.4`) |
| tenexdlm / dlmtemp | `drmbry.mac.12`, `drmdmy.mac.8` | 23 Mar 72, 10 Mar 72 | 559, 297 | Bryant drum (A), dummy drum (B) |
| dlmtemp | `dc10pk.mac.4` (= `dc10pk.2.1`) | 12 Jun 72 | 1004 | Δ 4 vs .3. dlmtemp System A uses DC10 |
| dlmtemp | `dskpak.mac.28` | 1 Jun 72 | 810 | older than tenexdlm 30/31 |
| 133-tenex | `dsk.mac` = `mdsk.mac` / `dskpak.mac` = `mdskpa.mac` / `drmbry.mac` | 28 Apr 75 / 1 May 75 / 10 Mar 75 | 765 / 2642 / 706 | from `<SRIMON131>` Jul 73. SRI "M"-variants |
| 134-tenex | `DSK` / `DSKPAK` / `DRMDDC` | 6 Nov 75 / 8 Dec 75 / 20 Jun 75 | 743 / 2363 / 1089 | DRMDDC = SUMEX `<MON>` drum (Heathman, Crossland) |
| build-tenex | `dsk;2` / `dskpak;5` / `drmddc;1` | 14 Feb 75 / 19 Apr 77 / 20 Jun 75 | 683 / 1399 / 1089 | drmddc identical in header to 134's |
| imsss | `dsk.mac.1` / `dsk.ims.1` | 18 Mar 76 / 13 Jul 73 (`<XTENEX>`) | 874 / 933 | the build uses `.ims` |
| imsss | `dskpak.mac.1` / `dskpak.ims.2` | 9 Aug 78 / `;26 APR 74, 1852:` | 2329 / 2201 | `.mac.1` holds the BBN `<135-TENEX>DSKPAK;21` 8 Dec 75 entry |
| FOONEX | `dsk.mac.14` / `dskpak.mac.3` / `disc.mac.18` | 18 Mar 81 / 18 Feb 81 / 15 Jul 80 | 681 / 882 / 1237 | `hombat.mac` is new. That it handles home blocks / BAT is I, from the name |
| 135-tenex | `dsk.mac` / `dskpak.cdc` | 15 Oct 81 / 8 Feb 82 | 834 / 1028 | from `<134-TENEX>DSKPAK.F3A;1` 30 Aug 79. That it drives CDC disks on the F3 is I, from the extension |

### MAGTAP

| Collection | Ver | Date | Lines | Notes |
|---|---|---|---:|---|
| tenex-its | – | `BEGINP MAGTAP … 23 SEP 1971` | 585 | FAIL |
| bbn 1.29 | – | – | – | in the FS binaries only. **System B has no magtape** (`MTAN` commented out in params.b.4); System A has 4 (E) |
| 133-tenex | `<133-TENEX>`;2 | 11 Jan 75 | 690 | from `<KREMERS>MAGTAP.AIC;1` 11 Jan 74 (SRI TM10/AIC driver) |
| 134-tenex | `<135-TENEX>`;75 | 12 Dec 75 | 1382 | from `<FILESYSTEM>MAGTAP;33` 29 Jun 72. Δ 2042 vs 133 |
| build-tenex | `<SCHULZ>`;2 | 24 Nov 76 | 721 | |
| imsss `.mac.1` / `.ims.1` | `<MON>`;5 / none | 28 Nov 77 / – | 1477 / 760 | `.mac.1` carries `<135-TENEX>MAGTAP;74/75` (Nov–Dec 75). The build uses `.ims` |
| FOONEX | 1 (`MAGTAP.JCP;1`) | 2 Jul 80 | 424 | |
| 135-tenex | `<AUGUST>`;13 | 21 Jan 82 | 694 | from `<134-TENEX>MAGTAP.F3A;1` 17 Jun 79 |

### POSTLD

| Collection | Ver | Date | Lines | Notes |
|---|---|---|---:|---|
| tenex-its | – | 13 Oct 71 | 351 | |
| tenexdlm | 38 | 23 Mar 72 | 368 | Δ 37 vs its |
| dlmtemp | 39 | 12 Jun 72 | 377 | Δ 35: SYSG0 BLTs SWPMON from the high segment to SWPMA0 (`JOBHRL`). Symbol compactor changes. Bug-string module names `TTY`→`FILTTY`, `INIT`→`FILINI`, `CONVER` dropped, matching the filsys.arl modules (E) |
| 133-tenex | `<133-TENEX>`;4 | 28 Mar 75 | 527 | |
| 134-tenex | `<135-TENEX>`;93 | 5 Dec 75 | 599 | Δ 152 vs 133 |
| build-tenex | `<TENEX-131>`;70 | 17 Jan 73 | 612 | SUMEX kept the 1.31 POSTLD |
| imsss | `<MON>`;1 | 8 Aug 78 | 645 | |
| FOONEX | 16 (`<134-TENEX>`;16) | 19 Jun 80 | 894 | |
| 135-tenex | `<AUGUST>POSTLD.PEF;1` | 15 Jan 82 | 959 | |

### PROLOG / PARAMS

| Collection | File (ver) | Date | Lines | Notes |
|---|---|---|---:|---|
| tenex-its | `parmac.mac` | 22 Nov 71 | 617 | PROLOG's predecessor (Δ 101 vs prolog 59) |
| tenex-its | `parama.mac` / `paramb.mac` | 8 Nov 71 / 24 Nov 71 | 68 / 69 | 1.28, `X==val` style |
| tenexdlm | `prolog.mac.59` | 19 May 72 | 648 | |
| tenexdlm | `params.a.6` / `.a.7` / `params.b.4` | 12 Apr 72 / 12 Apr 72 / 9 Jun 72 | 121–122 | 1.29, `DSS()`/`DDSS()` macros. LHOSTN 105 (A) and 205 (B), octal = hosts 69 and 133 (E) |
| dlmtemp | `prolog.mac.62` | 12 Jun 72 1855 | 654 | Δ 46: `USE`/`SWAPCD`/`RESCD` reworked around SWPMA0, `NJFNW==1_SJFN` (comment "DEFINED IN FILE.FAI" dropped), `OPDEF JSYS`, new `JD GTDAL,305`, CRJOB/CSYNO/PSIN JSYS defs disabled (E) |
| dlmtemp | `params.a.2` | 9 Jun 72 | 127 | adds `SJFN`, `FILBGP`/`FILBGS` (file-system bug strings), `SWPMA0=SWPMP0*1000`, drops `SWPMPC` |
| 133-tenex | `prolog.mac` / `params.ai` | 18 Apr 75 / 27 Mar 75 | 1153 / 480 | SRI-AI |
| 134-tenex | `PROLOG` / `PARAMS.MAC` (= `PARAMS.C`) | 5 Dec 75 / 3 Dec 75 | 1591 / 344 | BBN-SYSTEM-C |
| build-tenex | `prolog;5` / `params;5` | 19 Apr 77 / 21 Jun 77 | 1030 / 384 | params from `<TENEX-130>PARAMS.B;15` 9 Nov 72 |
| imsss | `prolog.mac.1` / `params.mac.2` / `params.smx.1` | 19 Apr 77 / 21 Jun 77 / 4 Jan 83 | 1303 / 574 / 566 | |
| FOONEX | `prolog.mac.120` / `params.{fcc,csl,sym,amp}` | 18 Mar 81 / Oct 80 – Mar 81 | 2094 / 271 (fcc) | |
| 135-tenex | `prolog.mac` / `params.nic` | 23 Feb 82 / 31 Mar 82 | 2149 / 358 | params.nic from `<FOONEX>PARAMS.SRI;3` 23 Mar 81 |

---

## 5. Module names, 1.28 (Dec 71) to 1.29 (1972)

| tenex-its (1.28) | tenexdlm (1.29) | Δ lines | |
|---|---|---:|---|
| `datim.mac` | `datime.mac.3` | 3 | same file |
| `rith.mac` | `mr.mac.2` | 1 | same |
| `flin.mac` / `flout.mac` | `mflin.mac.2` / `mflout.mac.3` | 4 / 1 | same |
| `eddt.mac` | `eddt.10x.3` | 0 | identical |
| `parmac.mac` | `prolog.mac.59` | 101 | |
| `parama.mac` | `params.a.6` | 147 | rewritten with DSS macros |
| `pidisp.mac` | `pisrv.mac.61` | 69 | |
| `impdrv.mac` | `impdv.mac.92` | 508 | |
| `dskind.mac`, `rp2drv.mac`, `brydrv.mac`, `dumdrv.mac` | `dsk`, `dskpak`, `drmbry`, `drmdmy` | 20, 806, 26, 11 | |
| – | `ldinit.mac.4` (17 Jan 72), `dc10pk`, `dskbry`, `sten0` | | new |

The Feb 1972 manual already uses only the new names (PISRV, IMPDV, DSKPAK,
PROLOG, DRMBRY, DSKBRY, DRMDMY, DATIME, MFLIN, LDINIT) and none of the
tenex-its names. It does not mention DC10PK (E). So the renaming happened
between 3 Dec 71 and Feb 72, and DC10 support came after Feb 72 (I). The
file-system files in tenex-its are FAIL with ITS-style short names (`devtab`,
`lptr`, `ploter`, `disp`, `netac1`, `dtasrv`). The manual's list is
FILE/DIRECT/FREE/GTJFN/JSYS/DISPLA/LINEPR/MAGTAP/NETWRK/PLOTTE/PTP/PTR/ZLAST
`.FAI` (E).

**FAIL to MACRO for the file system** (I, from several E facts): Dec 71 is FAIL.
`file.brl.1` (tenexdlm, May–Jun 72) is a single module with a non-MACRO name
block. By 12 Jun 72, dlmtemp's `filsys.arl.1` is a 22-module library with the
later module names, POSTLD 39 already expects `FILTTY`/`FILINI`, and PROLOG 62
stops referring to FILE.FAI. On 29 Jun 72 Tomlinson's `<FILESYSTEM>*.MAC` edit
histories begin. The two defects in `filsys.arl.1` fit a fresh, still faulty
translation, but that is not shown.

---

## 6. Claims from `chatgpt-export-2026-11-24.md`

| Claim | Verdict |
|---|---|
| IMSSS tape label says "TENEX 1.31", not 1.35 | **Confirmed, with more**: the sources' SVNM is 13101/13133/13175 and the binaries say `IMSSS Tenex 1.31.28–.32`. 1.31 is the SUMEX/IMSSS line number (E) |
| Preserved history includes 1.35-era work (`<135-TENEX>MAGTAP;74` 14-Nov-75 Rosenberg, `DSKPAK;21` 8-Dec-75, `MAGTAP;75` 12-Dec-75 Plummer) | **Confirmed** (all three in `imsss/files/mon/magtap.mac.1` and `dskpak.mac.1`, and in `134-tenex/`). But these are BBN edits made **while preparing the 1.34 release** (released 23 Dec 75), merged into IMSSS driver files. They do not show a 1.35 monitor on the tape (E/I) |
| TENEX-130 Nov 72, TENEX-131 Jan 73, TENEX-132 Jun 74, 134-TENEX Apr–May 75, 135-TENEX Nov–Dec 75 | **Confirmed as examples, ranges are wider**: 130 = 2 Nov 72 – 5 Jan 73. 131 = 9 Jan – 27 Jun 73. 132 = 19 Jan 73 – 25 Jun 74. 134 starts 7 Jan 75. 135 starts 13 Nov 75 (E) |
| EXEC history runs to 13 Jul 78 (Hedberg: XMAIN, X1CMD, X3CMD, SUMXEC) | **Confirmed** (`imsss/files/exec/*.smx.1`). Monitor `.smx` files go further, to **4 Jan 83**, and IMSSS built monitors until **10 Aug 85** (E) |
| Directories `<PLUMMER>`, `<N-EXEC>`, `<DLM/TEMP>`, `<TENEXDLM>` | **Confirmed** (section 2 table) |
| 1981 JSYS LORE lists BBN-TENEXB at 1.34.56 | **Uncheckable here**. It fits the 1981 numbering: FOONEX of Mar–May 81 is 1.34.58 (I) |
| DDN guide 1986: TCP for TENEX-134/135/FOONEX/AUGUST | **Uncheckable here**. AUGUST exists (`135-tenex/`, 1982, with ISI/BBN TCP) and so does FOONEX (E) |
| Foonly F1/F2 could emulate a KA10 with BBN pager and run TENEX | **Uncheckable here**. FOONEX sources and F2 microcode exist. Whether FOONEX's PAGEM drives a BBN-pager emulation was not examined |
| "1.29 is pieced together; monitor is an original link" (user) | Consistent with section 3: bmon.sav.2 is an original link and is reproduced from tenexdlm sources (E) |

---

## 7. Open questions

- Assemble `134-tenex/` and compare with `TENEX.SAV` (1.34.0) to confirm the release pair.
- Build IMSSS from `assa.ims.1` with `versio.ims` set back to 13132 and compare with `amon.ims.32`/`rlrmon.imsss-tenex.13132`.
- Is `amon.sav.3/.5` (366076 bytes) a different link from `.4/.6` (363516)?
- Where are ASSFIL / FPARAM.A / FILE.FAI / ZLAST.FAI for 1.28–1.29? Only `fssysa.mac`/`fsdef.mac` (1.28) survive.
- What does AUGUST's SVNM 10901 mean?
