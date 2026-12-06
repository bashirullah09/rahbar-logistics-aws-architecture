# Task N7 Design Record — Connecting Two VPCs (`mumbai-dev` <-> `mumbai-shared`)

## Problem in My Own Words
Rahbar Logistics needs private connectivity between the Mumbai `dev` VPC (`10.10.0.0/16`) and the Mumbai `shared-services` VPC (`10.40.0.0/16`) without traversing the public internet, while ensuring non-overlapping CIDRs, explicit route table updates on both sides, and awareness of VPC Peering's non-transitive routing behavior.

## Connectivity Options Compared
1. **AWS Transit Gateway:** Scales cleanly to many VPCs and hub-and-spoke transitive routing, but adds hourly attachment/data charges and extra hub complexity for a single two-VPC link in a cost-conscious lab.
2. **VPC Peering (Chosen for two non-overlapping VPCs):** Direct low-latency private routing between `10.10.0.0/16` and `10.40.0.0/16` with zero per-hour peering gateway charge (only cross-AZ/data transfer if applicable), requiring explicit route entries on both VPC route tables and no transitive routing across peered hops.

## What We Give Up & Trade-Offs
* **No transitive routing over peering:** If a third VPC peers with `mumbai-shared`, traffic does not automatically transit through `mumbai-shared` from `mumbai-dev` to the third VPC, and both sides require explicit route entries plus matching security group rules.

## Monthly Cost
* **$0.00 / month** base peering connection charge for two VPCs in `ap-south-1` (standard data transfer rules apply; `Project=bootcamp`, `Owner=bashir`, `Env=lab`).
