# The Feb 1972 monitor manual against what we run

"TENEX Monitor Manual", February 1972 (`tenex_doc/MonitorTechSummary_Feb72.pdf`),
section II, "Building a System": the procedures a new installation was given.
It describes monitor 1.28; we run 1.29 (system B, and system A lite of June
1972).  What was tried is marked; the rest is read from the manual only.

## Matches (tried)

| Manual | What we see |
|--------|-------------|
| Boot DECtape with two save files, resident and swappable; the swappable one must be called `TENEX.SWP` | `media/syslod*.dta` has exactly that; the monitor spins DTA0 and loads `TENEX.SWP` |
| Resident image starts at 100, which jumps to exec DDT | `go 100` lands in EDDT; symbols work |
| **Normal start, disk kept: `SYSGO1$G`** | works on B and on A lite; `run.sh restart` uses it now.  Prints `TENEX RESTARTING, WAIT... NO CHECKDSK` and the EXEC asks for the date |
| Refresh: `SYSLOD$G` | works; 1.29 first asks `DO YOU REALLY WANT TO CLOBBER THE DISC BY RE-INITIALIZING?`, which the manual (1.28) does not have |
| Messages for missing files, "NO CHECKDSK", "NO EXEC" | both seen on a fresh disk |
| First job comes up in the mini-exec, prompt `.`, commands by first letter and completed by the system | as described: `I`→`INIT BIT TABLE`, `G`→`GET FILE`, `S`→`START`, `H`→`HALT TENEX`, `E`, `R` |
| `.INIT BIT TABLE.`, then `READ BAD SPOTS FROM FILE`, answer `TTY:` and control-Z | exactly so (`simh/syslod-129.do`) |
| `.GET FILE DTA0:EXEC.SAV`, `.START.`, set date, `GET` and `SSAVE 0 777 <SYSTEM>EXEC.SAV` | exactly so (`simh/setup-129.do`) |
| DLUSER: `DUMP OR LOAD? L`, `FILE:` user list | same dialogue; we run it from the EXEC instead of the mini-exec |
| Needed afterwards: `<ACCOUNTS>`, `<SYSTEM>ERROR.MNEMONICS`, `<SYSTEM>EXEC.SAV`, `<SUBSYS>PA1050.SAV`, `<PMFDIR0>` | all installed by `run.sh full` |
| Stopping: `ENABLE`, `QUIT`, `HALT TENEX.` | as described; the monitor ends in a loop at one PC ("lights become stable") |
| Stopping from the switches: bit 2 into location 20, wait, bit 0 into location 20 | tried with `deposit 20 100000000000`, a few seconds, `deposit 20 400000000000`: the monitor clears the word after the first and ends at the same PC as `HALT TENEX` |
| Building: `SAVE 20 (TO) end`, `SAVE 240000 (TO) nnn777`, POSTLD's "nnn IS LAST PAGE OF SWAPPABLE CODE" | same steps in our rebuilds; POSTLD reports 273 (B) and 276 (A) where the manual's 1.28 example has 272 |

## Differences

* We put the resident image into memory with the simulator's `load` command.
  The manual presses READIN, lets TENDMP come up from the DECtape and types
  `MS1 S0` to it.  The boot blocks are on our tape; the READIN path is untried.
* The manual says a start from DECtape also writes the monitor to a reserved
  disk area, after which the short `RLRMON.SAV` is enough to boot from disk.
  Untried (POSTLD does write `RLRMON.SAV` in our builds).
* There is no CHECKDSK on our systems, so the consistency check at start-up
  never runs.
* `DBUGSW` and the breakpoints the manual sets for BUGHLT/BUGCHK before the
  first start are left as they are in the image.
* DUMPER from the mini-exec to reload a whole disk from magtape (step 12a):
  untried; system B has no magtape at all.

## Section III, "System Debugging" (tried on system A lite)

| Manual | What we see |
|--------|-------------|
| Entry points: 100 EDDT, 140 soft restart, 146 reload from disk and restart, 147 total restart | 100 as used at every boot.  **140 works**: stop the simulator, `go 140`, and the logged-in job carries on (`SYSTAT` shows the same jobs and uptime).  146 and 147 untried |
| Location 20 as "console switches": bit 0 stall the scheduler, bit 1 run one job only, bit 2 force the job 0 backup | bit 2 then bit 0 tried as the manual's switch shutdown: works |
| Mini-exec commands: EXEC, GET FILE, START, DUMP ON FILE, RESET, MOUNT DTA, BLT SWP MON, INIT BIT TABLE, HALT TENEX, WRITE MON SYM TAB, `/` (MDDT), `!` (user DDT), `^` (return) | every one is there under its first letter and completes its name as described; control-P aborts with `ABORT`; `^` returns to the interrupted EXEC |
| MDDT, the monitor DDT, needs `<SYSTEM>MDDT.SAV`, made by running PMDDT | `/` and `!` answer `NO MDDT FILE`: we have neither PMDDT nor an MDDT for 1.29 (the IMSSS tapes have later MDDT sources and binaries) |
| Rewriting the swappable monitor on the boot DECtape: `RESET`, `BLT SWP MON`, `DUMP ON FILE DTA0:TENEX.SWP` | `BLT SWP MON.` runs; writing the tape untried |
| `BUG(type,<string>)`, BUGSTRINGS.TXT and BUGTABLE.IMG written at load time | POSTLD writes both in our builds; `<SYSTEM>BUGTABLE.IMG` is installed |
| DBUGSW 0/1/2 and breakpoints 7 and 8 at BUGCHK/BUGHLT | not set up and not examined: DBUGSW is whatever the image has |

Section VIII ("Privileged Subsystems") is almost entirely the accounting
program ACCT10 and CHKPNT; neither survives in the archive.

## Not yet compared

Sections IV to VII (address spaces, monitor tables, adding a device, file
system tables) against the 1.29 sources.
