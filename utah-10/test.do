; Scripted session on the installed UTAH-10 (test.sh; run.sh test): boot from
; the packs, then the EXEC's commands one after the other, as GUEST and as
; OPERATOR, each answered by what test.sh looks for in the log; halt TENEX
; and leave the simulator.  A second DECtape (%TESTTAPE%, test.sh) on DTA1
; for MOUNT and COPY from DECtape.
;
; All expect rules are armed at once (see rebuild.do): every string here is
; either unique in the run or the next of its kind, in order.  A RETURN that
; confirms "[New file]" comes a moment later (simh/setup.do says why).
send delay=1M
set console log=%LOG%
do simh/hardware.do
attach dt1 %TESTTAPE%
expect "\n" sleep 1; send "SYSGO1\033G"; continue
expect "MM/DD/YY HH:MM --" send "%UDATE%\r"; continue
expect "PLEASE RECONFIRM:" send "\r"; continue
; as GUEST: the everyday commands
expect "\n@" send "LOGIN GUEST SECRET 1\r"; continue
expect " ON TTY" send after=20M "DAYTIME\r"; continue
expect "DAYTIME\r\n" send after=20M "VERSION\r"; continue
expect "VERSION\r\n" send after=20M "SYSTAT\r"; continue
expect "SUBSYS" send after=50M "COPY TTY: FOO.TXT\r"; continue
expect "FOO.TXT [New file]" send after=10M "\r"; send after=20M "LINE ONE OF FOO\rLINE TWO OF FOO\r\032"; continue
expect "^Z" send after=20M "TYPE FOO.TXT\r"; continue
expect "<GUEST>FOO.TXT;1" send after=50M "COPY FOO.TXT BAR.TXT\r"; continue
expect "BAR.TXT [New file]" send after=10M "\r"; send after=30M "RENAME BAR.TXT BAZ.TXT\r"; continue
expect "BAZ.TXT [New file]" send after=10M "\r"; send after=30M "DIRECTORY\r"; continue
expect " BAZ.TXT;1" send after=20M "DELETE BAZ.TXT\r"; continue
expect "DELETE BAZ.TXT\r\n" send after=20M "UNDELETE BAZ.TXT\r"; continue
expect "UNDELETE BAZ.TXT\r\n" send after=20M "TYPE BAZ.TXT\r"; continue
expect "<GUEST>BAZ.TXT;1" send after=50M "DELETE BAZ.TXT;1\r"; continue
expect "DELETE BAZ.TXT;1\r\n" send after=20M "EXPUNGE\r"; continue
expect "EXPUNGE\r\n" send after=20M "DSKSTAT\r"; continue
expect "TOTAL PAGES IN USE" send after=20M "USESTAT\r"; continue
expect " USED " send after=20M "TRMSTAT\r"; continue
expect "MECHANICAL FORMFEED" send after=50M "WIDTH 60\r"; continue
expect "WIDTH 60\r\n" send after=20M "WIDTH 72\r"; continue
; (an error clears the typeahead: the next command comes a while after it)
expect "WIDTH 72\r\n" send after=20M "ADVISE\r"; continue
expect "NOT IN TENEX 1.28" send after=100M "TERMINAL 33\r"; continue
expect "[TERMINAL TYPES ARE" send after=20M "MEMSTAT\r"; continue
expect "NO PROGRAM" send after=20M "GET <SUBSYS>UDDT.SAV\r"; continue
expect "UDDT.SAV\r\n" send after=20M "MEMSTAT\r"; continue
expect "ENTRY VECTOR" send after=20M "SAVE 770000 777777 DDT.SAV\r"; continue
expect "DDT.SAV [New file]" send after=10M "\r"; send after=30M "RESET\r"; continue
expect "RESET\r\n" send after=20M "RUN DDT.SAV\r"; continue
; DDT: an expression, then control-C back to the EXEC, CONTINUE and out again
expect "RUN DDT.SAV\r\n" send after=50M "1+1=\r"; continue
expect "1+1=2" send after=20M "\003"; continue
expect "^C\r\n@" send after=20M "CONTINUE\r"; continue
expect "CONTINUE\r\n" send after=50M "2+2=\r"; continue
expect "2+2=4" send after=20M "\003"; continue
expect "^C\r\n@" send after=20M "RESET\r"; continue
expect "RESET\r\n@" send after=20M "MOUNT DTA1:\r"; continue
expect "MOUNT DTA1:\r\n" send after=20M "DIRECTORY DTA1:\r"; continue
expect "TESTFL.TXT" send after=20M "COPY DTA1:TESTFL.TXT TESTFL.TXT\r"; continue
expect "TESTFL.TXT [New file]" send after=10M "\r"; send after=30M "TYPE TESTFL.TXT\r"; continue
expect "A FILE FROM DECTAPE" send after=20M "UNMOUNT DTA1:\r"; continue
expect "UNMOUNT DTA1:\r\n" send after=20M "LOGOUT\r"; continue
; as OPERATOR: ENABLE, CONNECT, the privileged commands, QUIT
expect "USER GUEST" send after=30M "\003"; send after=50M "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "LOGIN OPERATOR" send after=50M "ENABLE\r"; continue
expect "ENABLE\r\n!" send after=20M "CONNECT GUEST\r"; continue
expect "CONNECT GUEST\r\n" send after=20M "DIRECTORY\r"; continue
expect " TESTFL.TXT;1" send after=20M "CONNECT OPERATOR\r"; continue
; ^E PRINT and ^E CREATE want the superpassword (X4CMD.MAC SUPER, GUESS)
; (no typeahead before them: SUPER reads what was typed ahead as the password)
expect "CONNECT OPERATOR\r\n!" send after=20M "\005PRINT GUEST\r"; continue
expect "[SUPERPASSWORD:]" send after=20M "GUESS\r"; continue
expect "LAST LOGIN" send after=100M "\005CREATE NEWUSR NEWPW\r"; continue
expect "[SUPERPASSWORD:]" send after=20M "GUESS\r"; continue
expect "USER-ACCOUNT DATA]" send after=100M "\005PRINT NEWUSR\r"; continue
expect "[SUPERPASSWORD:]" send after=20M "GUESS\r"; continue
expect "RETENTION SPECIFICATIONS" send after=100M "HALT\r"; continue
expect "QUIT TO THE MINI-EXEC, THEN H" send after=100M "DISABLE\r"; continue
expect "DISABLE\r\n@" send after=20M "ENABLE\r"; continue
expect "ENABLE\r\n!" send after=20M "LOGOUT\r"; continue
expect "USER OPERATOR" do simh/testhalt.do; continue
do simh/load.do
continue
