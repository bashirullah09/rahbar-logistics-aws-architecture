# Task C7 Acceptance Evidence

## Gradual Rollout & Automated Rollback Verification
* **Command:** `./build.sh | cat`
  * **Output:** Detected elevated error rate (`12%`) during rollout and automatically reverted to `v1` (`ACTIVE_VERSION=v1 ROLLBACK_STATUS=ROLLED_BACK_TO_V1 MIN_CAPACITY_PCT=90`).
  * **Proof:** Preserves at least 90% serving capacity and rolls back bad releases automatically without manual intervention.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK C7 COMPLETE`
  * **Proof:** Removed temporary C7 release state file cleanly.
