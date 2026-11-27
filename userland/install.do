; Load the userland tape (userland/mktape.sh, %USERTAPE%) with DUMPER; OPERATOR
; is enabled at "!".  Then EXEC 1.54 becomes <SYSTEM>EXEC.SAV;15400 (the newest
; version, so the monitor starts it from the next login on) and the host table
; gets the name the monitor reads at start-up.  All expect strings of a run
; are armed at once, so each must be unique in the whole install; the long
; RENAME line wraps inside its "[New file]", hence the match on the name.
expect "\n!" attach -r mta0 %USERTAPE%; send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
expect "\n!" send "RENAME <SYSTEM>EXEC154.SAV <SYSTEM>EXEC.SAV;15400\r"; continue
expect "[New version]" send "\r"; continue
expect "\n!" send "RENAME <SYSTEM>HOSTS.TXT <SYSTEM>HOST-NAME\026/DESCRIPTOR-FILE.TXT\r"; continue
expect "DESCRIPTOR-FILE.TXT [" send "\r"; continue
expect "\n!" send "DIRECTORY <SYSTEM>\r"; continue
expect "\n!" detach mta0; send "DIRECTORY <SUBSYS>\r"; continue
