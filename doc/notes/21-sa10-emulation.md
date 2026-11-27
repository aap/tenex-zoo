# 21 — SA-10 and 3330 disks in simh: BBN TENEX 1.34 System C on its original disks

Task: add a Systems Concepts SA-10 with IBM 3330-type disks to the simh KA10
and run BBN TENEX 1.34 "System C" with BBN's own disk configuration (spec:
findings/17).  State 27 Nov 2026.  **E** = done and seen, **I** = inference.
Sandbox `/var/tmp/tenex-pub/sa10` (PORTOFFSET 60), scratch `/var/tmp/tenex-asa10`.
Results: `fable-run/sysc/sa10/` (README there has the exact commands).

## Result

**Stages 1–3 and 5 done (E); stage 4 (STC tapes on SA-10 channel 1) not done.**
The monitor built from `tenex/134-tenex` with `PARAMS.S` (System C's
parameters, SA-10/3330 lines as BBN had them) refreshes five fresh 3330-1
packs, installs the tape-free userland of findings/18 unattended in about a
minute, passes all 16 checks of the System C smoke test (TECO, MACRO 53A,
LOADER, START, SSAVE, UDDT, FAIL, LINK-10, SOS, SRCCOM, RUNOFF, SNDMSG,
TELNET, FTP, READMAIL, SYSJOB+NETSER+MAILER, EXEC 1.54, HALT) after a
`SYSGO1` restart from DECtape, and boots from its own disk with BBN's
RLRMON (no DECtape) with the file system intact.  No emulator bug turned
up during bring-up: the first TENEX boot on the new device worked.

Herald: `BBN-TENEX 1.34.0, BBN-SYSTEM-C (KA10 EMULATOR, SA-10) EXEC 1.54`.
After the install: `DSKSTAT` → `SYSTEM TOTAL: 186570 PAGES LEFT, 675 USED`
(5 × 406 cyl × 95 pages = 192850 minus swap, monitor and dump areas).

## 1. The device (ka10-simh branch `fable/sa10`, file `PDP10/ka10_sa10.c`)

Two simh devices, both disabled by default, `NUM_DEVS_SA = BBN`:

* **SA** — the adapter, device 274; register `BASE` (160), `WAIT`/`XFER`
  (instructions per channel word / per data command), flags and state per
  channel.  Debug flags CONO CONI DATAIO CMD DATA STATUS BMX IRQ DETAIL EXP.
* **SAD** — eight 3330-1 drives of one control unit on channel `CHAN` (0) at
  `ADDR`+n (300–307); register `SEEK` (instructions for arm motion).

Adapter: CONO (reset bit 18, clear memory errors 19, functions 2/3 halt
I/O / reset channel, 4–7 GO / status request / status flag / interrupt
enable with set/clear and channel select, diagnostic select with function
0, PIA loaded by every CONO, clock bit ignored); CONI as UM p.9 plus bit 17
"connected"; DATAI words 0, 1, 4 (others 0); DATAO ignored.  Interrupt =
OR(SF∧IE) ∨ NXM ∨ parity, evaluated after every flag change.

Channel engine per channel (one simh unit each; one channel word or one
device command per event, so the CPU runs between GO and status): start
word (selector: TIC; bit 0: block multiplexor), TIC, DCW (NMX, chain, PCI,
ILE, bit 7 byte offset, packing bits 1/4), data chain words (12-bit count,
`04000 − (field & 03777)` units, last flag = sign, address 0 = skip on
input), halt (sign bit = BMX no-wait).  The data of a command move as one
record: the channel gathers the bytes of all DCHs in the command's packing
mode (WORD, BYTE, NATURAL, TAPE), the device takes or gives a byte count,
mismatch = length error.  Status words exactly as findings/17 §0.6 with the
Maintenance Manual's type code (0 ending, 1 initial selection, 2 async, 3
dummy).  Rules: initial-status rejections (UC/BUSY) stop the program;
ending status with ATN/CUE/BUSY/UC/UE stops it; length error without ILE
stops it; chained command: wait for DE, skip one word on SM; PCI: store and
go on; status store waits for SF to be clear; idle priority GO > status
request > asynchronous status > (BMX) scan for start entries.  Selector
mode: a chained command with CE but no DE waits (state WAITDE).  BMX mode:
it disconnects — entry rewritten to 1110 with the next address, the scan
goes on; a clean async DE resumes the matching waiting entry; halt or error
writes 1111.  NXM sets CONI bit 20 and stops the channel.

Disks: SEEK/SEEK CYL/SEEK HEAD, RECALIBRATE, SET SECTOR, SET FILE MASK,
SEARCH ID EQUAL / SEARCH HA EQUAL (also multitrack codes), READ DATA,
READ COUNT, READ CKD, READ HA, READ IPL, WRITE DATA, WRITE HA/R0/CKD (TENEX
format only), SENSE (24 bytes), NO-OP, RESERVE/RELEASE; others = command
reject.  A seek with arm motion: CE now, DE after `SEEK` instructions (so
TENEX's chained SEEK disconnects in BMX mode, as in UM p.A-5).  Rotation is
modelled by record position: SET SECTOR goes to the first record at or
after the sector (sectors of R1–R5 from DSKPAK's own formula), each SEARCH
ID compares the next record and advances, so the search/TIC loop really
loops; two index points without a match → UC, sense byte 1 0x08 (no record
found).  WRITE DATA needs a successful search right before it.  Not
attached → UC intervention required (0x40); `ATTACH -R` → write inhibited
(command reject 0x80 + byte 1 0x02).  Sense byte 4 = drive id as DSKPAK's
PHADRT decodes it (070, 061, …).

### Image format (decision)

**Fixed format, not the Hercules CKD image of ka10_pmp.c.**  Justification
from what the driver reads back (findings/17 §B.3, confirmed in the debug
log of the install): TENEX issues only SEEK, SET SECTOR, SEARCH ID EQUAL,
READ DATA, WRITE DATA, SENSE; every transfer is exactly R1–R5 of 2304 bytes;
it never reads home address, R0, count fields or keys, and never formats.
So the image stores only the data areas, as the bytes the channel moves
(WORD mode: 9 bytes per word pair), in cylinder/head/record order: record R
of (cyl, head) at `((cyl·19 + head)·5 + R − 1)·2304`, 411 cylinders, 89 953 920
bytes, sparse.  Count fields `CC CC HH HH R 00 09 00`, HA and R0 (8 zero bytes)
are implied, so **every file, also a new empty one, is a pack formatted for
TENEX**; `attach` of an empty file prints `new 3330-1 pack: 411 cylinders, 19
heads, R1-R5 of 2304 bytes on every track`.  A page is trivially found by a
host tool (`sysc/sa10/tools/sa3330.py IMAGE CYL HEAD REC`).  Cost: other
layouts (IMSSS 10 × 1152 bytes, 3330-11) cannot be represented; the formatter
commands are accepted only for TENEX's layout.

## 2. Where the spec (findings/17) needed correction or precision

* All of §0 held as written (CONO/CONI bits, word formats, packing, status
  type code from MM p.4, sa10d golden words).  Every value TENEX was
  expected to produce in T1/T2b appeared exactly: `CONO 274,600000`, `740`,
  `5`; per page `CONO 274,445` (GO) and `605` (clear SF); start word
  `600000,,057054` (DPDEVL); entries `611500,,DP4RWC` → `611600` (waiting) →
  `611700` (terminated); status `000063040000 000000,,117225` (type 0, CE+DE,
  dev 304).
* §A.4/D.1: the scan must go on after a disconnect without waiting for
  anything else (found in T0: my first version only rescanned on the next
  event, so the second drive's seek was not overlapped).  I also rescan the
  list whenever the channel returns to idle in BMX mode: with GO a single
  flag, a second start entry written while the channel runs another drive
  would otherwise never be started (I; TENEX sets GO for each entry, but GO
  can be consumed once for two entries).
* §D.3: one data command = one record at a time is fine; residual count and
  next address in word 2 come out right (sa10d MM1S).
* Toolchain, not the spec: DEC MACRO 53A cannot put an ASSIGN-made storage
  symbol (external `RESVLC+n`) into a `BYTE (12)..(24)` field: 32 E errors in
  DSKPAK (the DCHs of the per-drive programs, `BYTE (WCSZ)-6(ADSZ)DP'N'SEK`
  etc.).  Rewritten as `XWD <<-6>&7777>_6,DP'N'SEK` (same word with WCSZ 12);
  the RLRMON/WDSK DCHs with local labels assemble as they are.  Also System C
  itself had to be the build host (BBN's MACRO had relocation in byte fields;
  findings/13).
* The emulator needs RPA/RPB disabled: simh gives RH10s the addresses 270/274
  (`hardware-c.do` already disables them).

## 3. Commits (`install/ka10-simh`, branch `fable/sa10` on 17e24546, not pushed)

| Commit | What |
|---|---|
| `d79ecb94` KA10: Systems Concepts SA-10 subsystem adapter (channels only). | ka10_sa10.c adapter + channel engine, registration (kx10_defs.h, kx10_sys.c, makefile); control units are stubs (select error) |
| `7c30a442` KA10: IBM 3330-1 disks on the SA-10 (device SAD). | the drives, image format, SAD registration |

Exported: `fable-run/sysc/sa10/patches/000{1,2}-*.patch` (`git format-patch`).
No bring-up fix was needed after these two (the T0 scan fix went into the
first commit before it was made).

## 4. System C build with PARAMS.S

`sysc/sa10/src-edits/mkparams-s.py` = mkparams-k.py without the disk edits:
SSAN 1, SSAWCP 11, SA10BF 1, SSADF 1, SSADC 0, SSATC 1 as BBN had them;
NPACKS 5, NPPCKS 6, NDST 19·5·50 never changed; kept from K: NSCNLN 8, NDLS 1,
OTYLNE CTYLIN, DECDLS, JTRPSW 1, `.DIRECTIVE` commented; RTICLK and NETN as
on C.  Only `SSATF` is commented out (tapes on the TM10).  `mksrc-s.py` runs
mksrc-k.py (all K source edits), writes PARAMS.S, the DSKPAK XWD edit and the
herald marker `(KA10 EMULATOR, SA-10)`.  SSASRV was already in the K module
list (it assembled to nothing); now it is the SA-10 interrupt code.

Build (E) on the System C host (`run-c2.sh full2`, MACRO 53A, LOADER 57,
OPERATOR's directory): 58 assemblies NO ERRORS DETECTED (after the XWD edit;
one `562 WORDS WASTED IN DX STORAGE` as before); LOADER 57 with `lodk.cmd`:
no undefined globals; POSTLD: `451 IS LAST PAGE OF SWAPPABLE CODE`,
`RES VARS & ASSUMED END = 132` (K: 444; the SA-10 code is larger),
`SWPMON & MDDT = 116533`, `SWPCOR= 160`, DDT entry 126733.  Images in
`sysc/sa10/monitor/`.  Taken off with DUMPER D + `mini-dumper -x` (CMON.SAV
padded 268796 → 268800 bytes, BUGTABLE to a multiple of 5).

## 5. Boot results, stage by stage

| Step | Evidence (E) |
|---|---|
| T0 bare machine | sa10d MCP0: `000063010000 000000003004`, then async `400023000000`; MCP1: `006063000000 3002`, `002063000000 3004`, `006063000000 777700,,3006`, `004063000000 777700,,3010` — all equal to sa10d's MM0S/MM1S. UM p.A-3 BMX example: both seeks overlapped (entries 1101→1110 for 300 and 301 before either DE), two ending statuses, written record in the image at the computed offset. No-record-found: 12 searches (two revolutions), status `000073000000` (CE DE UC), sense `000040000000 160000000000`. Write-protected pack: `200013000000` (initial selection, UC), sense `400010000000` |
| EDDT, SYSLOD | `SSAINI` CONOs as T1; WRMON/WRSWM to pack 4 cyl 397 (T2b); `CLOBBER ... Y`, `TENEX RESTARTING`, `TENEX IN OPERATION`; 392 GO/clear-SF pairs and 392 status stores, all type 0 CE+DE, none other |
| mini-exec | INIT BIT TABLE (TTY:, ^Z), DLUSER, EXEC 1.51 from DECtape |
| userland | `run-s.sh full`: setup-c.do + subsys-c2.do (33 files from the DUMPER tape), `DAYTIME` at `!` about one minute after start |
| HALT, restart | `HALT TENEX.`; `run-s.sh restart` (SYSGO1, swappable from DECtape): file system intact |
| test | `test-s.sh` (= test-c2.sh on run-s.sh): **16 PASS, 0 FAIL** (`sysc/sa10/run/test-s.result`) |
| disk boot | `run-s.sh diskboot`: RLRMON at 3174 reads the resident monitor from pack 4 by polling (selector mode, PIA 0), `SYSGO1$G`, swappable monitor from the disk; GUEST's files there, `RUN HELLO.SAV` → `HELLO FROM SYSTEM C`; halted cleanly |
| line 0 | only the two BUGCHKs System C always shows: MAPGRP PIE-SLICE-GROUP.DATA and SCHED HALTED |

## 6. Known gaps

* **Tapes on the SA-10 (stage 4) not done**: no STC 3803/3420 control unit;
  MAGTAP uses the TM10 (`SSATF` off).  The channel side (selector mode,
  NATURAL/TAPE packing, data chaining with ≤400-word DCHs, length/residual
  reporting) is in place and tested by T0; a tape CU would plug into the
  four `sa_cu_*` functions.
* Error paths of TENEX's driver (sense after UC, retries, "DISK OFF LINE OR
  WRITE PROTECTED", correctable data checks) were exercised only on the bare
  machine, not under TENEX; no data checks are ever generated.
* No parity errors; NXM simply stops the channel (CONO bit 19 releases it
  without status).  DATAI words 2, 3, 5 read 0.  Halt-with-sign-bit stores
  status but the idle channel then still waits for SF before doing anything.
  SET SECTOR never disconnects (no rotational delay); timing is instruction
  counts, not microseconds.  Read backwards, automatic retry, status-request
  dummy status beyond the basic case are untested.
* Only TENEX's pack layout (411 × 19 × R1–R5 of 2304 bytes); IMSSS's 3330-11
  with 10 × 1152-byte records would need a different image geometry.
* `tenexfs` does not read these packs (only `tools/sa3330.py` for single pages).
* The T0 do-files (`sysc/sa10/tools/t0/`) use absolute paths of the scratch
  directory; regenerate the `.dep` files with `tools/mkt0.py NAME`.

## 7. How to run

`fable-run/sysc/sa10/README.md`.  In short (sandbox layout): apply
`sysc/sa10/patches` to `../install/ka10-simh`, `make pdp10-ka`; copy
`sysc/sa10/run/*` into `fable-run`; `./mkmedia-s.sh; PORTOFFSET=60 ./run-s.sh full`,
later `./run-s.sh restart` or `./run-s.sh diskboot`; `./test-s.sh` for the
smoke test.  Packs `media/syss0-4.3330`.
