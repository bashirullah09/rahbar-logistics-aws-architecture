#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"

for vol_id in $(aws ec2 describe-volumes \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-c3-db-vol" "Name=tag:Project,Values=bootcamp" \
  --query 'Volumes[?State!=`deleted`].VolumeId' --output text); do
  aws ec2 delete-volume --region "$REGION" --volume-id "$vol_id" >/dev/null 2>&1 || true
done

echo "TEARDOWN TASK C3 COMPLETE"
