# Task N3 Diagram — Outbound Internet Egress via NAT Gateway (`ap-south-1`)

- [app-1a, app-1b, app-1c] -> Route Table: bootcamp-n2-app-rt
  -> 0.0.0.0/0 -> NAT Gateway (in public-1a, Elastic IP = SMS Allowlist IP) -> IGW -> Internet

- [db-1a, db-1b, db-1c] -> Route Table: bootcamp-n2-db-rt
  -> 10.10.0.0/16 local only (NO NAT route, NO IGW route)
