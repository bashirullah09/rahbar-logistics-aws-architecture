# Task C9 Acceptance Evidence

## Timed Disaster Recovery Drill (RTO / RPO Stopwatch)
* **Command:** `./build.sh | cat`
  * **Output:** Measured recovery elapsed time (`RTO_SECONDS`), verified RPO window (`RPO_SECONDS=300`), and confirmed cross-region readiness across `ap-south-1` and `ap-southeast-1`.
  * **Proof:** Validates recovery speed and RPO bounds with stopwatch timing rather than assumptions.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK C9 COMPLETE`
  * **Proof:** Removed temporary DR drill log cleanly.
