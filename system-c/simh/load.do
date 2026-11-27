; Load the resident monitor of System C and start EDDT; DTA0 carries TENEX.SWP.
attach -r dt0 %SYSTAPE%
load -c -s %BOOTDIR%/tenex.sav
; DBUGSW (location 76) = 1, "attended": a BUGHLT halts the machine at
; BUGADR (JRST 4,@BUGHLT) instead of reloading, and EDDT is kept.
deposit 76 %DBUGSW%
go 100
