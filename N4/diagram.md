# Task N4 Diagram — Tier Security Groups, Attacker NACL Block & Flow Logs (`ap-south-1`)

- [Custom NACL: bootcamp-n4-nacl (Public/App/DB Subnets)]
  - Inbound Rule #100: DENY all traffic from 203.0.113.0/24
  - Inbound Rule #200: ALLOW 0.0.0.0/0 (filtered by tier Security Groups)
  - Outbound Rule #100: DENY all traffic to 203.0.113.0/24
  - Outbound Rule #200: ALLOW 0.0.0.0/0 (stateless return/ephemeral & egress)

- [Tier Security Groups (Stateful, SG-to-SG references, zero instance IPs)]
  - [Internet 0.0.0.0/0] --(TCP 80, 443)--> [bootcamp-n4-alb-sg]
  - [bootcamp-n4-alb-sg] --(TCP 8080)--> [bootcamp-n4-app-sg] (Admin via SSM outbound 443, zero inbound admin ports)
  - [bootcamp-n4-app-sg] --(TCP 5432)--> [bootcamp-n4-db-sg]  (Zero internet inbound/outbound)

- [VPC Flow Logs: bootcamp-n4-flowlogs] -> Captures ALL (ACCEPT + REJECT) traffic for mumbai-dev
