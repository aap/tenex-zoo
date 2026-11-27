; Rebuild SRI-AI's monitor on SRI-AI (rebuild.sh; run.sh rebuild): boot from
; the packs, make <MON>, load the sources from %SRCTAPE% with DUMPER, RUNFIL
; REBUILD.CMD (MACRO 53A twice, LOADER 57, SSAVE, POSTLD, SSAVE), dump <MON> to
; %OUTTAPE% with DUMPER, halt TENEX and leave the simulator.
;
; As in ../system-c/rebuild.do: all expect rules are armed at once, so a
; string must not occur in the output before the moment it is meant for;
; rules with the same string fire in order.  Hence the prompts "@" and "!"
; are used only before RUNFIL (whose EXEC and MACRO print both), and after it
; the echo of the command typed.  SRI's CTY puts five rubouts between CR and
; LF: %CTYNL% (run.sh) is that line end.
send delay=1M
set console log=%LOG%
do simh/hardware.do
attach -r mta0 %SRCTAPE%
; simh/diskboot.do answers the date; the EXEC on the CTY then prompts
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE OPERATOR\r"; continue
; ^ECREATE: [NEW] (or [OLD] on a second run), the superpassword, then the
; subcommand DISK (storage limit, pages) and an empty line, and confirm.
expect "\n!" send "\005CREATE MON MON,\r"; continue
expect "[SUPERPASSWORD:]" send "GUESS\r"; continue
expect "\n!!" send "DISK 20000\r"; continue
expect "\n!!" send "\r"; continue
expect "[CONFIRM]" send "\rCONNECT MON\r"; continue
; the sources, from the tape, into <MON>
expect "CONNECT MON%CTYNL%!" send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
; the build: RUNFIL types REBUILD.CMD at an EXEC of its own
expect "DONE.%CTYNL%!" send "RUNFIL\r"; continue
expect "COMMANDS FROM FILE:" send "REBUILD.CMD\r"; continue
; out: DUMPER, not enabled, dumps the connected directory, <MON>.  Then it
; prints its listing on LPT:.  The emulated LP10 drops a DATAO that follows a
; CONO without the done bit (kx10_lp.c), and SRI's LINEPR starts every
; buffer after the first so (LPTST1): the printer stops after two buffers
; and DUMPER, with the CTY, hangs for good.  So the printer is detached
; first: off line, LPT: is "busy", as on System C (no LPT: at all); two
; control-C, and ../lib/dumphalt.do (see there) gets the EXEC back and halts.
expect "FINISHED.%CTYNL%!" send "DISABLE\r"; continue
expect "DISABLE%CTYNL%@" detach lpt; detach mta0; attach -q mta0 %OUTTAPE%; send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "D"; continue
expect "TYPE IDENTIFICATION INFO:" send "SRI-AI REBUILD\r"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TOTAL PAGES DUMPED =" send after=30M "\003\003"; do ../lib/dumphalt.do; continue
do simh/diskboot.do
continue
