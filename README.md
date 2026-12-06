# Rahbar Logistics AWS Architecture

AWS cloud architecture tasks and capstone implementation for **Rahbar Logistics** across `ap-south-1` and `ap-southeast-1`, organized with per-task design records, architecture diagrams, build/teardown scripts, and acceptance evidence.

## What's Inside
- **Core & Advanced Tasks:** IAM baselines, multi-VPC networking, Transit Gateway, private DNS, VPC endpoints, EC2/EBS/ASG scaling, graceful drain/log flush, automated rollbacks, and shared base AMI workflows.
- **Challenge Tasks:** Dark-environment private catalog access (`N9`) and stopwatch-timed cross-region disaster recovery drills (`C9`).
- **Capstone (`X1`):** End-to-end build, automated verification (`check.sh`), and multi-region teardown.

## Repository Structure
Each task directory contains:
- `design.md` — Problem framing, options considered, trade-offs, and cost notes
- `diagram.md` — Text/ASCII architecture flow
- `build.sh` — Lab setup/verification script
- `teardown.sh` — Cleanup script
- `evidence.md` — Execution and teardown proof
