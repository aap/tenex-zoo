; Network test (net/test.sh; run.sh nettest net), the same on both systems,
; which run at the same time: boot from the packs; as GUEST make a text
; file, FTP to the other system (%PEER%): log in, SEND the file there as
; %ME%.TXT (the other system sends its own to GUEST too), GET it back as
; BACK.TXT, DIR; SNDMSG to GUEST@%PEER% and to NOBODY@%PEER%; TYPE
; BACK.TXT; wait %WAITMAIL% instructions for the other system's mail, log in
; again (the EXEC says [YOU HAVE NEW MAIL]) and READMAIL; as OPERATOR halt
; TENEX and leave the simulator.  Run from system-c/ or sri-ai/:
; simh/testlogin.do there brings the system to GUEST's login, %CTYNL% is
; the CTY's line end (run.sh), %ME% this system's host name, %RMANSWER% the
; answer to READMAIL (test.sh, as for ../userland/test.do).
;
; All expect rules are armed at once (see ../userland/rebuild.do); every
; string here is either unique in the run or the next of its kind, in order.
send delay=1M
set console log=%LOG%
do simh/hardware.do
do simh/testlogin.do
; the file: two lines, ended by control-Z
expect " ON TTY" send after=20M "COPY TTY: HELLO.TXT\r"; continue
expect "HELLO.TXT [New" send "\r"; send after=5M "NETTEST FILE FROM %ME%.\rLINE TWO.\r\032"; continue
expect "^Z%CTYNL%@" send "FTP\r"; continue
; FTP connects with the host name at its "*".  Until the network is up (the
; other system and its IMP may still be starting) it says "Can't connect to
; server because ...": try again a little later.
expect "FTP User process 1.22.0" send "%PEER%\r"; continue
expect -p "Can't connect to server" send after=300M "%PEER%\r"; continue
expect "FTP Server 1.43" send after=5M "LOGIN GUEST SECRET 1\r"; continue
; SEND local-file, [Confirm], remote-file; GET remote-file, local-file,
; [New file]; DIR, local-file TTY:, [Confirm].  Each transfer ends with the
; server's "Transfer completed."
expect "Login completed." send "SEND HELLO.TXT\r"; continue
expect "HELLO.TXT [Confirm]" send "\r"; continue
expect "to remote-file" send "%ME%.TXT\r"; continue
expect "Transfer completed." send after=5M "GET %ME%.TXT\r"; continue
expect "to local-file " send "BACK.TXT\r"; continue
expect "BACK.TXT [New" send "\r"; continue
expect "Transfer completed." send after=5M "DIR\r"; continue
expect "to local-file:" send "TTY:\r"; continue
expect "TTY: [Confirm]" send "\r"; continue
; (a TENEX user FTP may print the server's reply before the listing)
expect "Transfer completed." send after=50M "BYE\r"; continue
expect "*BYE" send "QUIT\r"; continue
; mail: to GUEST there, and to a user it does not have
expect "*QUIT%CTYNL%@" send "SNDMSG\r"; continue
expect "To (? for help):" send "GUEST@%PEER%\r"; continue
expect "cc (? for help):" send "\r"; continue
expect "Subject: " send "NETTEST\r"; continue
expect "Message (? for help):" send "NETWORK MAIL FROM %ME%.\r\032"; continue
expect "Q,S,?,carriage-return:" send "\r"; continue
expect "GUEST at %PEER% -- " send after=10M "SNDMSG\r"; continue
expect "To (? for help):" send "NOBODY@%PEER%\r"; continue
expect "cc (? for help):" send "\r"; continue
expect "Subject: " send "NETTEST\r"; continue
expect "Message (? for help):" send "TO NOBODY.\r\032"; continue
expect "Q,S,?,carriage-return:" send "\r"; continue
; the file that came back; then time for the other system's mail
expect "NOBODY at %PEER% -- " send after=10M "TYPE BACK.TXT\r"; continue
expect "@TYPE BACK.TXT" send after=%WAITMAIL% "LOGOUT\r"; continue
; (a control-C that comes while the job is still logging out is lost)
expect " USED " send after=30M "\003"; continue
expect "EXEC 1.54%CTYNL%@" send "LOGIN GUEST SECRET 1\r"; continue
expect " ON TTY" send after=20M "READMAIL\r"; continue
expect "TYPE ? FOR HELP" send "%RMANSWER%"; continue
expect "*Date: " send "1/1/75\r"; send after=10M "\r"; continue
expect "-------%CTYNL%@" send "LOGOUT\r"; continue
; as OPERATOR: halt TENEX
expect " USED " send after=30M "\003"; continue
expect "EXEC 1.54%CTYNL%@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect " ON TTY" send after=20M "ENABLE OPERATOR\r"; continue
expect "ENABLE %CTYNL%!" send "QUIT\r"; continue
expect "QUIT%CTYNL%." send "H."; continue
expect "HALT TENEX." do ../lib/halted.do; continue
do simh/diskboot.do
continue
