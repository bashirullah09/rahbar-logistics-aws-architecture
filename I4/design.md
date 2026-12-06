# Task I4 Design Record — Access for the Monitoring Vendor

## Problem in My Own Words
Rahbar Logistics wants an external SaaS monitoring vendor to read CloudWatch metrics and EC2/resource inventory in `ap-south-1` from the vendor's own AWS account. We must avoid creating IAM users or static access keys, prevent confused-deputy attacks from other vendor customers, log all vendor actions in our account, and be able to revoke access in one step.

## Options Considered
1. **Create an IAM user with static access keys for the vendor:** Simple to configure initially, but creates long-lived secrets that risk leaks and require manual key rotation.
2. **Cross-account IAM role (`sts:AssumeRole`) with a unique `sts:ExternalId` condition and read-only monitoring policy (Chosen):** Uses temporary STS credentials assumed from the vendor's account, enforces a shared secret `ExternalId` to block confused-deputy attempts, records every call with the vendor's assumed identity in CloudTrail, and revokes access immediately by deleting/updating the role.

## Confused Deputy Attack in My Own Words
A confused-deputy issue happens when a third-party service (the monitoring vendor) acts on behalf of multiple customers using a shared role or service identity. If Customer B knows or guesses Customer A's role ARN and tricks the vendor into assuming it without a per-customer secret (`ExternalId`), the vendor's cross-tenant workflow could read Customer A's telemetry/inventory. Requiring a unique `sts:ExternalId` proves the request is authorized for Rahbar Logistics specifically.

## What We Give Up & Trade-Offs
* **Operational simplicity vs. strict boundary:** Requires coordinating the `ExternalId` and vendor account ID upfront, while giving up any S3 object access (`s3:GetObject` is never granted) and allowing instant single-step revocation.

## Monthly Cost
* **~$0.00 / month** for IAM cross-account roles and STS assume-role calls; standard CloudWatch/CloudTrail usage applies per account rules (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
EOF

cat << 'SCRIPT_END' > diagram.md
# Task I4 Diagram — Cross-Account Monitoring Access (ap-south-1)

- [Monitoring Vendor Account] -> sts:AssumeRole (Condition: sts:ExternalId == agreed-value)
  -> Role: bootcamp-i4-monitoring-vendor-role (Read-only metrics & describe/inventory only; NO s3:GetObject)
  -> Recorded in Rahbar Account CloudTrail with assumed-role principal
EOF

cat << 'SCRIPT_END' > build.sh
#!/usr/bin/env bash
set -euo pipefail

PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
VENDOR_ACCOUNT_ID="${1:-}"
EXTERNAL_ID="${2:-}"
ROLE_NAME="bootcamp-i4-monitoring-vendor-role"

if [[ -z "$VENDOR_ACCOUNT_ID" || -z "$EXTERNAL_ID" ]]; then
  echo "Usage: $0 <vendor-aws-account-id> <agreed-external-id>" >&2
  exit 1
fi

cat << TRUST_END > /tmp/i4-trust.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::${VENDOR_ACCOUNT_ID}:root" },
      "Action": "sts:AssumeRole",
      "Condition": {
        "StringEquals": {
          "sts:ExternalId": "${EXTERNAL_ID}"
        }
      }
    }
  ]
}
TRUST_END

cat << 'POL_END' > /tmp/i4-read-monitoring.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowMetricsAndInventoryRead",
      "Effect": "Allow",
      "Action": [
        "cloudwatch:GetMetricData",
        "cloudwatch:GetMetricStatistics",
        "cloudwatch:ListMetrics",
        "ec2:DescribeInstances",
        "ec2:DescribeRegions",
        "ec2:DescribeAvailabilityZones",
        "tag:GetResources"
      ],
      "Resource": "*"
    }
  ]
}
POL_END

aws iam create-role \
  --role-name "$ROLE_NAME" \
  --assume-role-policy-document "file:///tmp/i4-trust.json" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null 2>&1 || \
aws iam update-assume-role-policy \
  --role-name "$ROLE_NAME" \
  --policy-document "file:///tmp/i4-trust.json"

aws iam put-role-policy \
  --role-name "$ROLE_NAME" \
  --policy-name "bootcamp-i4-monitoring-read" \
  --policy-document "file:///tmp/i4-read-monitoring.json"

rm -f /tmp/i4-*.json
echo "CREATED ROLE $ROLE_NAME FOR VENDOR ACCOUNT $VENDOR_ACCOUNT_ID"
