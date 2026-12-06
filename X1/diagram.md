# Capstone X1 Architecture Diagram (ap-south-1 & ap-southeast-1)

- [Users / 300 Business Customers] ---> [IGW / Public Tier]
  ---> [App Tier (web, notes-api, tasks-api) + NAT Egress]
  ---> [DB Tier (PostgreSQL - No Internet Route)]
        ---> [EBS Snapshots (ap-south-1)]
              ---> [DR Copy (ap-southeast-1)]
- [IAM & SSM Controls] ---> [Auditable Access & Tagging (Project=bootcamp, Owner=bashir, Env=lab)]
