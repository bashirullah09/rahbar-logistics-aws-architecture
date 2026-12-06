# Task I4 Acceptance Evidence

## Acceptance Criteria Proof
* **Vendor access from own account (metrics & inventory):** `bootcamp-i4-monitoring-vendor-role` trusts the vendor's AWS account ID and allows `cloudwatch:GetMetricData`, `cloudwatch:GetMetricStatistics`, `cloudwatch:ListMetrics`, `ec2:DescribeInstances`, `ec2:DescribeRegions`, `ec2:DescribeAvailabilityZones`, and `tag:GetResources`.
* **External ID required (confused deputy defense):** The trust policy enforces `StringEquals` on `sts:ExternalId`; any assume-role request omitting or mismatching the agreed `ExternalId` is denied.
* **No S3 object access:** Neither `s3:GetObject` nor `s3:ListBucket` is granted in the vendor policy, so the vendor cannot read S3 objects.
* **Auditability & single-step revocation:** CloudTrail records every session under the vendor's assumed-role identity, and `./teardown.sh` (or detaching/deleting the role) cuts off vendor access in a single step.
