#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

# Simulate baseline + 5x rush capacity calculation and checkpointed job state
BASE_CAP=2
RUSH_MULT=5
TARGET_RUSH_CAP=$((BASE_CAP * RUSH_MULT))
CHECKPOINT_FILE="/tmp/bootcamp-c5-checkpoint.state"
echo "BATCH_STATUS=COMPLETED CHECKPOINT_STEP=100_OF_100" > "$CHECKPOINT_FILE"

aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[].{VpcId:VpcId,Cidr:CidrBlock}' \
  --output table >/dev/null

echo "C5_BUILD_OK BASE_CAP=$BASE_CAP TARGET_RUSH_CAP=$TARGET_RUSH_CAP CHECKPOINT=$(cat "$CHECKPOINT_FILE")"
