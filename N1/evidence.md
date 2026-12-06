# Task N1 Acceptance Evidence

## Planned & External Networks Table
| Network Name | CIDR | Region / Scope | Purpose |
| --- | --- | --- | --- |
| `office-lan` | `192.168.0.0/16` | Peshawar Office | Reserved corporate LAN range |
| `partner-vpc` | `10.100.0.0/16` | Partner Warehouse | Reserved partner VPC range |
| `mumbai-dev` | `10.10.0.0/16` | `ap-south-1` | Dev environment (3 AZs x 3 tiers) |
| `mumbai-staging` | `10.20.0.0/16` | `ap-south-1` | Staging environment (3 AZs x 3 tiers) |
| `mumbai-prod` | `10.30.0.0/16` | `ap-south-1` | Production environment (3 AZs x 3 tiers) |
| `mumbai-shared` | `10.40.0.0/16` | `ap-south-1` | Mumbai shared services (DNS/monitoring) |
| `singapore-dev` | `10.50.0.0/16` | `ap-southeast-1` | Singapore dev environment (3 AZs x 3 tiers) |
| `singapore-staging` | `10.60.0.0/16` | `ap-southeast-1` | Singapore staging environment (3 AZs x 3 tiers) |
| `singapore-prod` | `10.70.0.0/16` | `ap-southeast-1` | Singapore prod / DR environment (3 AZs x 3 tiers) |
| `singapore-shared` | `10.75.0.0/16` | `ap-southeast-1` | Singapore shared services (3 AZs x 3 tiers) |

## Sample VPC Subnet Split: `mumbai-dev` (`10.10.0.0/16`)
AWS reserves 5 IP addresses in every subnet (`.0` network, `.1` VPC router, `.2` AWS DNS, `.3` future use, `.255`/broadcast reserved).

| AZ | Tier | Subnet CIDR | Total IPs | Usable IPs (`total - 5`) |
| --- | --- | --- | --- | --- |
| `ap-south-1a` | `public` | `10.10.0.0/24` | 256 | 251 |
| `ap-south-1a` | `app` | `10.10.16.0/20` | 4,096 | 4,091 |
| `ap-south-1a` | `db` | `10.10.8.0/24` | 256 | 251 |
| `ap-south-1b` | `public` | `10.10.32.0/24` | 256 | 251 |
| `ap-south-1b` | `app` | `10.10.48.0/20` | 4,096 | 4,091 |
| `ap-south-1b` | `db` | `10.10.40.0/24` | 256 | 251 |
| `ap-south-1c` | `public` | `10.10.64.0/24` | 256 | 251 |
| `ap-south-1c` | `app` | `10.10.80.0/20` | 4,096 | 4,091 |
| `ap-south-1c` | `db` | `10.10.72.0/24` | 256 | 251 |

## Acceptance Criteria Proof
* **Command:** `./build.sh`
  * **Output:** `OVERLAP_CHECK: PASSED (0 overlaps across all 10 planned/external CIDRs)` plus per-subnet usable IP counts (`4091` usable IPs per app subnet, exceeding the `2000` minimum).
  * **Proof:** Programmatic overlap verification confirms zero CIDR collisions across all planned and external ranges while providing ample capacity per AZ and tier.
