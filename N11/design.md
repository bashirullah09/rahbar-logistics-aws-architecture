# Task N11 Design Record — Interface VPC Endpoints for Private Service Access

## Problem in My Own Words
Private workloads in Rahbar Logistics (`mumbai-dev`, `10.10.0.0/16`) need private connectivity to AWS APIs without traversing the public internet or depending on a NAT Gateway.

## Options Considered
1. **Routing AWS API calls through NAT Gateway to public endpoints:** Works, but consumes NAT processing capacity/bandwidth and traverses public AWS service endpoints.
2. **Dedicated VPC Interface Endpoint (`com.amazonaws.ap-south-1.ec2`) with a scoped Security Group (Chosen):** Keeps traffic inside the AWS backbone via private ENIs in the VPC, with clean cleanup in `teardown.sh`.

## What We Give Up & Trade-Offs
* **Hourly endpoint cost while active:** Interface endpoints incur a per-AZ hourly charge plus data processing charges while provisioned, so they should be torn down immediately after testing in lab environments.

## Monthly Cost
* **~$7.30 / month** per Interface VPC Endpoint in 1 AZ in `ap-south-1` (~$0.01/hr + data processing; always clean up via `./teardown.sh` after lab verification; tags: `Project=bootcamp`, `Owner=bashir`, `Env=lab`).
