; Restart SRI-AI on the existing disks: resident monitor loaded by simh,
; swappable monitor from TENEX.SWP on DTA0, file system kept (SYSGO1).
; The job SPECJL starts on the CTY runs the system EXEC, which asks the date.
expect "\n" sleep 1; send "SYSGO1\033G"; continue
expect "MM/DD/YY HH:MM --" send "%SRIDATE%\r"; continue
; EXEC 1.54 wants a RETURN to "PLEASE RECONFIRM:" when the date is not within
; 11 hours after the last write of <ACCOUNTS>FACT. (X4CMD.MAC CHKDAT): after a
; start in the same minute, say
expect "PLEASE RECONFIRM:" send "\r"; continue
