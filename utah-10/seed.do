; Build UTAH-10's seed on System C (mkseed.sh): boot System C from its packs,
; make <UTAH10>, load the sources and tools from %SRCTAPE% with DUMPER, RUNFIL
; %CMDFILE% (MACRO 53A, FAIL, LOADER 55, POSTLD, the EXEC and the programs for
; 1.28), dump <UTAH10> to %OUTTAPE% with DUMPER, halt TENEX, leave the
; simulator.  Run from ../system-c (its do-files); the same steps as
; ../userland/rebuild.do, see there for the rules of the expect strings.
send delay=1M
set console log=%LOG%
do simh/hardware.do
attach -r mta0 %SRCTAPE%
expect "TENEX IN OPERATION" send after=50M "\003"; continue
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE OPERATOR\r"; continue
expect "\n!" send "\005CREATE UTAH10 UTAH10,\r"; continue
expect "[SUPERPASSWORD:]" send "GUESS\r"; continue
expect "\n!!" send "DISK 20000\r"; continue
expect "\n!!" send "\r"; continue
expect "[CONFIRM]" send "\rCONNECT UTAH10\r"; continue
expect "CONNECT UTAH10\r\n!" send "DELETE *.*;*\r"; continue
expect "DELETE *.*;*\r" send after=20M "EXPUNGE\r"; continue
expect "EXPUNGE\r\n!" send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
expect "DONE.\r\n!" send "RUNFIL\r"; continue
expect "COMMANDS FROM FILE:" send "%CMDFILE%\r"; continue
expect "FINISHED.\r\n!" send "DISABLE\r"; continue
expect "DISABLE\r\n@" detach mta0; attach -q mta0 %OUTTAPE%; send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "D"; continue
expect "TYPE IDENTIFICATION INFO:" send "UTAH-10 SEED\r"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TOTAL PAGES DUMPED =" send after=30M "\003\003"; do ../lib/dumphalt.do; continue
do simh/diskboot.do
continue
