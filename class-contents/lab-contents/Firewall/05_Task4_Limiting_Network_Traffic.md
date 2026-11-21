# SEED Labs: Firewall Exploration Lab

**Copyright © 2006 - 2021 by Wenliang Du.**  
This work is licensed under a Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License. If you remix, transform, or build upon the material, this copyright notice must be left intact, or reproduced in a way that is reasonable to the medium in which the work is being re-published.

---

## 6 Task 4: Limiting Network Traffic

In addition to blocking packets, we can also limit the number of packets that can pass through the firewall. This can be done using the `limit` module of `iptables`. In this task, we will use this module to limit how many packets from `10.9.0.5` are allowed to get into the internal network. You can use `"iptables -m limit -h"` to see the manual.

```bash
$ iptables -m limit -h
limit match options:
--limit avg                   max average match rate: default 3/hour
                              [Packets per second unless followed by
                              /sec /minute /hour /day postfixes]
--limit-burst number          number to match in a burst, default 5
```

Please run the following commands on router, and then ping `192.168.60.5` from `10.9.0.5`. Describe your observation. Please conduct the experiment with and without the second rule, and then explain whether the second rule is needed or not, and why.

```bash
iptables -A FORWARD -s 10.9.0.5 -m limit          --limit 10/minute --limit-burst 5 -j ACCEPT
iptables -A FORWARD -s 10.9.0.5 -j DROP
```

