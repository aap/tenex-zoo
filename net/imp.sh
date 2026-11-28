#!/bin/sh
# An IMP, running the original IMP program on a simulated Honeywell 316:
#   imp.sh 49    IMP 49: host 3 = BBN-TENEX, System C (host 241)   system-c/run.sh net
#   imp.sh 2     IMP 2:  host 1 = SRI-AI (host 66)                  sri-ai/run.sh net
# The two are joined by a modem line.  Hosts and IMPs may be started and
# stopped in any order.  Stop an IMP with control-E and "q".
# PORTOFFSET=n moves the UDP ports, as for the systems.  H316=file runs
# another build of the simulator.
cd "$(dirname "$0")" || exit 1
N=${1:?usage: imp.sh 49|2}
H316=${H316:-$PWD/../ext/open-simh/BIN/h316}
[ -x "$H316" ] || { echo "IMP simulator not built: run ../setup.sh"; exit 1; }
mkdir -p work
O=${PORTOFFSET:-0}
{
echo "do ../impconfig.simh"
echo "set imp num=$N"
echo "do ../impcode.simh"
# HOST34: let the IMP program serve all four host interfaces.  Without it
# the third interface stops the IMP.
echo "dep 1005 177774"
# Two patches to the IMP program (IMP 3050 of Sep 1973; addresses from its
# listing, ext/open-simh/H316/tests/c-listing-ps.txt) for our two-IMP net:
# 1. With the NCC's IMP (5) down, an IMP sends its reports to the discard
#    fake host, host 3, of an IMP that is up (BKWD1-BKWD3, the literal
#    DESTH+FORIMP at 3623).  On IMP 49, which has four real hosts (HOST34),
#    that is the address of System C: every report from IMP 2, one about
#    every 10 seconds, held up IMP 2's traffic to System C until the message
#    timed out, about 10 seconds later.  The reports now go to host 0, which
#    is not there, and are thrown away by the other IMP at once.
echo "dep 3623 000000"
# 2. A priority message (TENEX sends its NCP control messages, link 0, as
#    priority) that overtakes a regular one waits on the destination's
#    message stack until its order number comes up (SRCSTK, 6512).  Here
#    such a message was never delivered (the source got an RFNM for it after
#    its timeout), which lost RFCs and CLSs between the systems.  Probably
#    (from the listing, not traced) the order numbers drift apart when a
#    priority message goes to a host that is down, as the NCP's resets to
#    every host at its start do: TRNDED does not count it.  NOP at 6512
#    hands stacked priority messages on in message-number order, like the
#    regular ones.
echo "dep 6512 101000"
echo "set hi1 disabled"
case $N in
49) echo "; modem line 1 to IMP 2"
    echo "set mi1 enabled"; echo "attach -u mi1 $((11149+O))::$((11102+O))"
    echo "; host 3: BBN-TENEX (System C)"
    echo "set hi4 enabled"; echo "attach -u hi4 $((23051+O)):localhost:$((23052+O))" ;;
2)  echo "; modem line 1 to IMP 49"
    echo "set mi1 enabled"; echo "attach -u mi1 $((11102+O))::$((11149+O))"
    echo "; host 1: SRI-AI"
    echo "set hi2 enabled"; echo "attach -u hi2 $((24051+O)):localhost:$((24052+O))" ;;
*)  echo "imp.sh: IMP 49 or 2" >&2; exit 1 ;;
esac
echo "go"
} > work/imp$N.simh || exit 1
cd work && exec "$H316" imp$N.simh
