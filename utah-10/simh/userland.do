; The programs from the DUMPER tape (mkmedia.sh: media/userland.list), with
; the 1971 DUMPER (128-tenex/dumper.mac) into the directories they were
; dumped from, then a look at <SYSTEM> and <SUBSYS>.
expect "\n!" attach -r mta0 %USERTAPE%; send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
expect "DONE." send "\r"; continue
expect "\n!" detach mta0; send "DIRECTORY <SYSTEM>\r"; continue
expect "\n!" send "DIRECTORY <SUBSYS>\r"; continue
