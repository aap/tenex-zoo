; SUMEX: SUMEX-AIM TENEX 1.31.82 (PARAMS.MAC) on the KI10, with the devices
; of Lars Brinkhoff's build-tenex (ext/build-tenex/install/simh/hardware.do):
; 512K, RP10 with seven RP03 packs (NPACKS 7), two RES-10 drums on the DDC
; (DRMDDC, swapping), DK10 clock (DK10F; the 1 ms tick keeps one host
; processor busy even when TENEX is idle), DC10 scanner, TM10 magtape, two
; DECtapes, LP10, PTP, PTR, the TYMNET base and the IMP interface (NETN,
; host 70 = 56).  The TYMNET base and the IMP are enabled, as the monitor has
; their drivers, but nothing is attached to them.  The second processor of
; SUMEX's DUAL configuration is not there: the monitor runs as CPU0 alone.
set console wru=034

set cpu 512k df10
set ptp enabled
set ptr enabled
set dt  enabled
set mta enabled type=a
set dpa enabled rp03
set ddc enabled
set dk  enabled
set dc  enabled
set imp enabled bbn
set lpt enabled
set tym enabled

set dpb disabled
set rpa disabled
set rpb disabled
set tua disabled
set fha disabled

attach lpt printer.txt
; DC10 scanner lines: telnet to this port.  Line 0 is SUMEX's logging
; terminal (LOGTTY, JB0TTY: TTY0), which does not take logins; run.sh holds it.
attach -u dc %DCPORT% speed=2400
attach -u tym %TYMPORT%
; A tape on MTA0 from the start: with no tape there the emulated TM10
; interrupts at start-up while SUMEX's MAGTAP has no unit going (MTAUNT 0),
; and MTNXT, entered with UNIT 0 instead of an AOBJN pointer, never finds
; its starting unit again: the scheduler loops in MTNXT1-MTNXT0 for ever.
attach -r mta0 %USERTAPE%

; An empty image file is a fresh pack or drum.
attach ddc0 media/drum0.ddc
attach ddc1 media/drum1.ddc
attach dpa0 media/pack0.rp03
attach dpa1 media/pack1.rp03
attach dpa2 media/pack2.rp03
attach dpa3 media/pack3.rp03
attach dpa4 media/pack4.rp03
attach dpa5 media/pack5.rp03
attach dpa6 media/pack6.rp03
