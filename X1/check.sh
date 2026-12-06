#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
DR_REGION="ap-southeast-1"

VPC_COUNT="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Project,Values=bootcamp" \
  --query 'length(Vpcs)' --output text)"

EBS_ENC="$(aws ec2 get-ebs-encryption-by-default \
  --region "$REGION" \
  --query 'EbsEncryptionByDefault' --output text)"

DR_SNAPS="$(aws ec2 describe-snapshots \
  --region "$DR_REGION" \
  --filters "Name=tag:Project,Values=bootcamp" \
  --query 'length(Snapshots)' --output text)"

echo "X1_CHECK VPC_COUNT=$VPC_COUNT EBS_ENC_DEFAULT=$EBS_ENC DR_REGION_SNAPSHOTS=$DR_SNAPS"
