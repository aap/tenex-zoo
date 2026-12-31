; Rebuild UTAH-10's monitor on UTAH-10 (rebuild.sh; run.sh rebuild): boot
; from the packs, log in as OPERATOR, load the sources and the tools from
; %SRCTAPE% with the 1971 DUMPER (into <MON>, which it leaves connected),
; RUNFIL MONITOR.CMD (MACRO 53A, FAIL, LOADER 55(64), DDT, POSTLD), dump <MON>
; to %OUTTAPE% with DUMPER, halt TENEX and leave the simulator.
;
; All expect rules are armed at once, so a string must not occur in the
; output before the moment it is meant for; rules with the same string fire
; in order (the two DUMPER dialogues share their questions).
send delay=1M
set console log=%LOG%
do simh/hardware.do
attach -r mta0 %SRCTAPE%
expect "\n" sleep 1; send "SYSGO1\033G"; continue
expect "MM/DD/YY HH:MM --" send "%UDATE%\r"; continue
expect "PLEASE RECONFIRM:" send "\r"; continue
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE\r"; continue
expect "\n!" send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
expect "DONE.\r\n!" send "RUNFIL\r"; continue
; (RUNFIL clears the typeahead after its question)
expect "COMMANDS FROM FILE:" send after=20M "MONITOR.CMD\r"; continue
; out: DUMPER dumps <MON>.  Afterwards it wants its listing on LPT:, which
; UTAH-10 does not have, and stops ("ILLEG INST"): the EXEC is back.
expect "FINISHED.\r\n!" detach mta0; attach -q mta0 %OUTTAPE%; send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "D"; continue
expect "DUMP WHOLE DISC?" send "N"; continue
expect "SPECIFIC USERS?" send "Y"; continue
expect "USERS:" send "MON\r"; continue
expect "INCREMENTAL DUMP?" send "N"; continue
expect "TYPE IDENTIFICATION INFO:" send "UTAH-10 REBUILD\r"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TOTAL PAGES DUMPED =" do simh/halt.do; continue
do simh/load.do
continue
