; test.sh, part 2 (run.sh check): boot from the packs as run.sh does, then
; as OPERATOR: TYPE TEST.TXT and RUN HELLO.SAV (both written before the HALT
; of part 1), TECO starts, SYSTAT; LOGOUT, and GUEST logs in after a
; control-C; halt TENEX and leave the simulator.
send delay=1M
set console log=%LOG%
do simh/hardware.do
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE\r"; continue
expect "\n!" send "TYPE TEST.TXT\r"; continue
expect "\n!" send "RUN HELLO.SAV\r"; continue
expect "\n!" send "TECO\r"; continue
expect "\n*" send "\003"; continue
expect "\n!" send "SYSTAT\r"; continue
expect "\n!" send "LOGOUT\r"; continue
; (after the end of LOGOUT's message: a control-C that comes while the job
; is still logging out is lost)
expect " USED " send after=30M "\003"; continue
expect "\n@" send "LOGIN GUEST SECRET 1\r"; continue
expect "\n@" send "DIRECTORY\r"; continue
expect "\n@" send "LOGOUT\r"; continue
expect " USED " send after=30M "\003"; continue
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE\r"; continue
expect "\n!" send "QUIT\r"; continue
expect "QUIT\r\n." send "H."; continue
expect "HALT TENEX." do ../lib/halted.do; continue
do simh/%BOOT%.do
continue
