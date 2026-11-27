; SRI-AI: SRI-AIC TENEX 1.33.23 (PARAMS.AIK) on the KA10 with BBN pager.
; SRI's configuration (PARAMS.AI): RP10 with eight RP02 packs, DC10 scanner
; (DEC standard, DECDLS), BBN 1 ms clock, 8 DECtapes, 2 magtapes, LP10, PTP,
; PTR, IMP at 550 (NCP, host 102 = 66).  Not here: the Bryant drum (swapping
; goes to the middle of the packs), the PDP-15 and the TV camera; the magtapes
; are a TM10.
set console wru=034

set cpu 256k bbn idle
set ptp enabled
set ptr enabled
set dt  enabled
set mta enabled type=a
set mta0 7T
set mta1 7T
set dpa enabled
set dc  enabled
set imp enabled bbn
set lpt enabled
; no RTICLK in PARAMS.AI: the EXEC asks the date at every start
; (simh/diskboot.do, restart.do, syslod.do answer it with %SRIDATE%)
set rti disabled

set tf  disabled
set sa  disabled
set sad disabled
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

; Eight RP02 packs on the first RP10 (DSKPAK DRIVTB: logical pack n = drive n
; of controller 250), all in the one file structure (NPACKS 8).  An empty
; image file is a fresh pack.
set dpa0 rp02
set dpa1 rp02
set dpa2 rp02
set dpa3 rp02
set dpa4 rp02
set dpa5 rp02
set dpa6 rp02
set dpa7 rp02
attach dpa0 media/pack0.rp02
attach dpa1 media/pack1.rp02
attach dpa2 media/pack2.rp02
attach dpa3 media/pack3.rp02
attach dpa4 media/pack4.rp02
attach dpa5 media/pack5.rp02
attach dpa6 media/pack6.rp02
attach dpa7 media/pack7.rp02
