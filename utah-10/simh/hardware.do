; TENEX 1.28 as UTAH-10 (the configuration is chosen, see ../README.md): the
; KA10 with BBN pager and 256K words; an RP10 with two RP02 packs at device
; 250 (rp2drv.mac: files on tracks 0-149 and swapping on 150-199 of pack 0,
; the monitor image for reloading from disk at track 200, on pack 1); a DC10
; with 8 lines (DEC's scanner) and the CTY; a TM10A magtape; DECtapes; paper
; tape; the IMP interface (BBN's, device 550).  No drum, no clock with the
; date (the monitor asks for it), no line printer.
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
set rti disabled
set lpt disabled
set tf  disabled
set sa  disabled
set sad disabled
set ddc disabled
set dk  disabled
set dpb disabled
set rpa disabled
set rpb disabled
set tua disabled
set fha disabled
set dpa0 rp02
set dpa1 rp02
; DC10 scanner lines: telnet to this port
attach -u dc %DCPORT% speed=2400
do media/net.do
; the E&S LDS-1 and BBN's 1 ms clock (run.sh with LDS1=1; empty otherwise)
do media/lds1.do
attach dpa0 media/pack0.rp02
attach dpa1 media/pack1.rp02
