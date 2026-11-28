; Load the SUMEX userland tape (mktape.sh, %USERTAPE%, on MTA0 from the
; start: simh/hardware.do) with DUMPER.  Then the mini-exec's job logs out,
; control-C starts a job with <SYSTEM>EXEC.SAV, and OPERATOR logs in and
; enables: the install ends at "!".
expect "\n!" send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
expect "\n!" send "LOGOUT\r"; continue
expect " USED " send after=30M "\003"; continue
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE\r"; continue
expect "\n!" send "DIRECTORY <SYSTEM>\r"; continue
expect "\n!" send "DIRECTORY <SUBSYS>\r"; continue
