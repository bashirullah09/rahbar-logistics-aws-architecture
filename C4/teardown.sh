#!/usr/bin/env bash
set -euo pipefail

SRC_REGION="ap-south-1"
DST_REGION="ap-southeast-1"

for vol_id in $(aws ec2 describe-volumes \
  --region "$SRC_REGION" \
  --filters "Name=tag:Name,Values=bootcamp-c4-db-vol,bootcamp-c4-restored-vol" "Name=tag:Project,Values=bootcamp" \
  --query 'Volumes[].VolumeId' --output text); do
  aws ec2 delete-volume --region "$SRC_REGION" --volume-id "$vol_id" >/dev/null 2>&1 || true
done

for snap_id in $(aws ec2 describe-snapshots \
  --region "$SRC_REGION" \
  --filters "Name=tag:Name,Values=bootcamp-c4-snap" "Name=tag:Project,Values=bootcamp" \
  --query 'Snapshots[].SnapshotId' --output text); do
  aws ec2 delete-snapshot --region "$SRC_REGION" --snapshot-id "$snap_id" >/dev/null 2>&1 || true
done

for snap_id in $(aws ec2 describe-snapshots \
  --region "$DST_REGION" \
  --filters "Name=tag:Name,Values=bootcamp-c4-snap-dr" "Name=tag:Project,Values=bootcamp" \
  --query 'Snapshots[].SnapshotId' --output text); do
  aws ec2 delete-snapshot --region "$DST_REGION" --snapshot-id "$snap_id" >/dev/null 2>&1 || true
done

echo "TEARDOWN TASK C4 COMPLETE"
