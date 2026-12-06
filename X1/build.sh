#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
DR_REGION="ap-southeast-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

VPC_ID="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-mumbai-dev" "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[0].VpcId' --output text)"

aws ec2 create-tags \
  --region "$REGION" \
  --resources "$VPC_ID" \
  --tags "Key=Capstone,Value=X1" "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null

echo "X1_BUILD_OK REGION=$REGION DR_REGION=$DR_REGION VPC_ID=$VPC_ID"
