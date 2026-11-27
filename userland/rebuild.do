; Rebuild the userland on System C (userland/rebuild.sh; run.sh userland):
; boot from the packs, make <USERLAND>, load the sources from %SRCTAPE% with
; DUMPER, RUNFIL BUILD.CMD (MACRO 53A, FAIL 12, LOADER 57, SAVE/SSAVE), dump
; <USERLAND> to %OUTTAPE% with DUMPER, halt TENEX and leave the simulator.
; Run from system-c/ (the paths of the do-files there).
;
; As in ../system-c/rebuild.do: all expect rules are armed at once, so a
; string must not occur in the output before the moment it is meant for;
; rules with the same string fire in order.  The prompts "@" and "!" are
; used only before RUNFIL (whose EXEC and programs print both), and after it
; the echo of the command typed.
send delay=1M
set console log=%LOG%
do simh/hardware.do
attach -r mta0 %SRCTAPE%
expect "TENEX IN OPERATION" send after=50M "\003"; continue
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE OPERATOR\r"; continue
; ^ECREATE: [NEW] (or [OLD] on a second run), the superpassword, then the
; subcommand DISK (storage limit, pages) and an empty line, and confirm.
expect "\n!" send "\005CREATE USERLAND USERLAND,\r"; continue
expect "[SUPERPASSWORD:]" send "GUESS\r"; continue
expect "\n!!" send "DISK 20000\r"; continue
expect "\n!!" send "\r"; continue
expect "[CONFIRM]" send "\rCONNECT USERLAND\r"; continue
; an empty <USERLAND> (on a second run: all versions of everything deleted
; and expunged; in an empty directory DELETE says " ?"), then the sources,
; from the tape, into it
expect "CONNECT USERLAND\r\n!" send "DELETE *.*;*\r"; continue
expect "DELETE *.*;*\r" send after=20M "EXPUNGE\r"; continue
expect "EXPUNGE\r\n!" send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
; the build: RUNFIL types BUILD.CMD at an EXEC of its own (not enabled;
; BUILD.CMD enables it for its moment in <SYSTEM>, see mksrc.sh)
expect "DONE.\r\n!" send "RUNFIL\r"; continue
expect "COMMANDS FROM FILE:" send "BUILD.CMD\r"; continue
; out: DUMPER, not enabled, dumps the connected directory, <USERLAND>; then
; it waits for LPT:, which System C does not have: two control-C, and
; ../lib/dumphalt.do (see there) gets the EXEC back and halts TENEX
expect "FINISHED.\r\n!" send "DISABLE\r"; continue
expect "DISABLE\r\n@" detach mta0; attach -q mta0 %OUTTAPE%; send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "D"; continue
expect "TYPE IDENTIFICATION INFO:" send "USERLAND REBUILD\r"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TOTAL PAGES DUMPED =" send after=30M "\003\003"; do ../lib/dumphalt.do; continue
do simh/diskboot.do
continue
