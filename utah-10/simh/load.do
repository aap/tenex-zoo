; Load the resident monitor (20-177777, start 100 = EDDT); the boot DECtape
; (TENEX.SWP, which TENDMP reads, and the install's files) on DTA0, with
; write access: 1.28's MOUNT wants it.
attach dt0 %SYSTAPE%
load -c -s %BOOTDIR%/tenex.sav
go 100
