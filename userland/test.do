; Smoke test of the installed userland (userland/test.sh; run.sh test): boot
; from the packs; as GUEST: SNDMSG to OPERATOR, TELNET lists the host table
; ("connection.to ?"), FTP starts; LOGOUT; as OPERATOR: READMAIL reads the
; message, SYSJOB is asked for STATUS (its answer goes to line 0, the
; operator's log, line0.log); halt TENEX and leave the simulator.  The EXEC
; is EXEC 1.54 throughout.  Run from system-c/.
;
; All expect rules are armed at once (see rebuild.do); every string here is
; either unique in the run or the next of its kind, in order.
send delay=1M
set console log=%LOG%
do simh/hardware.do
expect "TENEX IN OPERATION" sleep 3; send "\003"; continue
expect "EXEC 1.54\r\n@" send "LOGIN GUEST SECRET 1\r"; continue
expect " ON TTY" send after=20M "SNDMSG\r"; continue
expect "To (? for help):" send "OPERATOR\r"; continue
expect "cc (? for help):" send "\r"; continue
expect "Subject: " send "REBUILT USERLAND\r"; continue
expect "Message (? for help):" send "MAIL FROM THE REBUILT USERLAND.\r\032"; continue
expect "Q,S,?,carriage-return:" send "\r"; continue
expect "OPERATOR -- ok" send after=20M "TELNET\r"; continue
; "CONN" and space: TELNET completes "CONNection.to "; "?" lists the hosts
expect "for help.\r\n#" send "CONN ?"; continue
expect "BBN-TENEXB" send after=10M "\025\003"; continue
; the first control-C to come back is TELNET's, the second FTP's
expect "^C\r\n@" send "FTP\r"; continue
expect "User process 1.22.0" send after=10M "\003"; continue
expect "^C\r\n@" send "LOGOUT\r"; continue
expect "LOGOUT\r\n" send after=20M "\003"; continue
expect "EXEC 1.54\r\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "[YOU HAVE NEW MAIL]" send after=10M "READMAIL\r"; continue
expect "TYPE ? FOR HELP" send "\r"; continue
expect "-------\r\n@" send "ENABLE OPERATOR\r"; continue
; SYSJOB reads <SYSTEM>SYSJOB.COMMANDS every 15 seconds; STATUS lists the
; jobs it runs on line 0.  COPY wants a RETURN for "[New file]".
expect "ENABLE \r\n!" send "COPY TTY: <SYSTEM>SYSJOB.COMMANDS\r"; continue
expect "SYSJOB.COMMANDS [New file]" send "\rSTATUS\r\032"; continue
expect "^Z\r\n!" send after=%WAIT% "QUIT\r"; continue
; (not "!QUIT": a match clears what was matched, and the "!" went with it)
expect "QUIT\r\n." send "H."; continue
expect "HALT TENEX.\r\n." exit
do simh/diskboot.do
continue
