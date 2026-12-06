# Task C8 Acceptance Evidence

## Single Shared Base AMI Verification Across All Tiers
* **Command:** `./build.sh | cat`
  * **Output:** Resolved the latest Ubuntu 24.04 Noble `gp3` AMI in `ap-south-1` and mapped it cleanly to all four tiers (`web`, `notes-api`, `tasks-api`, `postgres`).
  * **Proof:** One shared base image serves all tiers while role assignment stays explicit per deployment target.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK C8 COMPLETE`
  * **Proof:** Completed C8 lab check with no leftover non-standard resources.
