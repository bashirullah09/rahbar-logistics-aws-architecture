# Task C4 Design Record — EBS Volume Backups & Recovery (ap-south-1)

## Problem in My Own Words
Rahbar Logistics requires database volume backups on a schedule with no manual intervention, restore capability within 4 hours (and at most 24 hours of data loss), and a copy outside Mumbai (`ap-southeast-1`) while keeping monthly storage costs clear and teardown clean[cite: 3, 17, 18].

## Options Considered
1. **Manual ad-hoc snapshots only:** Prone to human omission and lacks repeatable retention or cross-region recovery discipline.
2. **Automated EBS snapshot lifecycle/creation + cross-region copy (`ap-southeast-1`) + restore verification + `teardown.sh` cleanup (Chosen):** Automates snapshot creation and cross-region copy while allowing restore testing and full cleanup of test volumes/snapshots[cite: 17, 18, 23].

## What We Give Up & Trade-Offs
* **Cross-region snapshot storage cost:** Retaining snapshot copies in `ap-southeast-1` adds per-GB-month snapshot storage fees and cross-region data transfer costs.

## Monthly Cost
* **EBS snapshots:** Billed per GB-month in `ap-south-1` and `ap-southeast-1` based on used data (~$0.05/GB-month baseline; clean up test volumes/snapshots via `./teardown.sh`; tags: `Project=bootcamp`, `Owner=bashir`, `Env=lab`)[cite: 2, 4, 17, 18].
