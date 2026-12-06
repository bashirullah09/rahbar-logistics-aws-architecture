# Task C8 Diagram — Single Shared Base AMI for All Tiers

- [Shared Base OS + Security/Agent Baseline]
  ---> [Single Shared AMI]
        |-- Launch with role=web       ---> [Web Tier]
        |-- Launch with role=notes-api ---> [Notes API Tier]
        |-- Launch with role=tasks-api ---> [Tasks API Tier]
        |-- Launch with role=postgres  ---> [PostgreSQL Tier]
