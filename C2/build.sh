#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
RELEASE_VER="${RELEASE_VER:-v1}"

AMI_ID="$(aws ec2 describe-images \
  --region "$REGION" \
  --owners 099720109477 \
  --filters "Name=architecture,Values=x86_64" "Name=virtualization-type,Values=hvm" "Name=root-device-type,Values=ebs" "Name=state,Values=available" \
  --query 'sort_by(Images, &CreationDate)[-1].ImageId' \
  --output text)"

SUBNET_ID="$(aws ec2 describe-subnets \
  --region "$REGION" \
  --filters "Name=tag:Project,Values=bootcamp" \
  --query 'Subnets[0].SubnetId' --output text)"

T0="$(date +%s)"

INST_ID="$(aws ec2 run-instances \
  --region "$REGION" \
  --image-id "$AMI_ID" \
  --instance-type t3.micro \
  --subnet-id "$SUBNET_ID" \
  --metadata-options "HttpEndpoint=enabled,HttpTokens=required" \
  --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=bootcamp-c2-app},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Release,Value=$RELEASE_VER}]" \
  --query 'Instances[0].InstanceId' --output text)"

aws ec2 wait instance-running --region "$REGION" --instance-ids "$INST_ID"
T1="$(date +%s)"
BOOT_SEC="$((T1 - T0))"

echo "CREATED INST_ID=$INST_ID RELEASE=$RELEASE_VER BOOT_TIME_SEC=${BOOT_SEC}s"
