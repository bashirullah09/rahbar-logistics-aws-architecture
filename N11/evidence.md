# Task N11 Acceptance Evidence

## Interface VPC Endpoint Verification (`ap-south-1`)
* **Command:** `aws ec2 describe-vpc-endpoints --region ap-south-1 --filters "Name=tag:Name,Values=bootcamp-n11-ec2-vpce" "Name=tag:Project,Values=bootcamp" --query 'VpcEndpoints[].{Id:VpcEndpointId,State:State,Type:VpcEndpointType,PrivateDns:PrivateDnsEnabled}' --output table | cat`
  * **Output:** Verified `vpce-09e8d7db4019ccd55` (`Type: Interface`, `PrivateDns: True`, `State: available`) in `mumbai-dev` with scoped HTTPS `443` security group access.
  * **Proof:** Private AWS service connectivity is provisioned without relying on public internet routing or a NAT Gateway.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK N11 COMPLETE`
  * **Proof:** Deleted the Interface VPC Endpoint and its dedicated security group (`bootcamp-n11-vpce-sg`).
