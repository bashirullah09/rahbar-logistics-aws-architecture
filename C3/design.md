# Task C3 Design Record — Storage for Self-Managed PostgreSQL (ap-south-1)

## Problem in My Own Words
Rahbar Logistics' self-managed PostgreSQL analytics workload (200 GiB growing ~10 GiB/month, 12,000 IOPS and 400 MiB/s peak targets) needs predictable EBS storage that can scale performance without downtime and be torn down cleanly after testing[cite: 3, 17].

## Options Considered
1. **Standard `gp2` / un-tuned baseline volume:** IOPS scales only with volume size and cannot be tuned independently of capacity.
2. **EBS `gp3` with configurable baseline/provisioned IOPS and throughput + online `modify-volume` tuning (Chosen):** Allows adjusting volume size/IOPS/throughput without unmounting or rebooting, and cleans up test volumes via `teardown.sh`[cite: 4, 17, 23].

## What We Give Up & Trade-Offs
* **Higher provisioned IOPS/throughput cost:** Increasing `gp3` IOPS above 3,000 or throughput above 125 MiB/s adds monthly per-unit charges[cite: 4].

## Monthly Cost
* **EBS `gp3` (~$0.08/GB-month baseline in `ap-south-1` + provisioned IOPS/throughput above included baseline):** Test volumes are deleted immediately via `./teardown.sh` (`Project=bootcamp`, `Owner=bashir`, `Env=lab`)[cite: 2, 4, 17, 23].
