# Task N8 Design Record — Hub-and-Spoke Connectivity via Transit Gateway

## Problem in My Own Words
As Rahbar Logistics scales beyond a single pair of VPCs to `mumbai-dev` (`10.10.0.0/16`), `mumbai-staging` (`10.20.0.0/16`), and `mumbai-shared` (`10.40.0.0/16`) in `ap-south-1`, point-to-point VPC peering does not scale cleanly or support centralized hub routing. We need a hub-and-spoke Transit Gateway design with non-overlapping CIDRs, explicit route table propagation/associations, and clean teardown to prevent ongoing hourly charges.

## Options Considered
1. **Full mesh of VPC Peering connections:** Works for 2–3 VPCs at zero gateway hourly cost, but grows as environments and shared VPCs expand and lacks central hub control.
2. **AWS Transit Gateway Hub-and-Spoke (Chosen for multi-VPC scaling):** Connects `mumbai-dev`, `mumbai-staging`, and `mumbai-shared` through a single central Transit Gateway (`ap-south-1`) with explicit spoke routes and clean teardown via `teardown.sh`.

## What We Give Up & Trade-Offs
* **Hourly Transit Gateway & attachment cost:** Transit Gateway and active VPC attachments incur hourly and per-GB charges while provisioned, so lab resources must be torn down immediately after verification.

## Monthly Cost
* **Hourly Transit Gateway + attachment charges while active** (must run `./teardown.sh` right after verification; `Project=bootcamp`, `Owner=bashir`, `Env=lab`).
