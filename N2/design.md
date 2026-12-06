# Task N2 Design Record — The VPC Layout (`mumbai-dev`)

## Problem in My Own Words
We need to build the Mumbai `dev` VPC (`10.10.0.0/16`) in `ap-south-1` across three Availability Zones (`ap-south-1a`, `ap-south-1b`, `ap-south-1c`) with three tiers (`public`, `app`, `db`). The layout must survive a single AZ failure, keep app servers off direct inbound internet access, give database subnets no route outside the VPC, and prevent automatic public IPs outside the public tier.

## Options Considered
1. **Single flat public subnet across AZs:** Simple to create, but exposes internal workloads to direct internet routing, lacks AZ/tier isolation, and complicates database isolation.
2. **Three-tier subnets across three AZs with dedicated public route table (IGW) and isolated app/db route tables (Chosen):** Isolates public load-balancer tier from private `app` and `db` tiers, disables auto-assigned public IPs on `app` and `db` subnets, and keeps `db` subnets strictly local to `10.10.0.0/16`.

## Route Tables & Justification
* **Public Route Table (`10.10.0.0/16` local + `0.0.0.0/0` -> IGW):** Used by `public` subnets so load balancers can reach the internet via the Internet Gateway.
* **App Route Table (`10.10.0.0/16` local only in N2):** Used by `app` subnets; no direct IGW route exists (outbound egress is handled separately in N3).
* **DB Route Table (`10.10.0.0/16` local only):** Used by `db` subnets so database traffic stays strictly within the VPC and never routes out of `10.10.0.0/16`.

## What We Give Up & Trade-Offs
* **No direct public IPs or internet route in `app`/`db` subnets:** Enhances security and isolation, while requiring a NAT gateway in N3 for private app egress and Bastion/SSM/private connectivity for management.

## Monthly Cost
* **$0.00 / month** for the VPC, subnets, route tables, and Internet Gateway itself (no NAT Gateway or public IPv4 charges added in N2; `Project=bootcamp`, `Owner=bashir`, `Env=lab`).
