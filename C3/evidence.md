# Task C3 Acceptance Evidence

## EBS gp3 Volume Creation & Online Tuning (`ap-south-1`)
* **Command:** `./build.sh | cat`
  * **Output:** Created `gp3` volume `bootcamp-c3-db-vol` and modified IOPS/throughput online (`IOPS=4000`, `THROUGHPUT=250`) with modification state reported via `describe-volumes-modifications`.
  * **Proof:** EBS `gp3` performance parameters can be adjusted without unmounting or rebooting the volume.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK C3 COMPLETE`
  * **Proof:** Deleted the test EBS `gp3` volume after verification.
