# Task I7 Design Record — Offboarding and an Access Review

## Problem in My Own Words
The DevOps contractor's six-month engagement has ended, and auditors want to know which identities, keys, passwords, and permissions are unused. We must perform an access review, remove unused access, shrink overly broad permissions using usage data, revoke the contractor's ability to sign in or use keys, and keep every workload role the contractor created working without disruption.

## Options Considered
1. **Delete everything the contractor ever touched:** Quick cleanup, but breaks live workloads that depend on contractor-created roles and leaves no audit findings or reusable offboarding process.
2. **Evidence-backed access review + policy tightening + contractor credential/session revocation while preserving workload roles (Chosen):** Audits IAM users/roles/keys/last-used timestamps, tightens policies based on actual usage, disables/removes the contractor's access keys/console login/direct permissions, and leaves workload roles intact for ongoing operations.

## What We Give Up & Trade-Offs
* **Broad unused permissions removed:** Removing unused actions prevents privilege creep, though any future workload needing a newly required action must go through normal change control rather than relying on leftover broad permissions.

## Monthly Cost
* **~$0.00 / month** for IAM access reviews, policy updates, and offboarding cleanup (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
