; Boot SRI-AI from its own disk: RLRMON (written by POSTLD as RLRMON.SRI-AI, a
; one-page save file at 3000, entry 3200 = MNBOOT, DSKPAK.MAC:2041-2161) reads
; the resident monitor from the reserved tracks at the top of the last pack,
; where every start from DECtape leaves a copy (GETSWM: WRMON, WRSWM), and
; jumps to EDDT; SYSGO1 then takes the swappable monitor from the disk as well
; (GETSMF set).  No DECtape needed.  There is no clock with the date: the job
; SPECJL starts on the CTY runs the system EXEC, which asks for it.
expect "\n" sleep 1; send "SYSGO1\033G"; continue
expect "MM/DD/YY HH:MM --" send "%SRIDATE%\r"; continue
; EXEC 1.54 wants a RETURN to "PLEASE RECONFIRM:" when the date is not within
; 11 hours after the last write of <ACCOUNTS>FACT. (X4CMD.MAC CHKDAT): after a
; start in the same minute, say
expect "PLEASE RECONFIRM:" send "\r"; continue
load -c %BOOTDIR%/rlrmon.sri-ai
; (DBUGSW comes back from the disk copy, as it was when the copy was written)
go 3200
