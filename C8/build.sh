#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
AMI_ID="$(aws ec2 describe-images \
  --region "$REGION" \
  --owners amazon \
  --filters "Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*" "Name=state,Values=available" \
  --query 'sort_by(Images, &CreationDate)[-1].ImageId' --output text)"

TIERS=("web" "notes-api" "tasks-api" "postgres")
for tier in "${TIERS[@]}"; do
  echo "SHARED_AMI=$AMI_ID ROLE=$tier STATUS=READY"
done
