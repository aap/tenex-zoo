; Smoke test of the installed userland (userland/test.sh; run.sh test): boot
; from the packs; as GUEST: SNDMSG to OPERATOR, TELNET lists the host table
; ("connection.to ?"), FTP starts, INTERLISP adds, defines a function and
; calls it; LOGOUT; as OPERATOR: READMAIL reads the message, SYSJOB is asked
; for STATUS (its answer goes to line 0, the operator's log, line0.log); halt
; TENEX and leave the simulator.  The EXEC is EXEC 1.54 throughout.  Run
; from system-c/ or sri-ai/: simh/testlogin.do there brings the system from
; the boot to GUEST's login, %CTYNL% (run.sh) is the CTY's line end, and
; %RMANSWER% (test.sh) the answer to READMAIL.
;
; All expect rules are armed at once (see rebuild.do); every string here is
; either unique in the run or the next of its kind, in order.
send delay=1M
set console log=%LOG%
do simh/hardware.do
do simh/testlogin.do
expect " ON TTY" send after=20M "SNDMSG\r"; continue
expect "To (? for help):" send "OPERATOR\r"; continue
expect "cc (? for help):" send "\r"; continue
expect "Subject: " send "REBUILT USERLAND\r"; continue
expect "Message (? for help):" send "MAIL FROM THE REBUILT USERLAND.\r\032"; continue
expect "Q,S,?,carriage-return:" send "\r"; continue
expect "OPERATOR -- ok" send after=20M "TELNET\r"; continue
; "CONN" and space: TELNET completes "CONNection.to "; "?" lists the hosts
expect "for help.%CTYNL%#" send "CONN ?"; continue
expect "BBN-TENEXB" send after=10M "\025\003"; continue
; the first control-C to come back is TELNET's, the second FTP's
expect "^C%CTYNL%@" send "FTP\r"; continue
expect "User process 1.22.0" send after=10M "\003"; continue
expect "^C%CTYNL%@" send "LISP\r"; continue
; INTERLISP prompts with "_" on a new line (its first "_" of the run).  The
; reader takes a list at its closing parenthesis, so no RETURN after it (it
; would be read as the start of the next line).  (LOGOUT) goes back to the EXEC.
expect "%CTYNL%_" send "(PLUS 2 3)"; continue
expect "%CTYNL%5%CTYNL%_" send "(DEFINEQ (SQUARE (X) (TIMES X X)))"; continue
expect "%CTYNL%(SQUARE)%CTYNL%_" send "(SQUARE 12)"; continue
expect "%CTYNL%144%CTYNL%_" send "(LOGOUT)"; continue
expect "(LOGOUT)%CTYNL%@" send "LOGOUT\r"; continue
; (after the end of LOGOUT's message: a control-C that comes while the job
; is still logging out is lost)
expect " USED " send after=30M "\003"; continue
expect "EXEC 1.54%CTYNL%@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "[YOU HAVE NEW MAIL]" send after=10M "READMAIL\r"; continue
; a RETURN prints the new mail (System C).  On SRI-AI it says "? Need a
; date" (1.33; not traced), so there RMANSWER is D, and the date is given.
expect "TYPE ? FOR HELP" send "%RMANSWER%"; continue
expect "*Date: " send "1/1/75\r"; send after=10M "\r"; continue
expect "-------%CTYNL%@" send "ENABLE OPERATOR\r"; continue
; SYSJOB reads <SYSTEM>SYSJOB.COMMANDS every 15 seconds; STATUS lists the
; jobs it runs on line 0.  COPY wants a RETURN for "[New file]" (or "[New
; version]", when SYSJOB did not take the file of an earlier run).
expect "ENABLE %CTYNL%!" send "COPY TTY: <SYSTEM>SYSJOB.COMMANDS\r"; continue
expect "SYSJOB.COMMANDS [New " send "\rSTATUS\r\032"; continue
; SYSJOB deletes the file when it has read it: DIRECTORY until the file is
; no longer listed (or no longer there at all), then WAIT more instructions
; for its answer on line 0 (test.sh), then QUIT
expect "^Z%CTYNL%!" send after=100M "DIRECTORY <SYSTEM>SYSJOB.COMMANDS\r"; continue
expect -p "%CTYNL% SYSJOB.COMMANDS;" send after=100M "DIRECTORY <SYSTEM>SYSJOB.COMMANDS\r"; continue
expect "<SYSTEM>%CTYNL%%CTYNL%!" send after=%WAIT% "QUIT\r"; continue
expect "SYSJOB.COMMANDS ?" send after=%WAIT% "QUIT\r"; continue
; (not "!QUIT": a match clears what was matched, and the "!" went with it)
expect "QUIT%CTYNL%." send "H."; continue
expect "HALT TENEX." do ../lib/halted.do; continue
do simh/diskboot.do
continue
