; Boot SUMEX on the existing disks with the swappable monitor from TENEX.SWP
; on DTA0 (simh/restart.do, simh/load.do): for a monitor without RLRMON
; (the very first bootstrap, ../bootstrap.sh).
do simh/restart.do
do simh/load.do
