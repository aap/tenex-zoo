# TENEX in the RFCs (and in BBN reports and host tables)

What the RFC collection in `arpanet_history` says about TENEX:
sites, versions, network software and usage, 1970–1988.  Research only:
nothing was run or changed.  State: 27 November 2026.

**Sources.**
* `rfc/rfcN.txt` (RFC 1–999; 227 of them mention TENEX).  All of them were
  grepped with context, and about 45 were read in full or in their TENEX
  parts.
* `data/` (mined host-status and Telnet-survey tables).
* `hosts_txt/` (1982 MIT/Stanford SYSHST table, NIC HOSTS.TXT 1983–1995).
* `bbn/` (BBN reports).  A helper agent read these with `pdftotext`; its
  extracts are in the session scratchpad, and I re-checked its key
  quotations (marked "BBN nnnn").

**Notation.**
* **E** means the source says it (with the RFC number and a short
  quotation).  **I** means my inference.
* Host numbers are decimal unless marked (8).  The 1970s 8-bit host
  address is host×64+IMP, so 69 is host 1 on IMP 5.
* Quoted text keeps the source's spelling.  Retyped RFCs contain OCR and
  retyping errors; doubtful readings are marked "(OCR?)".

---

## 0. Summary: the most interesting discoveries

1. **Period heralds exist, several of them before 1974.** (§6.1)

   | Date | Herald | Source |
   |---|---|---|
   | Oct 1971 | `BBN-TENEX 1.26.0  6-AUG-71   EXE 1.32.2` | RFC 254 |
   | Oct 1971 | `ARC TENEX 1.26.01.04  DATE ARC EXEC 1.32` | RFC 254 |
   | Jan–Apr 1972 | `UTAH TENEX 1.28.03, JANUARY 31, 1972 EXPC 1.33.3` | RFC 325 |
   | Feb 1972 | `TENEX 1.28,RAND EXEC 1.33.1` | RFC 307 |
   | Jun 1973 | `TENEX 1.31.18, TENEX EXEC 1.50.2` | RFC 560 |
   | Mar 1977 | `BBN-TENEX 1.34.20, BBN-SYSTEM-D EXEC 1.54.44` | BBN 3607 |

   So **EXEC version numbers were already 1.32–1.33 in late 1971 and early
   1972**.  The "EXEC 1.28" string in our June-1972 `texec.sav.2` does not
   fit that sequence (see §8).
2. **A timeline of monitor versions can be pinned from outside sources**
   (§3):
   * 1.26 in Aug–Oct 1971.
   * 1.28 at Utah and Rand in Jan–Feb 1972.
   * The NIC came up on 1.31 on 1 Apr 1973; 1.31.18 was running in June 1973.
   * 1.32 was running at BBN by Dec 1973 and was "released" about July 1974.
   * 1.33 was distributed Nov 1974 – Jan 1975.
   * 1.34 was BBN-internal from Jan 1975 and was the subject of RFC 718
     (June 1976).
3. **RFC 718 is a page of our own `134-tenex/134.DOC`.**  Postel circulated
   "a page of a document describing changes in version 1.34", the RCTE
   section.  The text is word for word in `134.DOC` lines 849–900.
4. **BBN reorganized its hosts on 18 Dec 1974** (RFC 667, with a diagram).
   * System A moved to host 197, System B to host 49 (IMP 49) and System D
     to host 114 (IMP 50).
   * **System C took host 241 (IMP 49)**.
   * Old host 69 became a PDP-11 line printer whose logger answers "To login
     to BBN (System C) use host number 241".
   * Old host 133 became a packet-radio PDP-11.

   This is exactly when "BBN-TENEX" moved from 69 to 241.
5. **The 1972 socket layout differed from the later one** (RFC 433 Dec 1972
   vs RFC 503 Apr 1973).
   * BBN-TENEX in 1972: Echo 5, CPYNET 7, SYSTAT 9, DATE-TIME 13, NETSTAT 15,
     Oneliners 17, TIP News on socket 15600031(8).
   * By April 1973: Echo 7, SYSTAT 11, CPYNET 69, and RSEXEC/TIP on 367(8).

   Our NETSER source (1975) uses the later layout.  The authentic 1972
   layout is the earlier one.
6. **June-1972 BBN had no FTP.**  The 13-Jun-72 dump listing has CPYNET,
   MLTNET, NETSER, NETSTAT, TELNET and SNDMSG;9, and no FTP, MAILER or
   READMAIL (E, our files).  SNDMSG;9 holds no network strings (E, string
   scan).
   * TENEX FTP servers "developed by Bob Clements" appear by Dec 1972 (RFC
     414).
   * So does `SNDMSG USER@HOST` with `--UNSENT-MAIL--` queueing (RFC 414).
   * A 1972 system should therefore move files with CPYNET (ICP to socket 7,
     RFC 310), not FTP.
7. **New Telnet arrived with TENEX 1.32.**
   * The Aug 1974 survey says "a month after the release of TENEX 1.32".
   * BBN, SRI-AI, ISI, MAXC, OFFICE-1 and SUMEX later all show "Old on
     socket 1, New on socket 27(8)" with options "I1,3,6; O3" (RFCs 701,
     702, 669, 679, 703).

   1972 systems speak only old Telnet on socket 1.
8. **Counts of TENEX hosts over time.**

   | Date | TENEX hosts | Source |
   |---|---|---|
   | Jan 1973 | 9 of 45 hosts (only TIPs, 12, were more common) | BBN 2522 |
   | Dec 1973 | 12 listed | RFC 597 |
   | mid-1975 | "fourteen" | BBN 3106 |
   | Jun 1982 | about 18 | SYSHST |
   | Jan 1983 | 19 | HOSTS.TXT |
   | Oct 1988 | 3, all Foonly F4 | HOSTS.TXT |
   | Nov 1988 | 0 | HOSTS.TXT |

   BBN-TENEXB stayed in the tables until 27 Apr 1984.
9. **TENEX dominated early network use and mail.**
   * Students rated BBN-TENEX the best site (A/A/A; "Very popular site",
     "Doctor, life and chess"; RFC 369, 1972).
   * "More messages originated from the TENEX hosts on the Network than from
     any other type", so TENEX header syntax became the de-facto standard
     (RFC 724, 1977).
   * The TENEX NCP "probably handles more traffic than all other NCPs
     combined" (RFC 550, 1973).
10. **Hardware facts for our machines.**
    * In early 1975 BBN System C was a KA10 "swap-limited in 256K" until
        multi-pack swapping on "5 Calcomp CD230 drives" (27 ms per page vs
        22 ms for the Bryant drum) (BBN 3012).  This fits the 5-pack 3330
        `PARAMS.C` (I: the CD230 is a 3330-class drive).
    * The System A and B IMP interfaces were sped up to about 300 kbit/s
        in Dec 1973 (RFC 594).
    * TENEX first went into service on **15 June 1970** (BBN 2015).

---

## 1. Timeline

| Date (as in source) | Source | Fact (E unless marked) |
|---|---|---|
| 15 Jun 1970 | BBN 2015 p.23 | "TENEX was officially put into service on June 15, 1970", six weeks after the planned 1 May 1970 |
| 20 Nov 1970 | RFC 77 | The NIC is switching "from the XDS-940 to the PDP-10 (TENEX)" |
| 17 Feb 1971 | RFC 101 | "BBN, TENEX PROJECT: Final stage of incorporating NCP in TENEX. A connection was attempted to Utah, but some bugs were found. The NCP treats the network as a file". SRI-ARC "plan to use the BBN TENEX NCP"; Utah "probably going to be running TENEX in the fall"; SRI-AI "planning to run TENEX in the fall" |
| Feb 1971 | RFC 102 | Host-Host "glitch cleaning committee" includes Ray Tomlinson and Dan Murphy, "BBN (Tenex)" |
| May 1971 | RFC 153 | SRI-ARC: "The conversion to the DEC PDP 10, running the BBN operating system Tenex, has just about been completed" |
| May 1971 | RFC 164 | BBN "has a three-host IMP that includes NCC and two PDP-10s. One 10 is for operational use, the other for experimentation." SRI-ARC "Now running NCP ... in TENEX". SRI-AI configuration "PDP-10, TENEX, high-speed drum, robot" |
| Apr–Jun 1971 | BBN 2175 | The prototype Terminal IMP "successfully logged into the BBN TENEX system" (first TIP to TENEX) |
| Jun 1971 | BBN 2190 p.3 | TENEX "now available on two independent DEC PDP-10 computers at our Research Computer Center" |
| Jul 1971 | RFC 190 | Deutsch: "DEC PDP-10 with the BBN paging hardware (henceforth TENEX)"; IMLAC display JSYSes TSNDA/TSFDA |
| Jul 1971 | RFC 193 | TENEX ICP sometimes generates "a zero byte size"; "TENEX assigns the same local socket to multiple connections, when acting as a server. Ray says that this is the design -- not an error." Utah: "TENEX is currently being installed" |
| Sep 1971 | RFC 233 | Host call letters: 69 `bbna` = "bbn-10x", 133 `bbnb` = "bbn-x10x" |
| Sep–Oct 1971 | RFC 235/240/252 | Host 69 BBN PDP-10 "Server", contact Dan Murphy. NIC "October 11" then Server (RFC 252). Utah "soon". SRI-AI "November". Case "December 15". Rand PDP-10 (host 71) "January" |
| Oct 1971 | RFC 254 | Scenarios with heralds `BBN-TENEX 1.26.0  6-AUG-71 EXE 1.32.2` and `ARC TENEX 1.26.01.04 DATE ARC EXEC 1.32`, and BBN TELNET `TELNET 30-AUG-71 RST`. BBN PDP-10(B), host 133, "is an experimental TENEX system". Case and CMU still run "DEC 10/50" |
| Nov–Dec 1971 | RFC 280, 289 | Official names: `BBN-TENEX` (nickname BBN) 69, `BBN-TENEXB` (BBNB) 133 |
| Dec 1971 | RFC 287 | "133 BBN (TENEX-B) PDP-10 Server (Experimental) Dan Murphy" |
| Jan 1972 | RFC 288/293 | Status lists start saying "BBN(TENEX-A)" for 69 |
| 31 Jan 1972 | RFC 325 | Herald `UTAH TENEX 1.28.03, JANUARY 31, 1972 EXPC 1.33.3` ("EXPC" = EXEC, OCR?) |
| Feb 1972 | RFC 298 | Utah (4) and Rand PDP-10 (71) become "Server" |
| 25 Feb 1972 | RFC 307 | Rand: `TENEX 1.28,RAND EXEC 1.33.1`, then `JOB 12 ON TTY10 25-FEB-72 11:12` |
| Mar 1972 | RFC 308 | MIT-DMCG SURVEY of logger availability (socket 1): `tenex 105 060%`, `tenexb 205 018%` |
| Apr 1972 | RFC 310, 327 | Tomlinson's CPYNET: "ICP to server socket 7"; data on a new connection "with possibly a different byte size"; "used quite extensively for transfer of TENEX system files" |
| Apr 1972 | RFC 326 | SRI-AI (66) becomes "Server" |
| 5 May 1972 | RFC 339 | Thomas: MLTNET, "a 'Multi Telnet' Subsystem", "currently a subsystem on the BBN-TENEX host" (we hold `mltnet.sav.3`) |
| 15 May 1972 | RFC 333 | Bressler, **Murphy (BBN/TENEX)**, Walden propose a Message Switching Protocol; links 192–195 reserved; planned for "the two BBN TENEX and the MIT Dynamic Modeling and AI machines" |
| May 1972 | RFC 347 | "BBN-TENEX has had such an echo process available for use for a long time" |
| Jun 1972 | RFC 362 | AMES/ILLIAC "(PDP-10) Server" (I4-TENEX) |
| 13 Jun 1972 | our `mini-dump.listing.1` | BBN `<SUBSYS>`/`<SYSTEM>`: CPYNET;5, MLTNET;3, NETSER;39, NETSTAT;6, SNDMSG;9, TELNET;16/17 with TELNET.HELP/MODES/NEWS/SURVEYS. No FTP (E, our files) |
| Jul 1972 | RFC 365, 381 | TIP `@NEWS` "will ICP to a special socket at BBN's TENEX or PDP-1D"; other hosts "ICPing to socket 15600031 (octal) at the BBN Tenex" |
| Jul 1972 | RFC 369 | Jan–Mar 1972 student evaluation: BBN-TENEX reliability A, response A, friendliness A, 71 hours; "Very popular site" |
| Jul 1972 | RFC 374 | IMP blocking problem "most likely to occur when there are several users and when the Server Host is a TENEX system" |
| Aug 1972 | RFC 384 | Site idents: **BBN-TENEXA 69**, BBN-TENEXB 133, "BBN 1D 197" (PDP-1), SRI-AI 66, USC-ISI 71 |
| Oct 1972 | RFC 404/405 | "the RAND TENEX is now the ISI TENEX", host 1 on new IMP 22, address 86 |
| Nov 1972 | RFC 415 | Murray: tests run on "an early version of 1.29". Header says SRI; the text speaks of a tape "from ETAC to CCA" on "our system", so the site is uncertain (I: perhaps CCA) |
| 6 Nov 1972 | RFC 417 | "TENEX systems use link numbers outside the allowed range" |
| Nov–Dec 1972 | RFC 414 | "The servers at all the TENEX systems are more or less identical (developed by Bob Clements at BBN)"; `SNDMSG USER@HOST`; "--UNSENT-MAIL--"; "subdirectories will soon be introduced in the TENEX system" |
| 22 Dec 1972 | RFC 433 | Socket list with the old TENEX layout (§5.4) |
| Jan 1973 | RFC 438, 441 | An experimental RSEXEC "has been operational on TENEXs for about 8 months" with a private RSP; socket 245 for LINK experiments with ITS |
| Jan 1973 | BBN 2522 | "the two most common Hosts ... are Terminal IMPs called TIPs (12) and TENEXs (9)"; all TENEXes except BBN's two "belong to ARPA" |
| 13 Mar 1973 | RFC 470, 471 | TIP News / RSEXEC socket moved to 367(8) at BBN-TENEX; old socket kept until 15 Apr 1973 |
| 1 Apr 1973 | RFC 524, 543 | "The NIC came up on TENEX 1.31 on 1-APR" (Jim White) |
| 13 Apr 1973 | RFC 503 | New socket list: BBN-TENEX Echo 7, SYSTAT 11, DATE 13, NETSTAT 15, Oneliners 17, CPYNET 69 |
| Apr 1973 | RFC 487 | BBN TENEX will allow free FTP; user "something like 'FREE' or 'ANONYMOUS', but not require a password" (an early anonymous FTP) |
| 7 Jun 1973 | RFC 560 | RCTE example: `TENEX 1.31.18, TENEX EXEC 1.50.2`, `JOB 17 ON TTY41 7-JUN-73 14:13` |
| Jul 1973 | RFC 546 | Load averages BBN vs ISI (peak about 10 at BBN at 1–2 pm EDT); NETLOAD EXEC command fed by RSSER |
| Aug 1973 | RFC 573 | FTP measurements on three TENEX hosts (SRI-ARC, BBN-TENEXA, USC-ISI); fastest transfer 27.8 kbit/s from BBN-TENEXA, Image-36 |
| Sep 1973 | RFC 576 | Victor plans to "modify the link jsys in TENEX" |
| Dec 1973 | RFC 594 | System A (BBN-TENEX) and System B (BBNB) host interfaces at about 300 kbit/s; efficiency improved "between the TENEX version 1.31 and TENEX version 1.32" |
| 12 Dec 1973 | RFC 597 | Host list: 12 TENEX hosts (§2) |
| Mar 1974 | RFC 620 | Monitor host-table update request: `CC.(53,OFFICE-1,USER!SERVER!TENEX)` etc.; NIC moves to OFFICE-1, effective 8 Mar |
| 10 Jun 1974 | RFC 636 | TIP/TENEX reliability (RAR/RAS/RAP), "TIP version 322; TENEX version 1.32" |
| Jul 1974 | RFC 644 | Mail-authentication sockets (232, 234/235, 237) |
| ~Jul 1974 | RFC 701 | "a month after the release of TENEX 1.32" (survey of 15 Aug 1974) |
| Aug 1974 | RFC 701 | BBN-TENEX 105(8), BBN-TENEXB 205(8), **BBN-TENEXA 305(8) = 197** |
| Sep 1974 | RFC 702 | "HOST 205 IS NOW BBN-TENEXD, A NEW SYSTEM (BBNB) IS NOW HOST 61" (= 49); "KI4B-TENEX (217)" |
| Nov 1974 | RFC 669 | SRI-AI (102) "now has a New-Protocol server"; "BBN-TENEXD is now host 162" (= 114) |
| Nov 1974 – Jan 1975 | BBN 3012 | "version 1.33 of Tenex was distributed": pie-slice scheduler (on "all four systems" at BBN), multi-pack swapping, … "TENEX 1.34 and EXEC 1.53 support the 'CHANGE PASSWORD' command" |
| 18 Dec 1974 | RFC 667 | BBN host plan (§2.2) |
| 31 Dec 1974 | RFC 694 | "Tenex 1.32 and the Tips are now running this protocol" (RFC 636 commands) |
| Feb 1975 | RFC 679 | "BBN-TENEX is now host 361 (formerly 105)"; "CASE-10 (15) has departed from the network" |
| Apr 1975 | RFC 683 | Clements: TYPE XTP paged FTP, "in operation on all the BBN systems" |
| May 1975 | RFC 689 | "finite state machine used in TENEX version 1.33" (TENEX Memo 155; updates Memo 113 of 27 Aug 1971) |
| 30 May 1975 | RFC 694 | "The BBN version [of TCP] is running at BBN-TENEXA, but simulates a lot of JSYS calls" |
| Jul 1975 | RFC 703 | New with New-Protocol servers: SCI-TENEX (55), USC-ISIC (364(8)), **SUMEX-AIM (70(8) = 56)** |
| Jun 1976 | RFC 718 | RCTE in "version 1.34 of the Tenex system" (= `134.DOC`) |
| Mar 1977 | BBN 3607 | `BBN-TENEX 1.34.20, BBN-SYSTEM-D EXEC 1.54.44` (OCR shows "1.3 14.20") |
| Jul 1977 | BBN 2183 rev. App. A | BBN-TENEXA 197 is a "DEC-2050T, TOPS-20AN"; BBN-TENEXD 113 a "DEC-1090T"; BBN-TENEX 241 and TENEXB 49 still TENEX; BBN-TENEXE host 5 TENEX (OCR?) |
| Dec 1978 | RFC 751 | FTP mail survey: TENEX hosts answer "450 No such mailbox at this site." |
| Jan 1979 | RFC 808 | Mail systems: SNDMSG/READMAIL "Antiquity"; MSG (Vittal) "TENEX (18 SITES)"; HERMES (BBN) "TENEX (14 SITES)" |
| 23 Nov 1981 | RFC 801 | TCP4/IP4 "available for use with the TENEX operating system running on a Digital KA10 processor with BBN pager" (Lynn) |
| 15 Jun 1982 | SYSHST HOSTS PRETTY | About 18 TENEX hosts, incl. BBNB 0/49, BBNC 3/49 (`BBN-TENEX BBN-TENEXC BBN BBND BBNE`); BBNA/F/G are TOPS-20 |
| Feb 1983 | RFC 844, 846 | bbn-tenexb (10.0.0.49) and bbn-tenexc (10.3.0.49) accept TCP Telnet, FTP and SMTP |
| 4 Nov 1983 | HOSTS.TXT | Last table with BBN-TENEXC |
| 27 Apr 1984 | HOSTS.TXT | Last table with BBN-TENEXB |
| 2 Jan 1985 | HOSTS.TXT | Last table with PARC-MAXC |
| 3 Oct 1988 | HOSTS.TXT | 3 TENEX hosts left: CECOM-1, OFFICE-1, OFFICE-8 (all FOONLY-F4) |
| 28 Nov 1988 | HOSTS.TXT | No host with OPSYS TENEX |

---

## 2. TENEX sites

### 2.1 Site list (first appearance as TENEX, as far as the sources show)

| Site / host | Number(s) | TENEX from | Notes (source) |
|---|---|---|---|
| BBN System A, BBN-TENEX (A) | 69 (IMP 5 h1) → 197 (IMP 5 h3) | in service 15 Jun 1970 (BBN 2015). Network server by Sep 1971 (RFC 235) | Official ident BBN-TENEXA 69 (RFC 384, Aug 1972), but its host name stayed BBN-TENEX. Named BBN-TENEXA at 197 by Aug 1974 (RFC 701). A 2050T on TOPS-20AN by Jul 1977 (BBN 2183) |
| BBN System B, BBN-TENEXB | 133 (IMP 5 h2) → 49 (IMP 49 h0), Sep 1974 | "experimental", Dec 1971 – 1972 (RFC 254, 287) | "A NEW SYSTEM (BBNB) IS NOW HOST 61" (RFC 702). TENEX until at least Apr 1984 (HOSTS.TXT) |
| BBN System C, BBN-TENEX | 241 (IMP 49 h3) from 18 Dec 1974 (RFC 667) | in the RFCs from Dec 1974 | KA10, 256K, CD230 disks (BBN 3012). Named BBN-TENEX / BBN-TENEXC / BBN / BBND / BBNE in 1982 (SYSHST). TCP in 1983 (RFC 846) |
| BBN System D, BBN-TENEXD | 133, Sep 1974 → 114 (IMP 50 h1), Nov 1974 (RFC 669/702) → 113 (1977) | Sep 1974 | TENEX 1.34.20 Mar 1977 (BBN 3607); a 1090T on TOPS-20AN by Jul 1977 (BBN 2183) |
| BBN-TENEXE | 5 (IMP 5 h0)? | 1977–78 (BBN 2183, RFC 751) | OCR "TEIJEXL" in BBN 2183, so OCR? |
| SRI-ARC (NIC) | 2 | 1971 (RFC 153, 164); server 11 Oct 1971 (RFC 235/252) | `ARC TENEX 1.26.01.04` Oct 1971; 1.31 from 1 Apr 1973. NLS. Gave way to OFFICE-1 as "NIC" in Mar 1974 (RFC 620); "no longer a server host" Jul 1975 (RFC 703) |
| SRI-AI | 66 (IMP 2 h1) | Server Apr 1972 (RFC 326) | 1971: "PDP-10, TENEX, high-speed drum, robot" (RFC 164); IMP connection through a PDP-15 (RFC 152, 597). New-Protocol Telnet Nov 1974 (RFC 669) |
| Utah, UTAH-10 | 4 | being installed Jul–Aug 1971 (RFC 193, 214); Server Feb 1972 (RFC 298) | Was a PDP-10/50 in 1969–71 (RFC 33, 101). `UTAH TENEX 1.28.03` (RFC 325). Network password `THISISANINTENTIONALLYLONGPASSWORD` (RFC 254) |
| Rand RCC PDP-10 → ISI | 71 → 86 (IMP 22 h1), Oct 1972 | Rand server Feb 1972 (RFC 298) | `TENEX 1.28,RAND EXEC 1.33.1` (RFC 307). "the RAND TENEX is now the ISI TENEX" (RFC 404/405) |
| USC-ISI, ISI-DEVTENEX → USC-ISIB, USC-ISIC, USC-ECL, USC-ISIE | 86, 150, 244 (364(8)), 215 | 1972–75 | ISIC with New Telnet by Jul 1975 (RFC 703) |
| Case, CASE-10 | 13 | TENEX by Apr 1973 (RFC 503 sockets) and Dec 1973 (RFC 597); 10/50 in Oct 1971 (RFC 254) | Calvin's conference system and the "Hack" bulletin board (RFC 592). Left the net Feb 1975 (RFC 679) |
| NASA Ames, I4-TENEX, KI4B / I4B-TENEX | 15; 79 (PDP-11, 117(8)); 143 (217(8)) | Server Jun 1972 (RFC 362) | ILLIAC IV project. KI4B-TENEX is a server in Sep 1974 (RFC 702) |
| CCA, CCA-TENEX | 31 | by Dec 1972 (RFC 433) | Datacomputer; ICCC weather demo, `WEATHER.SAV` 400+ pages, "SET THE BYTE SIZE TO 36 ('TENEX' COMMAND TO FTP)" (RFC 420). CCA-TENEX survives as an alias of CCA-UNIX in 1983–85 |
| Xerox PARC, PARC-MAXC, PARC-MAXC2 | 32 | user-only in Apr 1973 (RFC 503); limited Server Dec 1973 (RFC 597) | "(Nova)-> MAXC, TENEX". Last in HOSTS.TXT 2 Jan 1985 |
| OFFICE-1 (Tymshare for SRI-ARC) | 43 (53(8)) | Dec 1973 (RFC 597) | The NIC from 8 Mar 1974 (RFC 620). Later OFFICE-2/3/7/8/10/12/15 (1982–88) |
| SCI-TENEX → KESTREL | 45; 3/32 by 1982 | Jul 1975 (RFC 703) | Foonly F3 by 1983 (HOSTS.TXT) |
| SUMEX-AIM | 56 (70(8)) | Jul 1975 (RFC 703) | "Dual Processor" (BBN 2183, 1977). SUMEX-KI10 TENEX in the Jan–Mar 1983 tables |
| SRI-KA, DARCOM-KA, SRI-TENEX | 51 | 1977–82 (BBN 2183; SYSHST) | |
| NOSC-SECURE2 / USC-ISIR1, MOFFETT-ARC(-A/B), SRI-C3PO, ST-NIC | various | 1977–83 | "secure, message-only TENEX" planned at Moffett Field (BBN 3089) |
| SRI-NIC (Foonly F3), SRI-CSL (F2 / F4), SCRC-TENEX (CHAOS) | 0/73, 2/2, CHAOS 17402 | 1982 | SRI-NIC in TENEX examples of RFC 810/811 (`FOONLY-F3 : TENEX`). SRI-CSL TENEX until at least Oct 1993 as a host name, but its OPSYS TENEX entry ends before 1988 |

Not found: **IMSSS** is never mentioned (consistent with 10 §1b: no ARPANET
code).  **MIT** ran ITS, not TENEX.  **CMU** and **Harvard** ran DEC 10/50
(RFC 254, 618).

### 2.2 BBN's own machines (RFC 667, 18 Dec 1974)

RFC 667 (Chipman, BBN-TENEX) draws the "approved scheme to connect our
computers to the network ... effective December 18, 1974":

```
IMP 50: PDP-11 speech front end 50 (62(8)), PDP-10 SYSTEM D 114 (162(8))
IMP 5:  PDP-10 SYSTEM A 197 (305(8)), PDP-11 LPT 69 (105(8)),
        PDP-11 PACKET RADIO 133 (205(8))
IMP 49 (BBN10X-TIP): PDP-10 SYSTEM B 49 (61(8)), PDP-10 SYSTEM C 241 (361(8));
        VDH to ANALOG TIP 161
```

The PDP-11 with the line printer "is intentionally on host 105 so that a
simple minded program can respond when someone tries to ICP to its logger
socket 'To login to BBN (System C) use host number 241(10)'".

Telnet surveys around the change (E):
* Aug 1974: BBN-TENEX 105(8), BBN-TENEXB 205(8), BBN-TENEXA 305(8).
* Sep 1974: 205(8) is BBN-TENEXD, and BBNB is 61(8).
* Nov 1974: D is 162(8).
* Feb 1975: BBN-TENEX is 361(8).

Inference: in Aug–Dec 1974 the host *name* BBN-TENEX on 69 was not System A
(A was already BBN-TENEXA at 197).  It was probably the machine that became
System C at 241.  That System A was "BBN-TENEX" in Dec 1973 (RFC 594) agrees
with our 1972 setup.  The sources do not say directly which physical machine
sat on 69 between Aug and Dec 1974.

"Four systems" at BBN in Nov 1974 – Jan 1975 (BBN 3012): A, B, C, D (E).

### 2.3 Counts

* "TENEXs (9)" of 45 hosts, Jan 1973 (BBN 2522).
* 12 in RFC 597 (Dec 1973), my count: SRI-ARC, SRI-AI, UTAH-10, BBN-TENEX,
  BBN-TENEXB, CASE-10, I4-TENEX, USC-ISI, ISI-DEVTENEX, CCA-TENEX,
  PARC-MAXC, OFFICE-1.
* "fourteen TENEX systems in the network" (BBN 3106, Apr–Jun 1975).
* Mail programs: MSG on "18 SITES", HERMES on "14 SITES" (RFC 808, Jan 1979).
* HOSTS.TXT, hosts whose OPSYS is TENEX:

  | Table date | TENEX hosts |
  |---|---|
  | 19 Jan 1983 | 19 |
  | 27 May 1983 | 14 |
  | 25 Jun 1984 | 12 |
  | 3 Sep 1985 | 13 |
  | 23 Dec 1986 | 12 |
  | 4 Feb 1988 | 8 |
  | 3 Oct 1988 | 3 |
  | 28 Nov 1988 | 0 |

  These are my counts from `hosts_txt/pub/hosts/*/HOSTS.TXT`.

---

## 3. Versions

### 3.1 What the sources say

| Version | Evidence |
|---|---|
| 1.26 | `BBN-TENEX 1.26.0  6-AUG-71`, `ARC TENEX 1.26.01.04` (RFC 254, Oct 1971) |
| 1.28 | `UTAH TENEX 1.28.03, JANUARY 31, 1972` (RFC 325); Rand `TENEX 1.28` (RFC 307, Feb 1972). Our `tenex-its` 1.28 sources are dated Nov–Dec 1971 (07 §1), which fits |
| 1.29 | Ours: May–Jun 1972 at BBN.  RFC 415 (29 Nov 1972): "an early version of 1.29" at the author's site (I: other sites lagged BBN by months) |
| 1.31 | NIC "came up on TENEX 1.31 on 1-APR" 1973 (RFC 524, 543); `TENEX 1.31.18, TENEX EXEC 1.50.2` on 7 Jun 1973 (RFC 560) |
| 1.32 | Running at BBN on System A and B by Dec 1973 (RFC 594: improvement "between the TENEX version 1.31 and TENEX version 1.32"). Carries the TIP/TENEX reliability changes (RFC 636, Jun 1974). "the release of TENEX 1.32" about July 1974 (RFC 701). Has a "raw network message facility" (RFC 672, Dec 1974). "Tenex 1.32 and the Tips are now running this protocol" (RFC 694, 31 Dec 1974). The TIP guide: "Starting with TENEX Hosts running Software Version 1.32" connections survive a TENEX halt (BBN 2183) |
| 1.33 | "During this quarter [Nov 74 – Jan 75], version 1.33 of Tenex was distributed": pie-slice scheduler (new JSYSes CGRP, ATGRP, GPSGN, GACTJ per the helper's reading), multi-pack swapping, non-resident lock fix, balance-set hold (BBN 3012 pp. 20–24). NCP FSM "used in TENEX version 1.33" (RFC 689, May 1975) |
| 1.34 | "TENEX 1.34 and EXEC 1.53 support the 'CHANGE PASSWORD' command" (BBN 3012, Jan 1975). RCTE "will be released with version 1.34" (BBN 3210, Aug–Oct 1975). RFC 718 (Jun 1976) = `134.DOC`. `BBN-TENEX 1.34.20, BBN-SYSTEM-D` in Mar 1977 (BBN 3607) |
| TCP | BBN TCP "running at BBN-TENEXA, but simulates a lot of JSYS calls which will be cast into the tenex operating system during the summer" (RFC 694, 30 May 1975). RFC 942 (1985) says the first experimental TCPs were "completed in 1974" at Stanford and BBN. BBN 3089 says "operational" in Feb–Apr 1975. TCP4/IP4 for "TENEX ... KA10 processor with BBN pager" in 1981 (RFC 801) |

### 3.2 EXEC versions seen

| Date | EXEC | Site | Source |
|---|---|---|---|
| Aug–Oct 1971 | EXEC 1.32.2 ("EXE", OCR?) | BBN | RFC 254 |
| Oct 1971 | ARC EXEC 1.32 | SRI-ARC | RFC 254 |
| Jan–Apr 1972 | 1.33.3 ("EXPC", OCR?) | Utah | RFC 325 |
| Feb 1972 | RAND EXEC 1.33.1 | Rand | RFC 307 |
| Apr 1973 | 1.50.34 | BBN | EXEC manual (07 §2) |
| Jun 1973 | TENEX EXEC 1.50.2 | unnamed site | RFC 560 |
| Jan 1975 | 1.53 | BBN | BBN 3012 |
| Mar 1977 | 1.54.44 | BBN System D | BBN 3607 |

### 3.3 Distribution

* BBN distributed TENEX and the EXEC.  Rand's RFC 307 points users to the
  manuals "from the developers of Tenex: Bolt, Beranek and Newman".
* An "initial release of the RSEXEC ... has been distributed to the ARPANET
  TENEX Hosts" (BBN 2522, 1973).
* RSEXEC's "last 'official' release" was planned for January 1976 (BBN 3210).
* The RFCs contain no "TENEX 1.3x will be distributed" notice.  The
  distribution evidence is in the BBN reports and in our `134-me.txt`
  (07 §1).

---

## 4. Hardware and configuration facts

* **The pager.**
  * "the BBN paging hardware" (RFC 190).
  * BBN "designed and built the necessary paging hardware, which is now being
    made available to outside research PDP-10 users", and "only two hardware
    associative registers in the current pager" (BBN 2015, 1970).
* **BBN 1971.** Two PDP-10s on a three-host IMP with the NCC, "One 10 is for
  operational use, the other for experimentation" (RFC 164).  A 13 Apr 1971
  STATISTICS printout shows 13 jobs and "83 PAGES OF USER CORE", with drum
  paging (BBN 2190).
* **Host interface.** System A and B used "distant" host interfaces, sped up
  to 310/290 kbit/s from about 100 kbit/s.  36-bit FTP between B and A ran at
  about 80 kbit/s, against "typically 25Kbaud" before (RFC 594, Dec 1973).
  Earlier: host interface "serviced (a word at a time) at a rate of about 75
  kbs" (BBN 2499).
* **CPU cost of network I/O** (RFC 392, 415, 557):
  * BIN/BOUT 120 µs per byte in fast mode (Utah, RFC 392).
  * 75–85 CPU s per megabit, about $10 at "$474.60 per cpu hour" (RFC 392).
  * After BBN work: 19 s per megabit (RJS), FTP 8.2 s for 8-bit bytes
    (RFC 557).
  * "At 2400 baud, a TTY takes 15% of the CPU" (RFC 415).
* **System C, early 1975.** "swap-limited in 256K; ... With the advent of
  multi-pack swapping, the system became cpu-limited, even in 192K"; paging on
  "5 Calcomp CD230 drives" at about 27 ms against 22 ms "for the Bryant drum"
  (BBN 3012).
  * This confirms our `PARAMS.C`: 5 packs, swapping on disk, no drum (10 §1b).
  * That the CD230 is the 3330-class drive behind the SA-10 is I.
* **Load.** BBN weekday hourly load average peaks near 10 at 1–2 pm EDT in
  July 1973, higher than ISI's (RFC 546).  The West Coast had a "substantial
  ... community of BBN-TENEX users" over TIPs (RFC 567).
* **Utah.** "limited core"; a 1½-page editor was written for interactive use
  (RFC 392).
* **SRI-AI.** IMP interface through a PDP-15 (RFC 152, 597); "high-speed
  drum, robot" (RFC 164).  This matches the PDP-15 link and TV camera in
  `params.ai` (10 §1b).
* **Ames.** I4-TENEX with a PDP-11 peripheral processor; KI4B is the KI10
  (I, consistent with 12: `PARAMS.KI4` "TNILLI-TENEX", LHOSTN 17(8) = 15).
* **SUMEX-AIM.** "Dual Processor" (BBN 2183, 1977), matching DUAL in the
  SUMEX params (10 §1b).
* **MAXC.** "(Nova)-> MAXC" (RFC 597).
* **Late hardware.** Foonly F2/F3/F4 (SRI-NIC F3, SRI-CSL F2 then F4,
  OFFICE-n F3/F4, KESTREL F3) and "Foonly F-5s running Tenex" (RFC 807,
  1982).  BBNB and BBNC are "DEC-10" (KA10, I) in 1983.

---

## 5. Network software

### 5.1 NCP

* The NCP "treats the network as a file in a way integral with other types of
  files" and "includes a teletype interface" (RFC 101, Feb 1971).
* Murphy and Tomlinson sat on the Host-Host protocol committee (RFC 102,
  107).
* Quirks:
  * the same local socket for several server connections, "the design"
    (RFC 193);
  * link numbers outside the allowed range (RFC 417);
  * an ALLocate for every one-character message (RFC 567);
  * large allocations, 17724 bits from BBN against 2944 from ITS (RFC 573).
* A rewrite of the TENEX NCP "probably handles more traffic than all other
  NCPs combined" (RFC 550, Aug 1973).
* Resynchronisation: RCR/RCS were proposed by Burchfiel and Tomlinson (RFC
  467, Feb 1973) and became RAR/RAS/RAP in TENEX 1.32 (RFC 636).
* Bughalt survival: TENEX "will not drop its ready line during a bughalt",
  and the TIP prints "Host not responding -- connection suspended" /
  "Service resumed" (RFC 636; BBN 2816).
* TENEX tells the IMP when and why it goes down (RFC 636).
* Ready-line philosophy: Burchfiel (RFC 642).
* NCP finite state machine (states CLZD, PNDG, LSNG, RFCR, … FREE; two-minute
  TIME event; IMPBUG on "funny" events): RFC 689 for 1.33.  This is a
  ready-made reference for `NETWRK`/`IMPDV`.  Our 1.29 NETSER tests states
  PNDG 2, LSNG 3, RFCR 4, OPND 7 (14 §5), the same numbers as RFC 689 (E).
* Network Debugging Protocol: "special privileged system calls which allow
  messages to be sent directly to and received directly from the IMP"
  (RFC 643, 1974).

### 5.2 TELNET

* **1971–72: old protocol on socket 1.**
  * "TENEX treats network users as half-duplex by default, you should either
    change your mode to FULLDUPLEX, or escape into NETWRK and request local
    echo" (RFC 254); the user types `FULL`.
  * BBN user TELNET herald `TELNET 30-AUG-71 RST`, with `VERBOSE?` and
    `HOST:` prompts, octal host numbers (RFC 254).
  * Tomlinson's TELNET command interpreter was reused by Utah's NETRJS
    (RFC 325).
  * The host-name list in BBN's TELNET was the strawman for standard host
    names (RFC 226 via 239, 247).
* **The TENEX group's influence on Telnet.** Thomas, Burchfiel and Tomlinson
  pointed out the asymmetric meaning of the echo commands (RFC 435), and Bob
  Thomas and Ray Tomlinson worked on the 1973 spec (RFC 495).
* **Go-Ahead complaints.** TENEX "SNDMSG" fails when GAs arrive on the FTP
  control connection (RFC 595), and the TENEX LINK breaks under GA (RFC 596).
* **New protocol.** From 1.32 (Jul 1974), servers answer on socket 27(8)
  (= 23) as well as old on 1, options "I1,3,6; O3" (RFC 701 ff.).
* **RCTE.** TENEX "Exec is willing to accept either [cr or esc], during
  filename specification" (RFC 560).  RCTE was implemented for 1.34 (RFC 718
  = `134.DOC`; BBN 3210).  The TENEX user TELNET with RCTE is "NTELNET"
  (Dodds, RFC 719).
* **Reconnection.** RCP/RCS/RCW (Thomas, RFC 426) and the RSEXEC
  reconnection experiment (Schantz, RFC 671).  RFC 671 lists TENEX
  limitations, among them "There is no facility in TENEX for handling ...
  Telnet options not recognized by the Telnet server" and ATPTY side effects.

### 5.3 File transfer

* **CPYNET.** Tomlinson: "ICP to server socket 7", ASCII command strings,
  then data on a new connection with a chosen byte size (RFC 310, 327; talk
  "The TENEX View and Experience With 'CPYNET'", RFC 309).  Socket 69 by Apr
  1973 (RFC 503).
* **FTP.**
  * Servers at all TENEXes "developed by Bob Clements at BBN" (RFC 414,
    Dec 1972).
  * TENEX needs ACCT: the account command (RFC 385), reply 331 (RFC 414),
    INACCT/OUTACCT at UCSB "to accommodate users of TENEX" (RFC 436, 477).
  * The `TENEX` command in user FTP sets byte size 36 (RFC 412 Utah; RFC 420).
  * TENEX has no record structure (RFC 448, 532), sends US (037) as
    end-of-line (RFC 571, 606), and is happy with "holey" files (RFC 520,
    535).
  * Server-server FTP (Thomas and Clements, RFC 438).
  * Free or anonymous FTP at BBN (RFC 487).
  * Paged files: TYPE XTP (RFC 683, Apr 1975).  Chunks have a 6-word header
    (checksum, sequence, NDW, page number, access, type).  An FDB is "25
    octal" words.
  * "Files only" directories cannot be FTP-logged-in (RFC 697, SUMEX).
* **SMFS** (UCSB archive interface, Jim White, RFC 409).
* **NETRJS / RJS** (RFC 307, 325, 599).  TENEX RJS used socket 15 and ASCII-63
  (RFC 599).
* **Magtape over TIP.** NETMAG (Butterfield), about 7 kbit/s (RFC 415; BBN
  2468).

### 5.4 Socket numbers (the table that matters for authenticity)

| Function | BBN-TENEX, Dec 1972 (RFC 433) | BBN-TENEX(B), Apr 1973 (RFC 503) | Official, Apr 1973 |
|---|---|---|---|
| Telnet logger | 1 | 1 | 1 |
| FTP | 3 | 3 | 3 |
| Echo | 5 | 7 | 7 |
| CPYNET | 7 | 69 | 69 |
| SYSTAT | 9 | 11 | 11 |
| DATE-TIME | 13 | 13 | 13 |
| NETSTAT | 15 | 15 | 15 |
| Oneliners | 17 | 17 | – |
| TIP News | 3604505 = x'370019' = 15600031(8) | moved to 247 = 367(8) "TIP RSEXEC Facility", 13 Mar 1973 (RFC 470) | – |

Other sites in Dec 1972:
* SRI-AI: Telnet 1, DATE-TIME 3 (!), Echo 5, CPYNET 7, SYSTAT 9, "Sorry
  NETSTAT" 11.
* ISI: Telnet 1, FTP 3, Echo 5, CPYNET 7, SYSTAT 9, DATE-TIME 13.
* CCA: Telnet 1, FTP 3, Echo 5, SYSTAT 9, NETSTAT 11.

By Apr 1973 BBN, ISI, CASE and SRI-ARC had moved to the official numbers.
Utah, I4 and SRI-AI were still on the old ones.

Further sockets:
* LINK 245, RSEXEC 247/249/251 (RFC 503).
* MSP links 192–195 (RFC 333).
* Mail authentication: from-socket 232, user sockets 234/235, data 237
  (RFC 644, 1974).

### 5.5 Mail

* **1971–72.**
  * LINK and SNDMSG were the "Inter-personal communication" tools (RFC 369).
  * Users on BBN-TENEX got "You have a message" at login, and read it with
    `TYPE MESSAGE.TXT` (RFC 254, Oct 1971).
  * On TENEX "a user usually sets the protection on his MESSAGE.TXT file such
    that anyone can append to it" (RFC 535).
* **Our 1972 binary.** `SNDMSG.SAV;9` (June 1972) prompts `TYPE LIST OF
  USERS: `, writes `>MESSAGE.TXT;1`, and contains no host or network strings
  (E, string scan with `/var/tmp/tenex-inv1/sav.py`).
* **Network SNDMSG by late 1972.**
  * "the BBN (and other TENEXes) 'SNDMSG USER@HOST' feature ... If the remote
    host is not up, the message is stored as '--UNSENT-MAIL-- USERHOST' in
    the user's directory and a background job periodically" retries
    (RFC 414).
  * It uses "the FTP MAIL command"; Braden calls it "very simple but
    extremely useful" (RFC 498, 1973).
  * READMAIL "is a little too simple" (RFC 498).
* **The @ sign.** Multics's line-kill character is "@", which "caused grief
  in reading mail from TENEX users who included their 'return address' in
  TENEX's SNDMSG syntax, as USERNAME@HOST" (RFC 614).  This is a nice
  contemporary note on the @ convention.
* **1973 SNDMSG dialogue** (RFC 543):
  ```
  @SNDMSG
  Type ? for help
  Users: JEW/DHC@NIC
  Subject: Title of message
  Message: (? for help): Text of message ... ^Z
  jew/dhc at NIC -- ok
  ```
* **TENEX mailer behaviour.** The mailer retries "for several days" and reads
  450/451 as permanent and 452–454 as temporary (RFC 630, Sussman, 1974).  It
  is "the only program which attempts to distinguish between temporary and
  permanent errors" (RFC 686).  Queued mail file names look like
  `[---].XXX@YYY` (RFC 754).
* **TENEX FTP server reply** for an unknown user: "450 No such mailbox at
  this site." (RFC 751, 1978).
* **Header syntax.** TENEX header syntax became the de-facto standard (RFC
  724), and RFC 561 (Bhushan, Pogran, Tomlinson, White, 1973) is TENEX-shaped.
  The RFC 733/822 address examples use `Neuman@BBN-TENEXA`.
* **Mail program stack, 1975.** SNDMSG, MAILER, FTPSRV and MAILSYS (BBN
  3012); MAILSYS was first used Jan 1975 (BBN 3089).  1979: MSG, HERMES, RD,
  BANANARD, MAILSTAT (RFC 808).

### 5.6 RSEXEC, TIPSER and the TIP services

* **Time line:**
  * TIP NEWS on BBN TENEX (RFC 365, 381; 1972).
  * Experimental RSEXEC "operational on TENEXs for about 8 months" by Jan 1973
    (RFC 438).
  * The RSEXEC "looks much like the standard TENEX EXEC, but not limited to
    just the local system" (RFC 441).
  * The TIP "N" command, and ICP to 367(8) at BBN-TENEX for non-TIP users
    (RFC 471).
  * Workshop at BBN on 21 May 1973, "Hosts: TENEX and TIP Groups at BBN"
    (RFC 504).
  * The TIP-TENEX accounting system (RFC 672): "The large network hosts
    (TENEX systems) perform the accounting function for the small network
    access TIPs".
  * Duplicate-database maintenance (RFC 677), with the remark that an
    independent time source "is beginning to happen with the TENEX sites".
* **RSSER** exchanges status and load averages, and feeds the EXEC **NETLOAD**
  command (RFC 546).  An RSSER deadlock was reported (RFC 626).
* **TIPSER** runs on BBN-TENEX, ISI-TENEX and soon SRI-ARC (BBN 2667, 1973).
  The TIPSER commands include NETNEWS, GRIPE, WHERE, WHO, SITES, NETSTAT,
  HOSTAT, TENXSTAT, TRMINF and LINK (BBN 3106).

### 5.7 Other programs named in RFCs

* MLTNET (RFC 339; our `mltnet.sav.3` has the same command set: "MULTI-TELNET",
  "HOSTS KNOWN TO MULTI-TELNET ARE:").
* NETSTAT, LINK, SYSTAT, TTYTST (RFC 254).
* DOCTOR, LIFE, chess (RFC 254, 369).
* SCHOLAR and LOGO at BBN (RFC 321).
* DED editor `Ded 3/14/73` (RFC 560).
* RUNOFF (RFC 592).
* NOTIFY for broadcasts (RFC 596).
* NICNAME/WHOIS for TENEX "written in assembly language (FAIL/MACRO)"
  (RFC 812, 954).
* The RR program for MARS (RFC 744).
* PARRY and DOCTOR: "PARRY was running at SAIL and DOCTOR at BBN Tenex, both
  being accessed from UCLA/SEX" (RFC 439, Jan 1973).

---

## 6. Transcripts and formats usable for the user guide

### 6.1 Login dialogues

**BBN System A, Oct 1971** (RFC 254, Bhushan; underlining lost, user input
marked by the RFC's underscores):
```
BBN-TENEX 1.26.0  6-AUG-71   EXE 1.32.2
@FULL
@LOGIN TENAR
 (PASSWORD)
ARPA
 (ACCOUNT) MIT-AKB
 JOB 3 ON TTYG1 10-OCT-71 3:30
You have a message
@TYPE MESSAGE.TXT
;<TENAR> MESSAGE.TXT;1
```
"TTYG1" is probably "TTY61" (OCR?).  For System B "the account number to be
used ... is '1' instead of the 'site name'".  Further in the same scenario:
`LINK<ESC> (to) <ESC> (user) TOMLINSON`, `;HELLO THERE?`, `BREAK (links)`,
`LIFE`, `DOCTOR`, `DIR`, `TTYTST`, `TELNET`, `LOGOUT`.

**Rand, 25 Feb 1972** (RFC 307):
```
TENEX 1.28,RAND EXEC 1.33.1
@LOGIN
(USER) HARSLEM
(PASSWORD)
(ACCOUNT #) 1
JOB 12 ON TTY10 25-FEB-72 11:12
@RJS
```

**Utah, 1 Apr 1972** (RFC 325):
```
UTAH TENEX 1.28.03, JANUARY 31, 1972 EXPC 1.33.3
[1] (USER) HICKS
(PASSWORD)
(ACCOUNT #) 500
 JOB 6 ON TTY21 1-APR-72 10:12
```

**Unnamed site, 7 Jun 1973** (RFC 560, RCTE example):
```
TENEX 1.31.18, TENEX EXEC 1.50.2
@LOGIN ARPA (PASSWORD) : ... 1000
 JOB 17 ON TTY41 7-JUN-73 14:13
@DED.SAV;1
```

### 6.2 Other dialogues

* The SRI-ARC NIC 1971 login lists guest users "MIT-MULTICS MIT-DMCG MITRE
  UCLA-CCN UTAH ILLINOIS RAND BBN-TENEX BBN-IMP AMES-ILLIAC UCLA-7" (RFC 254).
* The 1973 TENEX FTP user herald is `HOST FTP User process x.xx.x`, followed
  by `Connection opened`, `Assuming 36-bit connections.`, and the prompt `*`.
  Server replies are shown as `*< SRI-ARC FTP Server x.xx.x - at DAY DATE
  TIME` (RFC 543, 629).
* The 1973 user TELNET herald is `User Telnet x.x DATE Type HELP<cr> for
  help.`, with prompt `#` (RFC 543).
* The MLTNET command set is in RFC 339.

---

## 7. People (as the sources name them)

* **Ray Tomlinson.**
  * BBN TELNET (1971).
  * CPYNET.
  * NCP issues (RFC 193).
  * Host-Host committee.
  * RFC 467 (with Burchfiel), 529, 561, 636 and 700 (with Mader and Plummer:
    BBN's TENEX printer via a PDP-11 after "the main line printer on BBN's
    TENEX system failed" in Feb 1974).
  * RCTE (RFC 718, 719).
* **Dan Murphy.** Site contact for BBN TENEX on all 1971–72 status lists
  (RFC 235–376); MSP (RFC 333); Host-Host committee (RFC 102).
* **Bob Thomas.**
  * MLTNET (RFC 339).
  * RSEXEC (RFC 438, 441, 471, 535, 546).
  * Reconnection (RFC 426).
  * Mail signatures (RFC 644).
  * Duplicate databases (RFC 677).
* **Jerry Burchfiel.** RFC 467, 594, 603, 636, 642.
* **Bob Clements.** All TENEX FTP servers (RFC 414); RFC 438, 582, 683, 689.
* **Others at BBN:**
  * Don Allen, the RJS speedup (RFC 557).
  * Steve Chipman, BBN-TENEX liaison, RFC 667.
  * Doug Dodds, Telnet surveys and NTELNET.
  * Richard Schantz, RFC 671/672.
  * Paul Johnson, RFC 677.
  * Ted Myer and Austin Henderson, RFC 680.
  * Michael Beeler, RFC 685.
  * John Vittal, MSG.
  * Bill Plummer, RFC 700.
  * Charles Lynn, TCP, RFC 801.
  * Jon Postel was at BBNB in 1975 (`POSTEL@BBNB`, RFC 694).
* **Elsewhere:**
  * Joel Sussman, TENEX mail codes (RFC 630).
  * Hal Murray, RFC 415/420.
  * Greg Hicks, Utah, RFC 325/392/412.
  * Jim White, SRI-ARC, RFC 409/524.
  * Jim Calvin, Case, conferencing (RFC 592).
  * Jim Lieb, SUMEX (RFC 697).
* **Credits in the 1971 paper** (BBN 2180): Bobrow, Burchfiel, Murphy,
  Tomlinson; "T. R. Strollo, who led the technical staff, and J. R. Barnaby
  who implemented the EXEC".
* **The CACM paper** (Bobrow, Burchfiel, Murphy, Tomlinson, CACM 15:3, March
  1972) is cited in RFC 707/708.

---

## 8. Against our findings

**Confirmed:**
* Hosts 69 (System A) and 133 (System B) in 1972, with B "experimental"
  (RFC 254, 287, 289, 384; our `params.a/b` LHOSTN 105(8) and 205(8)).
* SRI-AI host 66 and its PDP-15 (RFC 152, 597, 669).
* SUMEX host 56 and dual processor (RFC 703, BBN 2183).
* The KI10 TENEX at Ames (KI4B-TENEX).
* System C on 241, with 5 disk packs and no drum (RFC 667, BBN 3012).
* RCTE in 1.34 (RFC 718 = `134.DOC`).
* 1.34 work starting Jan 1975 (BBN 3012 vs `<134-TENEX>` from 7 Jan 75, 07 §2).

**New precision:**
* The BBN-TENEX name moved to 241 at the reorganization of **18 Dec 1974**.
* System B moved to host 49 in **Sep 1974**.  Our 1.29 B at 133 is right for
  1972, but a 1975 B would be at 49.
* 1.32 was BBN-internal by Dec 1973 and released about Jul 1974.
* 1.33 was distributed Nov 1974 – Jan 1975.

**Partial contradictions and open points:**
* *"EXEC 1.28".* 09 §7 lists its meaning as open.  The RFCs show EXEC
  versions 1.32.2 (Aug–Oct 1971), 1.33.1 and 1.33.3 (early 1972), so an EXEC
  numbered 1.28 in June 1972 would run backwards.  I: "EXEC 1.28" in
  `texec.sav.2` is not a regular EXEC release number.  It is perhaps an EXEC
  built for, or numbered after, monitor 1.28, or a private test branch.  The
  herald our lite system prints (`... SYSTEM-A LITE EXEC 1.28`) is therefore
  probably not what BBN users saw in mid-1972.  They would have seen an EXEC
  numbered about 1.4x (cf. XDEF "1.46 by 20-Jul-72", 09).
* *Herald format.* The 1971 BBN herald puts a date and wide spacing between
  monitor and EXEC parts (`BBN-TENEX 1.26.0  6-AUG-71   EXEC 1.32.2`).  Ours
  has no date.  This may be a 1.26 to 1.29 change; the sources do not settle
  it.
* *NETSER sockets.* 14 §5 describes NETSER (1975 source) with ECHO on 7,
  DATE on 13 and CPYNET on 69.  For June 1972 the authentic BBN numbers are
  Echo 5, CPYNET 7, SYSTAT 9, DATE 13, NETSTAT 15, Oneliners 17 (RFC 433;
  CPYNET 7 also RFC 310).  NLOGER on socket 23 (New Telnet) did not exist
  before 1974.
* *Network mail in 1972.* Our `SNDMSG.SAV;9` of 13 Jun 1972 is local-only
  (E).  RFC 414 (Dec 1972) describes networked SNDMSG over FTP.  The RFCs say
  nothing about the first 1971 network mail (the usual story of SNDMSG plus
  CPYNET).  It is not confirmed or dated here.
* *TCP date.* RFC 942 says 1974, BBN 3089 says operational in early 1975, and
  RFC 694 says May 1975 at BBN-TENEXA "but simulates a lot of JSYS calls".
  The sources disagree slightly.
* *RFC 415's site.* The header says SRI, but the text implies the author's
  machine received a tape "from ETAC to CCA".  "Early version of 1.29" in Nov
  1972 may therefore refer to CCA, not SRI (uncertain).

---

## 9. What this means for the revived systems (suggestions)

**Host tables and names.**

1. For 1.29 A and B (1972), keep hosts **69 = BBN-TENEX** (nickname BBN) and
   **133 = BBN-TENEXB** (BBNB) (RFC 289).  The 1972 status lists also say
   "BBN (TENEX-A)", and the NIC site ident is BBN-TENEXA (RFC 384).
2. For a "1975" network (System C 1.34, SRI-AI 1.33), the period-correct
   addresses (RFC 667, 679, 703) are:

   | Host | Number | IMP and host |
   |---|---|---|
   | BBN-TENEX (System C) | 241 | IMP 49, host 3 |
   | BBN-TENEXB | 49 | IMP 49, host 0 |
   | BBN-TENEXA | 197 | IMP 5, host 3 |
   | BBN-TENEXD | 114 | IMP 50, host 1 |
   | SRI-AI | 66 | IMP 2, host 1 |

   If the simulated net mixes 1972 and 1975 systems, document the
   anachronism (69/133 and 241 never coexisted as TENEXes: from Dec 1974, 69
   was a printer PDP-11).  A cute touch is a fake host 69 whose logger prints
   "To login to BBN (System C) use host number 241".
3. For the 1.34 host-name file, RFC 597 (Dec 1973) and the RFC 701–703 survey
   tables give period-correct names and numbers.  RFC 620 shows the
   pre-1.33 monitor table syntax `CC.(53,OFFICE-1,USER!SERVER!TENEX)`.
   `HOSTS.MAC` switched to "BUILD HOST NAME TABLES FROM FILE" on 28 Mar 1974
   (our source), three weeks after RFC 620.

**Network services.**

4. For NETSER on 1.29, use the 1972 socket layout (§5.4): logger 1, Echo 5,
   CPYNET 7, SYSTAT 9, DATE-TIME 13, NETSTAT 15.  Drop NLOGER (23) for 1972.
   For 1.33/1.34 use the 1973 layout plus New Telnet on 23 (= 27(8)).
5. Do not give the 1972 systems FTP.  CPYNET (socket 7) is the right file
   mover; FTP and network SNDMSG belong to late 1972 onwards.  `CPYNET.SAV;5`
   is listed on the June 1972 tape but is not in the archive (09 §1).  The
   RFC 310/327 descriptions are the only protocol documentation found for it.
6. TIP News socket 15600031(8) and RSEXEC 367(8) are BBN-TENEX features of
   1972 and 1973.  They are nice-to-haves if TIP emulation ever appears.
7. For 1.32 and later, the Telnet survey row "Old on socket 1, New on 27(8),
   I1,3,6; O3" is a concrete test target for the 1.33/1.34 systems.

**Heralds and the guide.**

8. Herald strings: if a period look is wanted for 1972 A/B, the evidence
   favours a dated herald with a 1.4x EXEC rather than "EXEC 1.28" (I; see
   §8).  Changing it would be a choice, not a restoration.
9. For the user guide:
   * quote the RFC 254 BBN-A scenario (FULL, LINK, DOCTOR, LIFE, TTYTST);
   * describe MLTNET from RFC 339;
   * show the 1973 SNDMSG and FTP dialogues from RFC 543/629 for the 1.3x
     systems;
   * note the SRI-ARC NIC guest list;
   * note the Utah network password as period colour.
10. For the IMP device, the host-interface timing in RFC 594 (about 300
    kbit/s, distant interfaces) and BBN 2499 (75 kbit/s word service) give
    realistic throughput targets.  RFC 689 documents the 1.33 NCP state
    machine for debugging IMPDV/NETWRK traces.

---

## 10. RFCs (and reports) worth reading in full

| Source | Why |
|---|---|
| RFC 254 (Oct 1971) | Scenarios: BBN A/B, NIC, Utah, Rand; heralds, login, LINK, DOCTOR |
| RFC 101, 164 (1971) | Earliest NCP-in-TENEX status; BBN's two PDP-10s |
| RFC 193 (Jul 1971) | Early TENEX NCP quirks |
| RFC 307, 325 (1972) | Rand and Utah transcripts with 1.28 heralds |
| RFC 310, 327 (1972) | CPYNET protocol |
| RFC 339 (May 1972) | MLTNET manual (we hold the binary) |
| RFC 369 (Jul 1972) | User evaluation; BBN-TENEX rated best |
| RFC 381, 470, 471 (1972–73) | TIP News, RSEXEC sockets |
| RFC 414 (Dec 1972) | FTP status: Clements' TENEX servers, SNDMSG USER@HOST |
| RFC 433, 503 (Dec 1972, Apr 1973) | Per-host socket lists, old vs new TENEX layout |
| RFC 438, 441 (Jan 1973) | RSEXEC and RSP |
| RFC 543, 629 (1973–74) | TENEX SNDMSG/FTP/TELNET mail dialogues |
| RFC 546 (Aug 1973) | BBN/ISI load averages, RSSER, NETLOAD |
| RFC 560 (Aug 1973) | RCTE with a TENEX 1.31.18 login |
| RFC 571, 606 (1973) | The TENEX US end-of-line problem |
| RFC 594 (Dec 1973) | System A/B interface speed; 1.31 vs 1.32 |
| RFC 597 (Dec 1973) | Host list with OS column (12 TENEXes) |
| RFC 614, 630, 686, 751 | TENEX mail behaviour, reply codes |
| RFC 620 (Mar 1974) | Monitor host-table syntax |
| RFC 636 (Jun 1974) | TIP/TENEX reliability, 1.32 |
| RFC 667 (Dec 1974) | BBN host plan: A/B/C/D, 241 |
| RFC 671, 672 (Dec 1974) | RSEXEC reconnection, TIP accounting on 1.32 |
| RFC 683 (Apr 1975) | Paged FTP, TENEX file anatomy, FDB |
| RFC 689 (May 1975) | 1.33 NCP finite state machine |
| RFC 701, 702, 669, 679, 703 (1974–75) | Telnet surveys: dates for BBN renumbering, 1.32 release |
| RFC 718, 719 (1976) | 1.34 RCTE (= `134.DOC`) |
| RFC 724 (1977) | Why TENEX mail headers became the standard |
| RFC 801 (Nov 1981) | TCP for TENEX on KA10 with BBN pager |
| RFC 808 (1979/82) | Mail systems census, TENEX site counts |
| BBN 2015, 2180, 2190 (1970–71) | First service 15 Jun 1970; design schedule; 1971 STATISTICS printout |
| BBN 2522 (1973) | RSEXEC paper; "TENEXs (9)" |
| BBN 3012, 3089, 3210 (1974–75) | TENEX group quarterlies: 1.33 distribution, 1.34, System C disks, TCP, security, mail |
| BBN 2183 Jul-1977 revision, App. A | 1977 host table with OS per host |

Not done:
* The Westheimer daily up/down data (`data/daily.tsv`) were not analysed for
  TENEX uptime.
* The 1974 host-names PDF (`hosts_txt/pub/hosts/1974/`) has no text layer
  and was not OCR'd.
* BBN reports were read by a helper.  I re-checked the key quotations (15
  June 1970, "TENEXs (9)", 1.33 distribution, CD230/Bryant, "fourteen",
  EXEC 1.53, the 1.34.20 banner), but not every detail of §1 attributed to
  BBN 3089/3210/2183.
