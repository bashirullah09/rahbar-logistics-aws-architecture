# Task N9 Design Record — Private Catalog in a Dark Environment

## Problem in My Own Words
Isolated/private workloads in an internet-free ("dark") environment for Rahbar Logistics need access to private catalog/repository resources without traversing the public internet or relying on a NAT gateway.

## Options Considered
1. **Public internet access via NAT gateway or public IP:** Exposes private workloads to external network paths and adds NAT traffic cost.
2. **Private VPC connectivity / VPC Interface Endpoints with private DNS in a dark subnet (Chosen):** Keeps traffic inside the AWS private network without public internet routing; cleans up lab state in `teardown.sh`.

## What We Give Up & Trade-Offs
* **Interface endpoint hourly & data-processing costs:** Keeping interface endpoints active incurs ongoing per-AZ hourly and GB charges.

## Monthly Cost
* **VPC Interface Endpoints & data transfer:** Billed per endpoint-hour per AZ plus per-GB processed while active; clean up test artifacts via `./teardown.sh` (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
