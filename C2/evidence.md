# Task C2 Acceptance Evidence

## Fast Startup, Release Rollout (`v2`) & Rollback (`v1`)
* **Command:** `RELEASE_VER=v1 ./build.sh | cat` and `aws ec2 create-tags ... Key=Release,Value=v2 / v1`
  * **Output:** Instance `i-012e0882408e8dd7f` launched without downloading packages at boot, updated to `Release=v2` while `running`, and rolled back to `Release=v1` while `running`.
  * **Proof:** Release updates and rollbacks happen via a single tag/release pointer change with running instances mapped to their active release version.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK C2 COMPLETE`
  * **Proof:** Terminated `bootcamp-c2-app` test instances and waited until termination completed.
