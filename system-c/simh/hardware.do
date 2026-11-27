; BBN TENEX 1.34, System C: the
; KA10 with BBN pager, an SA-10 at 274 and five 3330-1 packs on its channel 0.
set console wru=034

set cpu 256k bbn idle
set ptp enabled
set ptr enabled
set dt  enabled
set mta enabled type=a
set mta0 7T
set dc  enabled
set imp enabled bbn
set lpt enabled
; BBN real-time clock (RTICLK): GTAD date from the host clock, 51 years back
; (2026 -> 1975).
set rti enabled
deposit rti back 18628

set ddc disabled
set dpb disabled
set rpa disabled
set rpb disabled
set tua disabled
set fha disabled

attach lpt printer.txt
; DC10 scanner lines: telnet to this port.
attach -u dc %DCPORT% speed=2400
do media/net.do

; The SA-10 (device 274, low-core block at 160) and five 3330-1 drives
; (Calcomp CD230) at 300-304 on channel 0, NPACKS 5 as on System C.  An empty
; image file is a freshly formatted pack (R1-R5 of 2304 bytes on every track).
set sa  enabled
set sad enabled
set sad5 disabled
set sad6 disabled
set sad7 disabled
attach sad0 media/pack0.3330
attach sad1 media/pack1.3330
attach sad2 media/pack2.3330
attach sad3 media/pack3.3330
attach sad4 media/pack4.3330
do media/debug.do
