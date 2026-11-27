# The network

Each system has BBN's IMP interface and can be put on a small ARPANET:
two IMPs running the original IMP program on a simulated Honeywell 316,
joined by a modem line.

    IMP 49, host 3    BBN-TENEX (System C), host 241 = 361 octal
    IMP 2,  host 1    SRI-AI, host 66 = 102 octal

    net/arpanet.sh         everything that is installed, in tmux session "arpanet"
    net/arpanet.sh stop    halt the systems properly and stop the IMPs

or by hand, each in a terminal of its own: `net/imp.sh 49`, `net/imp.sh 2`,
`system-c/run.sh net`, `sri-ai/run.sh net`, in any order.  A system prints
`NETWORK ON, IMP ON` on the operator's line (`line0.log`) when its IMP
answers.  The host table is `userland/hosts.txt`; `TELNET`, then a host
name, connects.

Files: `impcode.simh` (the IMP program) and `impconfig.simh` are from the
ARPANET reconstruction, https://github.com/obsolescence/arpanet (directory
`mini`).  The simulator is Open SIMH's H316 (`ext/open-simh`) with
`h316-udp.patch`: errors on the UDP links are not fatal and the IMP repeats
its ready state every second, so that hosts and IMPs can come and go.
UDP ports (plus PORTOFFSET): modem line 11149/11102, System C 23051/23052,
SRI-AI 24051/24052.
