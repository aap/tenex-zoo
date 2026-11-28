; Rebuild SUMEX's monitor on SUMEX (rebuild.sh; run.sh rebuild): boot from
; the packs, empty <MON>, load the sources from %SRCTAPE% with DUMPER, RUNFIL
; REBUILD.CMD (MACRO 50 for STENEX, CCL COM @ASSA.SMX, LOADER, SSAVE, POSTLD,
; SSAVE), dump <MON> to %OUTTAPE% with DUMPER, halt TENEX and leave the
; simulator.
;
; As in ../system-c/rebuild.do: all expect rules are armed at once, so a
; string must not occur in the output before the moment it is meant for;
; rules with the same string fire in order.  Hence the prompts "@" and "!"
; are used only before RUNFIL (whose EXEC prints both), and after it the
; echo of what was typed.
send delay=1M
set console log=%LOG%
do simh/hardware.do
detach mta0
attach -r mta0 %SRCTAPE%
; the boot (simh/diskboot.do or simh/dtaboot.do) answers the date; the EXEC
; on the CTY then prompts
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE\r"; continue
; <MON> is made by DLUSER (mkmedia.sh).  Emptied first: CCL's COMPILE skips
; a source whose .SRL is newer, and leaves a VERSIO.MAC one version up.
expect "\n!" send "CONNECT MON\r"; continue
expect "\n!" send "DELETE *.*;*\r"; continue
expect "\n!" send "EXPUNGE\r"; continue
; the sources, from the tape, into <MON>
expect "\n!" send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
; the build: RUNFIL types REBUILD.CMD at an EXEC of its own
expect "\n!" send "RUNFIL\r"; continue
expect "COMMANDS FROM FILE:" send "REBUILD.CMD\r"; continue
; out: DUMPER dumps <MON> to a new tape; then QUIT to the mini-exec, H (HALT
; TENEX) and . to confirm
expect "FINISHED." detach mta0; attach -q -n mta0 %OUTTAPE%; send after=10M "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "D"; continue
expect "DUMP WHOLE DISC?" send "N"; continue
expect "SPECIFIC USERS?" send "Y"; continue
expect "USERS:" send "MON\r"; continue
expect "INCREMENTAL DUMP?" send "N"; continue
expect "TYPE IDENTIFICATION INFO:" send "SUMEX REBUILD\r"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TOTAL PAGES DUMPED =" send after=10M "QUIT\r"; continue
expect "QUIT\r\n." send "H."; continue
expect "HALT TENEX." do ../lib/halted.do; continue
do simh/%BOOT%.do
continue
