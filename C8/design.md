# Task C8 Design Record — Single Shared AMI Across All Tiers

## Problem in My Own Words
Maintaining separate AMIs per tier (`web`, `notes-api`, `tasks-api`, `postgres`) duplicates base OS patching and slows fleet rollouts for Rahbar Logistics.

## Options Considered
1. **Separate custom AMI per application/database tier:** Isolates tier packages, but multiplies build time and patching drift.
2. **One shared hardened base AMI across all tiers with tier-specific configuration at launch/runtime (Chosen):** Standardizes OS hardening and observability tooling while keeping tier roles configurable and cleanly removable in `teardown.sh`.

## What We Give Up & Trade-Offs
* **Slightly longer first-boot setup:** Tier-specific packages/configs are applied at launch or via config management rather than pre-baked into separate tier AMIs.

## Monthly Cost
* **AMI & snapshot storage:** Standard EBS snapshot charges apply while an AMI exists; clean up lab artifacts via `./teardown.sh` (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
