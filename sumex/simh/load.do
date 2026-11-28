; Load the resident monitor of SUMEX and start EDDT; DTA0 carries TENEX.SWP.
attach -r dt0 %SYSTAPE%
load -c -s %BOOTDIR%/tenex.sav
; patches to the loaded monitor, if the monitor directory has a patch.do
; (only the very first bootstrap from Lars Brinkhoff's binaries had one:
; ../bootstrap.sh)
do media/patch.do
; DBUGSW (location 76) = 1, "attended": a BUGHLT halts the machine at
; BUGADR instead of reloading, and EDDT is kept.
deposit 76 %DBUGSW%
go 100
