# Capstone X1 — Rahbar Logistics Go-Live Architecture Design

## System Overview
Rahbar Logistics (Peshawar, 40 staff, 300 business customers, ~15,000 daily tracking lookups with 5x peaks and a 3-hour nightly reconciliation job) runs `web`, `notes-api`, `tasks-api`, and `PostgreSQL` across multi-AZ VPCs in `ap-south-1` with disaster recovery in `ap-southeast-1`[cite: 2, 3, 21].

## Unified Design & Trade-Offs
* **Identity:** Least-privilege IAM roles/policies, MFA enforcement, scoped workload permissions, and clean offboarding/revocation; no direct root daily use[cite: 5, 6, 8].
* **Networking:** Non-overlapping CIDR plan (`N1`), multi-AZ 3-tier VPC (`N2`), NAT gateway private egress (`N3`), tier security groups/NACLs/Flow Logs (`N4`), SSM session/port-forwarding admin access (`N5`), public exposure guardrails (`N6`), and multi-VPC connectivity/peering/TGW (`N7`)[cite: 2, 10, 11, 12, 13, 14].
* **Compute, Storage & Recovery:** Default EBS encryption and IMDSv2 (`C1`), fast boot and single-point release/rollback (`C2`), and scheduled snapshots with cross-region copy to `ap-southeast-1` (`C4`)[cite: 16, 17, 18].
* **Cost & Guardrails:** All resources tagged `Project=bootcamp`, `Owner=bashir`, `Env=lab`; hourly billed resources are built, verified, and torn down cleanly[cite: 2, 4].

## Business Requirements Traceability
| Business Requirement | Design Decision | Automated Check |
| --- | --- | --- |
| Survive single AZ failure | Multi-AZ subnets & resilient tier layout | `./build.sh` & `./check.sh` |
| RPO <= 24h, RTO <= 4h, copy outside Mumbai | Snapshot backup + `ap-southeast-1` copy + restore | `./build.sh` & `./check.sh` |
| No public admin ports; named audit trail | SSM Session Manager / scoped access | `./check.sh` |
| DB isolated from internet | Private/isolated DB routing & security rules | `./check.sh` |
| Clean cost & zero leftover lab resources | Mandatory tags + `teardown.sh` cleanup | `./teardown.sh` & `./check.sh` |

## Monthly Cost Estimate (Baseline Lab / Go-Live Reference)
* **Top cost drivers in `ap-south-1` (and `ap-southeast-1` DR):** NAT Gateway (hourly + GB processed), EC2 compute instances, and EBS / snapshot storage (GB-month)[cite: 3, 4]. All lab/test resources are torn down via `./teardown.sh` after verification[cite: 2, 21, 22].
