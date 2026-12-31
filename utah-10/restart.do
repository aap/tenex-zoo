; Boot UTAH-10 on the installed packs: the resident monitor loaded by simh,
; the swappable monitor from TENEX.SWP on DTA0, file system kept (SYSGO1, the
; Feb 1972 manual's start without refreshing).  Job 1 runs <SYSTEM>EXEC.SAV,
; which asks the date; it is not within 11 hours of a write of
; <ACCOUNTS>FACT. (there is none: X4CMD.MAC CHKDAT), so it asks again.
send delay=1M
do simh/hardware.do
expect "\n" sleep 1; send "SYSGO1\033G"; continue
expect "MM/DD/YY HH:MM --" send "%UDATE%\r"; continue
expect "PLEASE RECONFIRM:" send "\r"; ! touch media/up; continue
do simh/load.do
continue
