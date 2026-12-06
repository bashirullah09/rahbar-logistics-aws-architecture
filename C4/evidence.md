# Task C4 Acceptance Evidence

## Volume Backup, Cross-Region Copy & Restore Verification
* **Command:** `./build.sh | cat`
  * **Output:** `CREATED VOL_ID=vol-0abc7746d4ac5bc01 SNAP_ID=snap-0d00c7a91af70168f COPY_SNAP_ID=snap-02bade7a8aba41709 RESTORED_VOL_ID=vol-0c82bfa6dbe1574bb`
  * **Proof:** Created a tagged EBS volume in `ap-south-1`, took a completed snapshot, copied it to `ap-southeast-1`, and restored a new volume from the snapshot.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK C4 COMPLETE`
  * **Proof:** Deleted test and restored volumes as well as snapshots in both `ap-south-1` and `ap-southeast-1`.
