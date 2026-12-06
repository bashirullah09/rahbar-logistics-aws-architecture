# Task C6 Acceptance Evidence

## Graceful Scale-Out Readiness & Scale-In Drain/Log Flush Verification
* **Command:** `./build.sh | cat`
  * **Output:** Verified readiness gate (`READY_CHECK=PASS`), connection draining (`DRAIN_CHECK=PASS`), and pre-termination log flush (`LOG_FLUSH_CHECK=PASS`).
  * **Proof:** Ensures traffic starts only after health readiness and scale-in completes draining and log export before termination.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK C6 COMPLETE`
  * **Proof:** Removed temporary C6 log directory cleanly.
