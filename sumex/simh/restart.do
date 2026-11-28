; Restart SUMEX on the existing disks: resident monitor loaded by simh,
; swappable monitor from TENEX.SWP on DTA0, file system kept (SYSGO1).
; There is no clock with the date (the DK10 only counts): the job SPECJL
; starts on the CTY runs the system EXEC, which asks for it.
expect "\n" sleep 1; send "SYSGO1\033G"; continue
expect "MM/DD/YY HH:MM --" send "%SUMEXDATE%\r"; continue
