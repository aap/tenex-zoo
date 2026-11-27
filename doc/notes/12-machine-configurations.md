# Machine configurations in the archive

Companion to `findings/machines.json` (21 configurations, per-tree switch list,
driver matrix, gaps).  Read-only survey, 26 November 2026.  Builds on
`10-systems-inventory.md` (completeness, simh fit) and `07-version-history.md`
(which source matches which binary); neither is repeated here.

## Method

* Parameter files found with `grep -ril NJOBS` and `grep -E 'DEFINE SYSNAM|DEFINE SYSTXT|FOO <'`
  over the whole workspace, excluding `ka10-simh-*`, `.git`, `/var/tmp`.
  Every hit was opened.  The `fable-run/` hits other than `params.l` are
  copies of the BBN files made for the rebuilds.
* Assembly/load files: `macmon.*`, `lod10x.*`, `assa*`, `ass10x.*`, `lodx.*`,
  `makims/maktst.ctl`, `ASSCL.CMD`, `assaic.cmd`, `assmon.*`, `lodfnx.*`,
  `lo0x.nic`.  The disk and drum type is taken from the driver these files
  name, because the 1.29 params files never state it.
* System names: the `SYSTXT`/`SYSNAM` macro in params plus `SYSNAM.*` and
  `VERSIO.*` (1.33 on), checked against every monitor binary with a 7-bit
  string scan of the 5-bytes-per-word data (reader of `fable-run/ssave2sav.py`).
  Where no binary exists, the string in the JSON is computed from the three
  files.  Where one of the three is missing, `system_name` is null.
* Symbol tables (`monsyms.*`) decoded as radix-50 name/value pairs to read
  NJOBS, NPACKS, KIFLG, LHOSTN etc. without the matching params file.
* Switches: every `IFN/IFE/IFDEF/IFNDEF <sym>` counted per tree.  The JSON
  lists only the ones that choose hardware or site code.
* Line numbers count LF after `tr -d '\000\r'`.  Numbers in params are octal
  unless `^D`; FOONEX `NJOBS==:40` is octal (32), and the symbol tables
  confirm it.

## Count per tree

| Tree | Configurations |
|---|---|
| `tenex-its/` (= `128-tenex`) | 2: 1.28 System A (with fs parameters), System B (params only) |
| `bbn-tenex/files/tenexdlm` | 2: **1.29 A of 12 Apr 72 with the Bryant *disk*** (`params.a.6/.7`, `macmon.a.4` DSKBRY+DRMBRY), 1.29 B |
| `bbn-tenex/files/dlm%temp` | 1: 1.29 A of 9–12 Jun 72 (DC10PK+DRMBRY), the one the amon.sav binaries are |
| `fable-run/` | 1: System A lite (2026, derived) |
| `tenex/ctls/` | 2, **new**: Rutgers KI10 (`*.rud`) and SUMEX 1975 VDH (`*.vdh`, `tenex-vdh.code`) |
| `tenex/133-tenex` | 1: SRI-AIC (only `params.ai`) |
| `tenex/134-tenex` | 1: BBN System C (only `PARAMS.C`) |
| `tenex/135-tenex` | 1: SRI-NIC AUGUST |
| `imsss/files/mon` (+ `system/`) | 5: IMSSS production, IMSSS test (TSTIMS), the SUMEX side of the 1978 shared params, SUMEX-KI10 1983 (`params.smx.1`), and a binary-only "STANFORD-TENEX" 1.31.67 symbol table |
| `build-tenex/mon` | 1: SUMEX-AIM 1.31.82 |
| FOONEX | 4: Symbolics (SCRC-TENEX), Foonly Computer Center, SRI-CSL, Ampex checkout |

No other tree has a parameter file.  `tenex/cusps/batch/params.bat.13` is the
batch system's, not a monitor's.  The Tymshare `f3code` command files
(`mon22.cmd`, `f3bin.cmd`, `34f.cmd`) build TYMCOM-X, not TENEX.

## Findings that do not fit the JSON

* **`monsyms.stanford-tenex.13167` is IMSSS, not SUMEX.**  10-systems-inventory
  calls it a SUMEX 1.31.67 table.  Its symbols say IMSSS=1, NDRM 2,
  MAXDRM 40000, LPCN, NFON, NJOBS 90, NPACKS 2: the IMSSS GI-drum/speech
  configuration, probably a test-series build (NPACKS 2 is the TSTIMS value).
  So no original SUMEX symbol table survives.
* **The IMSSS test system's parameter file is not the one in the directory.**
  `params.mac.2:119` has `;;TSTIMS==1` commented out, yet `maktst.log.64`
  (5 Dec 84) produced MONSYMS.TEST-IMSSS;13174 with a different low break.
  `assa.tst` differs from `assa.ims` only in `VERSIO.TST`, which holds only
  SVNM.  So TSTIMS was defined in a params copy that is lost (one line).
* `params.mac.2` was edited after its last edit-history line (8/20/78): its
  body carries comments of 30-Sep-79 and 16 Aug 80.
* The 1.29 A of April 1972 used a Bryant disk (`dskbry.mac.30`, device 170)
  as well as the Bryant drum.  None of the four `amon.sav` files is that
  build: `.3`/`.5` carry DC10PK bug strings.
* BBN B sets `RP02F` but links DC10PK.  The Telefile driver is written as
  "DISK PACKAGE- RPO2 DISK PACKS" (RP02 geometry on the Telefile).
* FOONEX: only `params.csl` defines `NETN`.  Symbolics, FCC and Ampex assemble
  IMPDV/NETWRK, but the code is conditioned out (I).  Symbolics' network is
  CHAOS.  The microcode tree has `f2sym.slo` "Symbolics F2", so the
  `F3FLG` monitor probably ran on an F2 (I).  The FOONEX symbol tables for
  older builds (FCC 1.34.40/42, SRI-CSL 1.34.39, Symbolics 1.34.40 and 1.34.53)
  agree with the surviving params, except Symbolics: 1 pack before
  PARAMS.SYM;16 "Two disk system", 4 NVTs in 1.34.53 against 8 in the file.
* `tenex-vdh.code` is a CREF listing bundle.  It holds the assembly control
  file and a full listing of PARAMS.SMX;21 (22-May-75, with its own edit
  history PARAMS.KI4 → PARAMS.SMX → PARAMS.VDH), then NETWRK, IMPDV and VDH.
  The params text can be recovered from it by stripping the line numbers.
  The `VDH` symbol that switches `vdh.vdh` on is defined in no surviving file.
* The Rutgers and VDH params share one lineage: `<TENEX-130>PARAMS.B/A`
  (Tomlinson, Nov 72–Jan 73), then `<KI-ASSEMBLY>PARAMS.KI4` (Durham, 18-Jul-73),
  which carries `LHOSTN==17 ;FOR TNILLI-TENEX`, "TNILLI DRUM" and I4SW.  This
  is the ILLIAC IV KI10 TENEX (I: NASA Ames), the ancestor of the SUMEX
  params.  Rutgers' disk driver is ISI's `<XTENEX>DSKPAK.ISI`.
* `134-tenex/pup.mac` is `<134>PUP.MAC;109` of May 1981 (Taft).  It is a PUP
  for some later 1.34 site (I: Xerox PARC), not for System C.  `DRMDDC.MAC`
  in the same tree is SUMEX's (Heathman 1975) and is not in ASSCL.CMD.
* 133-tenex holds two foreign or alternative modules: SRI-AIC `mdsk/mdskpa`
  (multi-pack swapping, Apr–May 75, not in `assaic.cmd`) and SUMEX
  `<133-SUB>SSASRV.MAC` (Sweer, 27-Jul-77, "dual processorized").
* The IMSSS `amon.N-NN` names: (I) N is the disk "monitor area" of
  `tenex/doc/dual-processor.info` ("the monitor on area 1"), NN the edit.

## Not checked

* Whether `TENEX.SAV` was linked from exactly PARAMS.C;55 (MAXSYM was raised on 3-Dec-75).
* `amon.sav.3/.5` against `.4/.6` beyond the bug-string test.
* The MAXCOR/LSTRPG values of the 1.31–1.35 files (installed memory is not
  stated anywhere; MAXCOR is an upper bound, so `core` is mostly null).
* What `xsmx.dif.2` (IMSSS vs SUMEX diffs, 435 KB) says about the 1983 SUMEX
  modules that are absent.
* The `.4/.6` "symbol compacting" of amon.sav and the FOONEX `map.map.6`/`lodfnx.out.7`.
* simh coverage of `ka10_tv.c` (device 404) against SRI-AIC's TV camera.
* Whether the 1.28 B params really linked `dumdrv`: no B load file exists.
