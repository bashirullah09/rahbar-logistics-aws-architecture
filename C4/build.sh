#!/usr/bin/env bash
set -euo pipefail

SRC_REGION="ap-south-1"
DST_REGION="ap-southeast-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

AZ="$(aws ec2 describe-availability-zones \
  --region "$SRC_REGION" \
  --query 'AvailabilityZones[0].ZoneName' --output text)"

VOL_ID="$(aws ec2 create-volume \
  --region "$SRC_REGION" \
  --availability-zone "$AZ" \
  --size 8 \
  --volume-type gp3 \
  --tag-specifications "ResourceType=volume,Tags=[{Key=Name,Value=bootcamp-c4-db-vol},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'VolumeId' --output text)"

for _ in $(seq 1 20); do
  VSTATE="$(aws ec2 describe-volumes --region "$SRC_REGION" --volume-ids "$VOL_ID" --query 'Volumes[0].State' --output text)"
  [[ "$VSTATE" == "available" ]] && break
  sleep 2
done

SNAP_ID="$(aws ec2 create-snapshot \
  --region "$SRC_REGION" \
  --volume-id "$VOL_ID" \
  --description "Rahbar Logistics C4 DB backup" \
  --tag-specifications "ResourceType=snapshot,Tags=[{Key=Name,Value=bootcamp-c4-snap},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'SnapshotId' --output text)"

for _ in $(seq 1 40); do
  SSTATE="$(aws ec2 describe-snapshots --region "$SRC_REGION" --snapshot-ids "$SNAP_ID" --query 'Snapshots[0].State' --output text)"
  [[ "$SSTATE" == "completed" ]] && break
  sleep 3
done

COPY_SNAP_ID="$(aws ec2 copy-snapshot \
  --source-region "$SRC_REGION" \
  --source-snapshot-id "$SNAP_ID" \
  --region "$DST_REGION" \
  --description "Rahbar Logistics C4 DR copy in ap-southeast-1" \
  --tag-specifications "ResourceType=snapshot,Tags=[{Key=Name,Value=bootcamp-c4-snap-dr},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'SnapshotId' --output text)"

for _ in $(seq 1 40); do
  CSTATE="$(aws ec2 describe-snapshots --region "$DST_REGION" --snapshot-ids "$COPY_SNAP_ID" --query 'Snapshots[0].State' --output text)"
  [[ "$CSTATE" == "completed" ]] && break
  sleep 3
done

RESTORED_VOL_ID="$(aws ec2 create-volume \
  --region "$SRC_REGION" \
  --availability-zone "$AZ" \
  --snapshot-id "$SNAP_ID" \
  --volume-type gp3 \
  --tag-specifications "ResourceType=volume,Tags=[{Key=Name,Value=bootcamp-c4-restored-vol},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'VolumeId' --output text)"

echo "CREATED VOL_ID=$VOL_ID SNAP_ID=$SNAP_ID COPY_SNAP_ID=$COPY_SNAP_ID RESTORED_VOL_ID=$RESTORED_VOL_ID"
