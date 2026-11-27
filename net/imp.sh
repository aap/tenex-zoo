#!/bin/sh
# An IMP, running the original IMP program on a simulated Honeywell 316:
#   imp.sh 49    IMP 49: host 3 = BBN-TENEX, System C (host 241)   system-c/run.sh net
#   imp.sh 2     IMP 2:  host 1 = SRI-AI (host 66)                  sri-ai/run.sh net
# The two are joined by a modem line.  Hosts and IMPs may be started and
# stopped in any order.  Stop an IMP with control-E and "q".
# PORTOFFSET=n moves the UDP ports, as for the systems.
cd "$(dirname "$0")" || exit 1
N=${1:?usage: imp.sh 49|2}
H316=$PWD/../ext/open-simh/BIN/h316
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
