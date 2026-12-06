# Task N1 Design Record — An Address Plan for the Next Five Years

## Problem in My Own Words
Rahbar Logistics is expanding from a single server to multi-environment deployments (`dev`, `staging`, `prod`) and a `shared-services` VPC across two regions (`ap-south-1` Mumbai and `ap-southeast-1` Singapore), alongside an office network (`192.168.0.0/16`) and a partner VPC (`10.100.0.0/16`). We need a non-overlapping IPv4 plan where each VPC has three AZs and three tiers, the app tier provides at least 2,000 usable IP addresses per AZ for containers, and capacity can expand without re-addressing[cite: 2, 10].

## Options Considered
1. **Ad-hoc `/16` allocations per environment with overlapping or tight subnets:** Quick to start, but risks CIDR collisions when connecting `192.168.0.0/16` or `10.100.0.0/16` and runs out of addresses in container/app subnets[cite: 10].
2. **Non-overlapping `/16` blocks per VPC across `10.10.0.0/16`–`10.70.0.0/16` with `/20` per AZ in the app tier (4,096 total / 4,091 usable per AZ, exceeding the 2,000 usable requirement) (Chosen):** Keeps every VPC and subnet non-overlapping across Mumbai and Singapore, avoids `192.168.0.0/16` and `10.100.0.0/16`, and leaves spare `/16` blocks (`10.80.0.0/16`+) for future growth without re-addressing[cite: 10].

## Re-Addressing Lab 2 VPC (`10.0.0.0/16`) & Growing a Full VPC
* **Lab 2 (`10.0.0.0/16`):** Assigned to `10.10.0.0/16` (`mumbai-dev`) in the five-year plan so a generic `10.0.0.0/16` block does not collide with future expansion or central routing[cite: 10].
* **Growing a VPC when space runs out:** Add a secondary IPv4 CIDR block (`aws ec2 associate-vpc-cidr-block`) from an unused block in the plan (such as `10.80.0.0/16`+) and create new subnets in it rather than re-addressing existing workloads[cite: 10].

## What We Give Up & Trade-Offs
* **Larger address footprint:** Allocating `/16` per VPC and `/20` per app subnet uses more RFC1918 address space upfront, in exchange for zero re-addressing and plenty of room for container scale-out[cite: 10].

## Monthly Cost
* **$0.00 / month** — IP address planning and CIDR allocation incur no cost (`Project=bootcamp`, `Owner=bashir`, `Env=lab`)[cite: 2, 10].
