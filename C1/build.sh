#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

aws ec2 enable-ebs-encryption-by-default --region "$REGION" >/dev/null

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

echo "=== 1. Attempt insecure IMDS (HttpTokens=optional) launch (expected to fail) ==="
if aws ec2 run-instances \
  --region "$REGION" \
  --image-id "$AMI_ID" \
  --instance-type t3.micro \
  --subnet-id "$SUBNET_ID" \
  --metadata-options "HttpEndpoint=enabled,HttpTokens=optional" \
  --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=bootcamp-c1-bad},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" 2>&1; then
  echo "UNEXPECTED: insecure launch succeeded"
else
  echo "EXPECTED_FAIL: insecure IMDS launch blocked"
fi

echo "=== 2. Launch compliant instance with HttpTokens=required ==="
INST_ID="$(aws ec2 run-instances \
  --region "$REGION" \
  --image-id "$AMI_ID" \
  --instance-type t3.micro \
  --subnet-id "$SUBNET_ID" \
  --metadata-options "HttpEndpoint=enabled,HttpTokens=required,HttpPutResponseHopLimit=2" \
  --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=bootcamp-c1-ok},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'Instances[0].InstanceId' --output text)"

aws ec2 wait instance-running --region "$REGION" --instance-ids "$INST_ID"

EBS_ENC_DEFAULT="$(aws ec2 get-ebs-encryption-by-default --region "$REGION" --query 'EbsEncryptionByDefault' --output text)"
VOL_ID="$(aws ec2 describe-volumes \
  --region "$REGION" \
  --filters "Name=attachment.instance-id,Values=$INST_ID" \
  --query 'Volumes[0].VolumeId' --output text)"
VOL_ENC="$(aws ec2 describe-volumes --region "$REGION" --volume-ids "$VOL_ID" --query 'Volumes[0].Encrypted' --output text)"
IMDS_TOKENS="$(aws ec2 describe-instances --region "$REGION" --instance-ids "$INST_ID" --query 'Reservations[0].Instances[0].MetadataOptions.HttpTokens' --output text)"

echo "CREATED INST_ID=$INST_ID EBS_ENC_DEFAULT=$EBS_ENC_DEFAULT VOL_ID=$VOL_ID VOL_ENC=$VOL_ENC IMDS_TOKENS=$IMDS_TOKENS"
