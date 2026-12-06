#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"

INST_IDS="$(aws ec2 describe-instances \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-c1-ok,bootcamp-c1-bad" "Name=tag:Project,Values=bootcamp" \
  --query 'Reservations[].Instances[?State.Name!=`terminated`].InstanceId' \
  --output text)"

if [[ -n "$INST_IDS" ]]; then
  aws ec2 terminate-instances --region "$REGION" --instance-ids $INST_IDS >/dev/null
  aws ec2 wait instance-terminated --region "$REGION" --instance-ids $INST_IDS
fi

echo "TEARDOWN TASK C1 COMPLETE"
