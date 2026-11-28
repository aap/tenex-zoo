; Boot SUMEX from its own disk: RLRMON (written by POSTLD as RLRMON.SUMEX-AIM,
; a one-page save file at 3000, entry 3170 = MNBOOT, DSKPAK.MAC RLMX0) reads
; the resident monitor from the reserved area of the disk, where every start
; from DECtape leaves a copy (GETSWM: WRMON, WRSWM), and jumps to EDDT;
; SYSGO1 then takes the swappable monitor from the disk as well (GETSMF
; set).  No DECtape needed.  There is no clock with the date: the job SPECJL
; starts on the CTY runs the system EXEC, which asks for it.
expect "\n" sleep 1; send "SYSGO1\033G"; continue
expect "MM/DD/YY HH:MM --" send "%SUMEXDATE%\r"; continue
load -c %BOOTDIR%/rlrmon.sumex-aim
; (DBUGSW comes back from the disk copy, as it was when the copy was written)
go 3170
