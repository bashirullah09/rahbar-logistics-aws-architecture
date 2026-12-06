# Task I3 Design Record — Identities for the Workloads

## Problem in My Own Words
Three EC2 workloads for Rahbar Logistics (`notes-api`, `tasks-api`, and the `nightly-reconciliation-job`) share a single S3 bucket with distinct prefix-level read/write boundaries (`photos/`, `pod/`, and `reports/`). Each workload must use short-lived temporary credentials via IAM roles/instance profiles with no static credential files or repository secrets, and every IAM policy must pass automated validation before deployment.

## Options Considered
1. **Shared IAM user or long-lived access keys stored in config/environment files:** Simple to wire up initially, but creates shared blast radius, static secrets on disk/repos, and manual key-rotation overhead.
2. **Dedicated IAM role + EC2 instance profile per workload with prefix-scoped S3 policies and automated pre-deploy validation (Chosen):** Issues temporary STS session credentials automatically through EC2 metadata, isolates prefix access per workload (`notes-api` -> `photos/`, `tasks-api` -> `pod/`, `nightly-reconciliation-job` -> reads `photos/` and `pod/`, writes `reports/`), and validates policies before attaching.

## What We Give Up & Trade-Offs
* **Granularity & maintenance:** Creating three separate roles/profiles and prefix-scoped policies adds initial IAM configuration compared to a single shared role, but gives clean least-privilege isolation so compromising `notes-api` cannot read `pod/` or write `reports/`.
* **Pre-deployment validation:** Automated policy validation catches overly broad actions (`*` or wrong prefixes) before deployment, though runtime object-level audit trails still rely on S3 access/CloudTrail logging.

## Monthly Cost
* **~$0.00 / month** for IAM roles, instance profiles, and policy validation; shared S3 bucket incurs minimal storage/request cost proportional to stored objects/bytes (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
