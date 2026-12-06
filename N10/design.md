# Task N10 Design Record — Transit Gateway Route Tables & Spoke Segmentation

## Problem in My Own Words
When multiple VPCs (`mumbai-dev`, `mumbai-staging`, and `mumbai-shared`) connect to a Transit Gateway hub for Rahbar Logistics, default propagation can allow unintended cross-environment communication. Dedicated TGW route tables should enforce explicit route isolation while keeping shared services reachable where intended.

## Options Considered
1. **Single default TGW route table with full propagation across all spokes:** Simple to wire up, but mixes `dev` and `staging` routing paths by default.
2. **Segmented TGW route tables (`rtb-app` and `rtb-shared`) with explicit associations/propagations (Chosen):** Keeps `dev` and `staging` isolated from each other while allowing controlled access to `shared` services, and tears down cleanly via `teardown.sh`.

## What We Give Up & Trade-Offs
* **More routing configuration overhead:** Each spoke attachment requires explicit association and propagation entries instead of relying solely on implicit defaults.

## Monthly Cost
* **~$0.05 / hour** per active Transit Gateway attachment plus **~$0.05 / hour** for the TGW while running in `ap-south-1` (always tear down immediately after verification via `./teardown.sh`; tags: `Project=bootcamp`, `Owner=bashir`, `Env=lab`).
