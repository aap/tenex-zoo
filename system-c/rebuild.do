; Rebuild System C's monitor on System C (rebuild.sh; run.sh rebuild): boot
; from the packs, make <MON>, load the sources from %SRCTAPE% with DUMPER,
; RUNFIL REBUILD.CMD (MACRO 53A, LOADER 57, SSAVE, POSTLD, SSAVE), dump <MON>
; to %OUTTAPE% with DUMPER, halt TENEX and leave the simulator.
;
; All expect rules are armed at once, so a string must not occur in the
; output before the moment it is meant for; rules with the same string fire
; in order.  Hence the prompts "@" and "!" are used only before RUNFIL (whose
; EXEC and MACRO print both), and after it the echo of the command typed.
send delay=1M
set console log=%LOG%
do simh/hardware.do
attach -r mta0 %SRCTAPE%
expect "TENEX IN OPERATION" sleep 3; send "\003"; continue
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
expect "CONNECT MON\r\n!" send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
; the build: RUNFIL types REBUILD.CMD at an EXEC of its own
expect "DONE.\r\n!" send "RUNFIL\r"; continue
expect "COMMANDS FROM FILE:" send "REBUILD.CMD\r"; continue
; out: DUMPER, not enabled, dumps the connected directory, <MON>.  Then it
; wants to print its listing on LPT:, which System C does not have (no
; LPTDVF: "[LPT: Busy-", the monitor retries the OPENF every 3 s); the first
; control-C there is lost, the second one gets the EXEC.  (Not matched on
; "[LPT: Busy-": the match would use up the text the next rule needs.)
expect "FINISHED.\r\n!" send "DISABLE\r"; continue
expect "DISABLE\r\n@" detach mta0; attach -q mta0 %OUTTAPE%; send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "D"; continue
expect "TYPE IDENTIFICATION INFO:" send "SYSTEM C REBUILD\r"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TOTAL PAGES DUMPED =" send after=30M "\003\003"; continue
; shut down: QUIT to the mini-exec, H (HALT TENEX) and . to confirm
expect "Busy-^C\r\n@" send "ENABLE OPERATOR\rQUIT\r"; continue
expect "!QUIT\r\n." send "H."; continue
expect "HALT TENEX.\r\n." detach mta0; exit
do simh/diskboot.do
continue
