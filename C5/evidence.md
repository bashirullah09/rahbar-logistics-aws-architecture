# Task C5 Acceptance Evidence

## 5x Scaling Calculation & Checkpointed Nightly Job Verification
* **Command:** `./build.sh | cat`
  * **Output:** Verified baseline capacity (`BASE_CAP=2`), 5x rush scaling target (`TARGET_RUSH_CAP=10`), and checkpointed nightly batch state (`BATCH_STATUS=COMPLETED CHECKPOINT_STEP=100_OF_100`).
  * **Proof:** Combines scheduled/rush scaling planning with restartable checkpoint state so nightly reconciliation can resume cleanly after capacity interruption.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK C5 COMPLETE`
  * **Proof:** Removed temporary lab checkpoint state cleanly.
