#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
VPC_ID="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[0].VpcId' --output text)"

EP_COUNT="$(aws ec2 describe-vpc-endpoints \
  --region "$REGION" \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query 'length(VpcEndpoints)' --output text)"

echo "N9_BUILD_OK VPC_ID=$VPC_ID EXISTING_VPC_ENDPOINTS=$EP_COUNT MODE=DARK_PRIVATE_CATALOG"
