; Boot System C from its own disk: RLRMON (written by POSTLD as
; RLRMON.BBN-SYSTEM-C) reads the resident monitor from the reserved area at
; the top of the last pack, where every start from DECtape leaves a copy
; (GETSWM: WRMON, WRSWM), and jumps to EDDT; SYSGO1 then takes the swappable
; monitor from the disk as well (GETSMF set).  No DECtape needed.
expect "\n" sleep 1; send "SYSGO1\033G"; continue
load -c %BOOTDIR%/rlrmon.bbn-system-c
; (DBUGSW comes back from the disk copy, as it was when the copy was written)
go 3174
