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
name, connects; `FTP`, then a host name, connects to the other system's FTP
server (FTPSRV 1.43, started by SYSJOB), and `SNDMSG user@host` delivers
mail through it (`doc/GUIDE.md` section 9).

    net/test.sh            the network test, about 5 minutes: both IMPs and both
                           (installed, halted) systems at once; on each, GUEST
                           FTPs a file to the other and back, lists the directory,
                           mails GUEST and NOBODY there and reads the mail that came

`test.do` is what each system does in it (`run.sh nettest net`); the
consoles are in `work/test-system-c.log` and `work/test-sri-ai.log`.

Files: `impcode.simh` (the IMP program, IMP 3050 of September 1973) and
`impconfig.simh` are from the ARPANET reconstruction,
https://github.com/obsolescence/arpanet (directory `mini`).  The simulator
is Open SIMH's H316 (`ext/open-simh`) with two patches, which `setup.sh`
applies:

* `h316-udp.patch`: errors on the UDP links are not fatal and the IMP
  repeats its ready state every second, so that hosts and IMPs can come and
  go.
* `h316-eom.patch`: the host interface flags the end of a message with its
  last word, as the real one did, not in a separate empty transfer after it.
  Without it every message of the full eight packets (a page of a file, 500
  words, in FTP's paged mode) came back to the host as an incomplete
  transmission: the IMP had filled its eighth packet without seeing the end
  and took the message as too long.  (Shorter messages got an empty last
  packet, which did no harm.)  An `ext/open-simh` set up before this patch
  needs `./setup.sh` once more.

`imp.sh` also deposits two patches into the IMP program; its comments
explain them.  In short: without the NCC's IMP 5 each IMP sent its reports
every 10 seconds to host 3 of the other IMP, which on IMP 49 is System C,
and that held up IMP 2's traffic to System C for up to 10 seconds each
time; and priority messages (TENEX's NCP control messages) that overtook a
regular one could stay undelivered for good, which lost connection requests
and closes.  Both were found with logging UDP proxies between the
simulators; with the three changes FTP and mail work, without them they
mostly did not.
UDP ports (plus PORTOFFSET): modem line 11149/11102, System C 23051/23052,
SRI-AI 24051/24052.
