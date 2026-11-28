# SUMEX-AIM TENEX 1.31.82 on the simh KI10

> Written in a sandbox (`/var/tmp/tenex-ki`, not part of this repository)
> before SUMEX came into the zoo; paths there are the sandbox's.  Since then
> (`../../sumex/README.md`): the simulator fixes are in `ext/ka10-simh` (under
> other commit ids, f74018b8 to 5bd68975); the DDMP fix M1 is in the source
> (`sumex/src/sumex.diff`) and the seed was built on SUMEX itself; SUMEX boots
> from its disk with RLRMON like the other systems (open point 2 below); a
> hang at start-up without a tape on MTA0 was found and is avoided.

State: 28 November 2026 (overnight session).  Work directory `/var/tmp/tenex-ki`: simulator
clone `ka10-simh` (branch `fable/ki` on 5e249d2c, the tip of `ka10-simh-bbn` fable/imp), run
directory `run/`, helper scripts `tools/`, running log `NOTES.md`.  Inputs: Lars Brinkhoff's
`build-tenex/install` (his TOPS-20-built monitor `boot/tenex.sav` + `tenex.swp`, EXEC 1.51,
DLUSER, DUMPER, TECO, MACRO 50, LOADER, FAIL, ...) unchanged, and four binaries from
`imsss/files/subsys` (PA1050, MACRO 53A, UDDT, SOS).

## 1. Result

The SUMEX-AIM monitor runs on `pdp10-ki`: it refreshes its seven RP03 packs, takes the EXEC,
DLUSER and Lars's system tape, runs TECO, MACRO, LOADER and a program assembled and saved
on it, writes and reads DUMPER tapes, takes logins on the CTY and on DC10 lines, restarts
with SYSGO and SYSGO1, and **keeps its files across a HALT and a reboot**.  An end-to-end
script (`run/test.sh`, fresh disks, about 5 minutes) passes 15 of 15 checks.

"Dirty pages not written back" had two independent causes, one in the simulator and one
in the monitor:

1. **Simulator, the RES-10 drum (DDC)**: a write to the drum never reached the drum file
   (the code wrote the buffer back for the *read* function instead), and once that was
   fixed it moved only the first 128 of the 512 words of a page.  Every page swapped out
   to the drum came back as zeros, or with words 200-777 left over from whatever had been
   in that core page before.  (Fixes 4 and 5.)
2. **Monitor, SUMEX's own 1977 bug in DDMP**: the routine that writes changed file pages
   back skipped the index blocks of files that are closed but still have pages in core.  A
   HALT does not flush those either.  After a normal HALT a newly written file's data page
   was on disk but its index block was not, so after the reboot the file read as empty (a
   save file started at location 1: "INTERRUPT AT 1").  SUMEX found and removed the two
   offending instructions on 30 Oct / 1 Nov 1978; their source of 1983 says:
   "removed 11/1/78 as this has been the cause of checkdsk errors even after the system
   has been brought down normally.  mucho gratification to Ron Roberts at IMSSS for
   isolating the problem." (`imsss/files/mon/pagem.smx.1` lines 297-303; header line
   "30-Oct-78 ... removed check for share counts zero in ddmp9").  BBN 1.34 and SRI 1.33
   never had these lines.  Patched here the same way (M1).

The KI10's paging itself, where the search started, does what `KISRV` needs: the first
write to a page that the monitor's software pager mapped read-only page-fails with the
write bit, and the monitor then sets its modified bit and maps the page writable
(section 4).  The KI CPU bug that was found (fix 3, PXCT reads of accumulators) broke
JSYS returns, not the dirty bit.

## 2. How far it gets (each line seen on the console; logs in `run/`)

| Step | Status |
|---|---|
| `load -c -s boot/tenex.sav`, EDDT, `SYSLOD$G` | works (needed fixes 2 and 3) |
| refresh: CLOBBER? Y; mini-exec `I`nit bit table; bad spots from TTY: ^Z | works |
| mini-exec GET/START `DTA0:EXEC.SAV`, date, ENABLE, MOUNT, SSAVE EXEC.SAV | works |
| DLUSER loads `USERS.TXT` | works; its three "? CAN'T CREATE USER" are harmless (section 5) |
| DUMPER (MINI-DUMPER 13 APRIL 71) restores `system.tap`, then `extra.tap` | works when run as `DTA0:DUMPER.SAV` (section 5) |
| TECO writes a file, TYPE, DIRECTORY | works (needed fix 5 after a restore) |
| MACRO 50 / MACRO 53A (with `<SUBSYS>PA1050.SAV` from imsss), LOADER, START, SAVE, RUN | works: "HELLO FROM MACRO ON THE KI10" |
| DUMPER dump of `<OPERATOR>` to a new tape, DUMPER CHECK, host `mini-dumper -t`/`-x` | works, HELLO.MAC extracted intact |
| HALT (mini-exec `H` `.`), simh `quit`; `SYSGO1$G` reboot | works, EXEC starts from `<SYSTEM>EXEC.SAV` |
| the same end-to-end test with `set cpu 256k` (more swapping: the drum file grew to 576 KB during the install) | 15/15 PASS |
| HALT, `go 113471` (SYSGO: GETSMF=1, monitor reloaded from disk by RLRMON) | works |
| files written before the HALT, after the reboot | **only with M1**; without it TEST.TXT empty, HELLO.SAV "ILLEG INSTRUCTION TRAP" (negative control run) |
| `LOGIN OPERATOR OPERATOR 1` on the CTY, and on DC10 line 1 (port 12700), SYSTAT | works (line 0 is the logging TTY) |

## 3. Changes

### Simulator: `/var/tmp/tenex-ki/ka10-simh`, branch `fable/ki`

| # | Commit | What was wrong | How it showed | Verified | KA10 build |
|---|---|---|---|---|---|
| 1 | 6c24c197 | the BBN byte-pointer helper (c493b697) used `bbn_bptr`, which only exists with BBN | `pdp10-ki` did not compile | builds | no effect: KA has BBN=1, same code |
| 2 | 1519c2cd | TYMNET base: room and next pointer computed modulo the ring size the host keeps in core, with no check for 0 | SIGFPE (core dump) right after `SYSLOD$G`; what left the size at 0 was not traced | no crash since | built for KA too; only matters with a size of 0 |
| 3 | 48200d9e | KI `Mem_read`: a previous-context (PXCT) read of an AC fetched the previous block's word and then overwrote it with `get_reg(AB)` (since Cornwell's speed rewrite of 2021) | `SYSLOD$G` printed nothing; BUGHLT loop "MENTR - NO MORE AC BLOCKS"; first BUGCHK "ILLEG UUO FROM MON": the scheduler started job 0 at PPC 0.  TENEX keeps the caller's ACs in the previous context and copies them back with `XCTUM [BLT P,P]` at MRETN | SYSLOD then asks "CLOBBER THE DISC" and the refresh runs | KI-only code |
| 4 | 759e5750 | DDC: at the end of a sector the buffer was written to the file for function 2, which is the read (DRMDDC DRMSV7: 1 = write, 2 = read); a command for an unattached drum fell through to the file | drum file still 0 bytes after a whole install with 94 drum writes in the DDC debug log | drum file grows | DDC is built for KA and KI; no KA TENEX here attaches one |
| 5 | ce3cd598 | DDC: sector field taken as a page number (`>> 2`) but 128 words moved per "sector", count in a 7-bit field at bit 11.  The monitor uses 128-word sectors, 52 per track (13 pages), sector = 4 x page, and a 9-bit negative count ending at bit 13 (`617700,,adr` = -4) | after a DUMPER restore the EXEC died (TECO: ILLEG INSTRUCTION TRAP at 21420): its page 21 had been through the drum; the core page it was mapped to held a symbol-table word at offset 417 | EXEC and TECO fine after restores; files survive | as 4 |
| 6 | aad0dd12 | debugging aid: the RP10 transfer debug line names the drive | - | - | debug text only |

The C sources are CRLF except `kx10_ddc.c` (LF); all edits byte-preserving.  **KA10
regression**, run by me in `/var/tmp/tenex-zoo-fresh` (PORTOFFSET=320) with `pdp10-ka` built
at aad0dd12 put in place of the zoo's binary: System C install + `userland/test.sh` 14/14,
SRI-AI install + test 14/14, System C `rebuild.sh`: all six monitor files identical to the
seed.  The zoo's own binary was put back afterwards.

Tried and dropped: a KI version of the KA "TENEX idle loop" check (`AOJA 0,SCH0`).  It is
reached but cannot help: the monitor runs the DK10 at 1 ms, and the DK10 schedules itself
with `sim_activate_after` 330 us ahead, under simh's 1 ms minimum sleep.  An idle SUMEX takes
one host processor; making the DK10 a calibrated simh timer would be the fix.

### Monitor

| # | Where | Change |
|---|---|---|
| M1 | DDMP+34, +35 = `105617`, `105620` in Lars's `tenex.sav`: `TLNN 1,-1B31` / `JRST DDMP1S` ("NO MORE IN USE" / "CLEANED UP BY GARBAGE COLLECTOR") | both `JFCL`, deposited after the `load` in every do-file (`run/mkdo.py`); `NODDMPFIX=1` leaves them out.  This is SUMEX's own `repeat 0` of 1978 |

How M1 was found (all from the simulator, `tools/tnx.py`/`look1.py` on memory dumps):
TEST.TXT's data page was in core page 457 on the replaceable queue, clean, already written
to disk (sector 614410, seen in the RP10 debug log and in the image); its index block was
core page 456, *modified* (`CORMB` set), lock count 1 (held by page 457), OFN 42 with share
count 0 (closed); the index block's disk page (sector 614404) was all zeros and no word on
any pack pointed to 614410.  DDMP skips exactly such OFNs, GCCOR only reclaims a few pages
from the head of the replaceable queue, and HALT (EHLT) waits only for DDMP and the GC.  The
same situation does not arise for files whose pages leave core before the HALT, which is
why some files (EXEC.SAV in the negative run) survived and others did not.

## 4. The KI10 dirty-page mechanism, checked

`kisrv.mac` simulates the BBN pager with the KI10's paging.  A page failure executes the trap
instruction `.PGTRP` (an MUUO) in UPT/EPT 420, which enters `KITRPU`/`KITRPM`; `KIPTU`/`KIPTM`
take the page fail word from UPT 426 (exec) or 427 (user), walk TENEX's own page tables
(UPTA, PSB, MMAP; share and indirect pointers through the SPT), update the CST age and, for a
write reference (bit 35), set `CORMB` in CST0; then load the KI map halfword with read
access, and with write access only if `CORMB` is set and the TENEX pointer allows writing.
So the first write to a page mapped after a read must page-fail again; for user and file
pages nothing else sets `CORMB`.

Observed with a breakpoint action at `KIPTU+4` (`break 117103;e 1;continue`) during TECO use:
221 page failures; for exec page 750 the pair `000750000000` (read, no access) then
`000750000011` (A=1, W=0, write) three times: mapped read-only after the read, page fail on the
first write, then writable.  In the simulator the page fail word goes to UPT 426/427, UPT/EPT
420 is executed as a trap instruction, and the PC of the failing instruction is in UPT 425
(traces in `run/h8.log`).  The simulator walks the UPT on every reference (its TLB arrays only
serve MAP and EXAMINE), so it can never use a stale translation where a real KI10 could;
that can hide monitor bugs but not create them.

Not checked one by one: the other suspects from the BBN pager list (read-pause-write, EXCH,
BLT, byte instructions under XCT) on the KI paths.  Nothing in the runs pointed at them.

## 5. Not the simulator

* **DLUSER "? CAN'T CREATE USER x AS DIRECTORY NUMBER n, CONTINUING..."**: SUMEX's CRDIR
  returns +1 always (`jsys.mac` CRDIR4 `JRST MRETN`; 1973 JSYS manual "RETURNS +1: always");
  Lars's DLUSER source is the 1975 one ("ALLOW FOR CRDIR SKIPPING") and expects +2.  The
  directories are created.
* **MINI-DUMPER "IO DATA ERROR AT 2575"**: `<SUBSYS>DUMPER` restoring `<SUBSYS>DUMPER.SAV;1`
  over itself: PMAP onto a file page still mapped by the running DUMPER, RELMPG -> RELMP4
  ("can't delete file page still shared") -> PSI channel 11.  The TM10A reported no error.
  `RUN DTA0:DUMPER.SAV` restores the whole tape.  An install-procedure problem.
* **BUGCHK "HSTINI FAILED TO INIT HOSTNAME TABLES"** on the first start: no host file yet.
* **MACRO "ILLEG INST 47540000011"**: `install/subsys/pa1050.sav` is 0 bytes; with the IMSSS
  PA1050 MACRO 50 and 53A run.  DUMPER leaves the job connected to `<SUBSYS>`: CONNECT first.
* **"LOGGING TTY-NOT AVAILABLE"** on DC10 line 0: SUMEX's LOGDES is TTY0 and may not log in
  (ttysrv TTC7SK).  Line 1 (the second telnet connection) logs in.
* **Lost files after a clean HALT**: M1, a 1977 monitor bug.
* **Lars's TOPS-20 build**: rebuilt here from `build-tenex/mon` *on the SUMEX system itself*
  (MACRO 50 via PA1050, CCL `COM @ASSA.SMX`, LOADER with the `lodx.smx` lines, POSTLD;
  ~30 s of assembly; details NOTES.md item 24; result in `/var/tmp/tenex-ki/rebuilt/`) and compared with his `tenex.sav`/`tenex.swp`:
  the swappable monitor is identical, the resident one differs in 6 words: 20-22 (low-core
  leftovers of the building fork) and the three floating constants of SCHED's EXPFF table
  (`EXP 0.983471454` etc.), one unit in the last bit (his `200767423111`, here `...110`, the
  nearer value; MACRO 50 and MACRO 53A on the KI agree on `...110`).  Load breaks and the one
  undefined global (LKPBIT, an I4 symbol SUMEX itself removed in August 1977; it assembles as
  `TLZE 2,0` in both) are the same.  So the TOPS-20 build introduced no faults.
* My own artifact on the way: stopping simh with SIGKILL loses disk writes it still buffers
  (a whole "files lost" round was that).  `tools/stopsim.sh` now quits simh.

## 6. How to run it

```
cd /var/tmp/tenex-ki/run
./test.sh                            # fresh disks, everything, 15 PASS/FAIL lines (~5 min)
NODDMPFIX=1 ./test.sh                # the same without M1 (FILE-KEPT etc. fail)
python3 mkdo.py                      # writes install/full/full2/test/check/login/boot1 .do
../tools/startsim.sh install.do fresh  # empty disks -> EXEC "!" prompt, running
../tools/startsim.sh login.do        # SYSGO1 on the existing disks, logged in as OPERATOR
tmux -L zooki attach -t ki           # the CTY (Ctrl-\ for sim>; sim> quit)
../tools/tty.py 12700 'x' ...        # DC10 lines; open a dummy connection first (line 0)
../tools/stopsim.sh                  # clean stop
```
Media: `mkmedia.sh` (Lars's recipe with the zoo's tools) makes `syslod.dta`, `system.tap`;
`media/extra.tap` = imsss PA1050 (`pa1050.sav.20`), MACRO 53A (`xmacro.sav.1`), UDDT, SOS,
through the zoo's `ssave2sav.py -p`, written with `mini-dumper -c0f` (commands in NOTES.md).

## 7. Open problems, in order

1. **Simulator commits not yet in `ka10-simh-bbn`/aap**: to be reviewed and carried over
   (patches in `/var/tmp/tenex-ki/patches/`; the KA regression above is done).  M1 is a
   `deposit`; the monitor can now be rebuilt on the system itself (section 5), so a build
   with the 1978 source change is the clean way.
2. **No disk bootstrap**: every start loads `tenex.sav` with simh and needs the DECtape for
   the swappable monitor (SYSGO1) or the saved image (SYSGO).  SUMEX's BOOTS is not in the
   archive.
3. The other later SUMEX fixes in `pagem.smx.1` are not applied, in particular
   "24-Aug-81: Moved PLKV decrement after the DPB in SWPI1" (on the KI the DPB into a page
   table mapped read-only page-faults; with the lock count already decremented that is a
   window).  Not seen to fail here.
4. An idle SUMEX uses a whole host processor (DK10, see section 3).
5. Not exercised: TYMNET (only the crash fixed), the IMP/NCP (`set imp enabled bbn` is in
   hardware.do but nothing was connected), LPT, plotter, the second CPU (the monitor is
   DUAL=1 and runs as CPU0 alone).
6. EXEC 1.51 + PA1050 1.31 from different sources; FAIL from Lars untested beyond startup.
   The host `mini-dumper -x` died (SIGFPE) part way through the 1373-page dump tape of
   `<OPERATOR>` (the files needed had been extracted); not investigated.
7. Dates: typed as 1977 (two-digit year); the RP03 packs and drum are simh images in
   `run/media`, about 330 MB.

## 8. Notes for adding it to the zoo

* Layout as `system-c/`: `sumex/run.sh [install|boot|test]`, do-files generated like
  `run/mkdo.py` (strict sequence, each rule armed when the previous fired), media from the
  zoo's `ext/build-tenex` (already a submodule) and `ext/imsss` (PA1050 etc.), `ext/tools`.
* `setup.sh` would also build `pdp10-ki` from `ext/ka10-simh` (with the commits above).
* Monitor: the deposit of M1, or (better) a `sumex/rebuild.sh` in the style of
  `system-c/rebuild.sh` that does on the SUMEX system what was done by hand here: sources as
  `<OPERATOR>` (or a `<MON>` made by DLUSER), STENEX.REL with the `stenex.run` preamble, CCL
  `COM @ASSA.SMX`, the `lodx.smx` LOADER lines (SYS: -> DSK:, no FORLIB), SSAVE, START,
  SSAVE, DUMPER out, split with `ssave2sav.py` + `dump` exactly as for System C.  With the
  two DDMP lines removed from `pagem.mac` that gives a monitor with SUMEX's own fix.
* Userland: Lars's DLUSER complains (harmless) and his PA1050 is empty; the imsss PA1050,
  MACRO 53A, UDDT, SOS work.  A `<MON>` directory and a GUEST would go into USERS.TXT.
