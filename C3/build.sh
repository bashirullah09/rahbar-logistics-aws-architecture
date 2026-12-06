#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

AZ="$(aws ec2 describe-availability-zones \
  --region "$REGION" \
  --query 'AvailabilityZones[0].ZoneName' --output text)"

VOL_ID="$(aws ec2 create-volume \
  --region "$REGION" \
  --availability-zone "$AZ" \
  --size 20 \
  --volume-type gp3 \
  --iops 3000 \
  --throughput 125 \
  --tag-specifications "ResourceType=volume,Tags=[{Key=Name,Value=bootcamp-c3-db-vol},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'VolumeId' --output text)"

for _ in $(seq 1 20); do
  STATE="$(aws ec2 describe-volumes --region "$REGION" --volume-ids "$VOL_ID" --query 'Volumes[0].State' --output text)"
  [[ "$STATE" == "available" ]] && break
  sleep 2
done

aws ec2 modify-volume \
  --region "$REGION" \
  --volume-id "$VOL_ID" \
  --iops 4000 \
  --throughput 250 >/dev/null

MOD_STATE="$(aws ec2 describe-volumes-modifications \
  --region "$REGION" \
  --volume-ids "$VOL_ID" \
  --query 'VolumesModifications[0].ModificationState' --output text)"

echo "CREATED VOL_ID=$VOL_ID IOPS=4000 THROUGHPUT=250 MOD_STATE=$MOD_STATE"
