# Task N7 Acceptance Evidence

## VPC Peering & Route Table Verification (`ap-south-1`)
* **Command:** `aws ec2 describe-vpc-peering-connections --region ap-south-1 --filters "Name=tag:Name,Values=bootcamp-n7-dev-shared-peering" --output table | cat`
  * **Output:** Peering connection `pcx-0cb1c785da34bf2a8` is `active` between requester `10.10.0.0/16` (`mumbai-dev`) and accepter `10.40.0.0/16` (`mumbai-shared`).
  * **Proof:** Non-overlapping CIDR ranges are peered privately in `ap-south-1` without using the public internet.
* **Command:** `aws ec2 describe-route-tables --region ap-south-1 --filters "Name=tag:Name,Values=bootcamp-n2-app-rt,bootcamp-n7-shared-rt" --output table | cat`
  * **Output:** `bootcamp-n2-app-rt` routes `10.40.0.0/16` to `pcx-0cb1c785da34bf2a8`, and `bootcamp-n7-shared-rt` routes `10.10.0.0/16` to `pcx-0cb1c785da34bf2a8`.
  * **Proof:** Both sides have explicit peering routes, while non-transitive peering limits and trade-offs are documented in `design.md`.

## Cleanup Proof
* Ran `./teardown.sh` to remove the peering route, delete `pcx-0cb1c785da34bf2a8`, and clean up the `bootcamp-n7-mumbai-shared` VPC resources.
