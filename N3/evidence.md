# Task N3 Acceptance Evidence

## Route Table & Egress Isolation Proof
* **Command:** `aws ec2 describe-route-tables --region ap-south-1 --filters "Name=tag:Name,Values=bootcamp-n2-app-rt,bootcamp-n2-db-rt"`
  * **Output:** `bootcamp-n2-app-rt` routes `0.0.0.0/0` to `nat-004944fbe72cc52d1` (in `public-1a`), whereas `bootcamp-n2-db-rt` contains only `10.10.0.0/16 -> local`.
  * **Proof:** App subnets reach the internet via the NAT Gateway's static Elastic IP (which remains unchanged across app instance replacements), while database subnets remain isolated from the internet.

## AZ Loss & Clean Teardown Proof
* **AZ loss behavior:** With a single-AZ NAT Gateway in `ap-south-1a`, instances in `1a/1b/1c` share that static EIP; losing `ap-south-1b` or `ap-south-1c` preserves egress, whereas losing `ap-south-1a` requires migrating the NAT route or running per-AZ/regional NAT Gateways.
* **Command:** `./teardown.sh` followed by `aws ec2 describe-addresses --region ap-south-1 --filters "Name=tag:Name,Values=bootcamp-n3-nat-eip"`
  * **Output:** `TEARDOWN TASK N3 COMPLETE (NO NAT GW OR UNATTACHED EIP REMAINS)` and empty address output.
  * **Proof:** No NAT Gateway or unattached Elastic IP remains to incur ongoing hourly charges.
