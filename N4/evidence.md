# Task N4 Acceptance Evidence

## Tier Security Groups & NACL Enforcement Proof
* **Command:** `aws ec2 describe-security-groups --region ap-south-1 --filters "Name=tag:Name,Values=bootcamp-n4-*" | cat`
  * **Output:** `bootcamp-n4-alb-sg` allows TCP `80` and `443` from `0.0.0.0/0`; `bootcamp-n4-app-sg` allows TCP `8080` only from `bootcamp-n4-alb-sg` (`sg-0e5cf20131b9b74a9`); `bootcamp-n4-db-sg` allows TCP `5432` only from `bootcamp-n4-app-sg` (`sg-0a3253d8c8e4d8e80`) with no internet egress.
  * **Proof:** All tier traffic rules reference security groups (not instance IPs) and enforce the exact allowed ports (`80/443`, `8080`, `5432`) with zero inbound admin ports.
* **Command:** `aws ec2 describe-network-acls --region ap-south-1 --filters "Name=tag:Name,Values=bootcamp-n4-nacl" | cat`
  * **Output:** Rule `100` explicitly denies `203.0.113.0/24` on both ingress and egress before rule `200` (`allow 0.0.0.0/0`).
  * **Proof:** The attacking CIDR `203.0.113.0/24` is blocked at the subnet perimeter, while stateless vs. stateful behavior is documented in `design.md`.
