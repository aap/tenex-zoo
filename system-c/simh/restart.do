; Restart System C on the existing disks: resident monitor loaded by simh,
; swappable monitor from TENEX.SWP on DTA0, file system kept (SYSGO1).
expect "\n" sleep 1; send "SYSGO1\033G"; continue
