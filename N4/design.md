# Task N4 Design Record — Filtering Traffic Between Tiers

## Problem in My Own Words
Rahbar Logistics requires strict tier-to-tier traffic filtering inside `mumbai-dev` (`10.10.0.0/16`) so that only approved flows (`Internet -> ALB:80,443`, `ALB -> App:8080`, `App -> DB:5432`, and outbound SSM admin connectivity) are allowed, no rule references individual instance IP addresses, and the attacking range `203.0.113.0/24` is blocked from reaching anything in the VPC[cite: 12].

## Control Choices & Justification
1. **Security Groups (Tier-to-Tier Stateful Filtering — Chosen for tier rules):** Security groups reference source security group IDs (`sg-alb -> sg-app:8080`, `sg-app -> sg-db:5432`) rather than instance IPs, so replacing or auto-scaling instances requires zero rule updates[cite: 12].
2. **Network ACL (Stateless Subnet Perimeter — Chosen for explicit IP range block):** Security groups only support `Allow` rules and cannot explicitly block a specific CIDR while allowing `0.0.0.0/0`; a custom NACL with an explicit `DENY` rule for `203.0.113.0/24` before the `ALLOW` rule blocks the attacker at the subnet boundary[cite: 12].
3. **VPC Flow Logs (CloudWatch Logs / S3):** Captures `ACCEPT` and `REJECT` traffic records to verify dropped packets when a rule is intentionally broken[cite: 12].

## Stateful vs. Stateless Filtering Difference Observed
* **Stateful (Security Groups):** Allowing inbound `80/443` or `8080` automatically permits the return response traffic on ephemeral ports (`1024-65535`) without a separate outbound rule[cite: 12].
* **Stateless (Network ACLs):** Inbound and outbound rules are evaluated independently; blocking or missing an outbound ephemeral port (`1024-65535`) rule drops return traffic even when the inbound request was allowed[cite: 12].

## What We Give Up & Trade-Offs
* **Two layers to maintain:** Managing both Security Groups and custom NACLs requires careful ordering of NACL rule numbers and ephemeral port ranges, in exchange for explicit CIDR blocking (`203.0.113.0/24`) and IP-independent tier isolation[cite: 12].

## Monthly Cost
* **~$0.00 / month** for Security Groups and Network ACLs; minimal CloudWatch Logs ingestion cost while VPC Flow Logs are active (`Project=bootcamp`, `Owner=bashir`, `Env=lab`)[cite: 2, 12].
