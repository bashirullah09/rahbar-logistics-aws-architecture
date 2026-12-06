#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
SERVICE_NAME="com.amazonaws.${REGION}.ec2"

VPC_ID="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-mumbai-dev" "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[0].VpcId' --output text)"

VPC_CIDR="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --vpc-ids "$VPC_ID" \
  --query 'Vpcs[0].CidrBlock' --output text)"

SUBNET_ID="$(aws ec2 describe-subnets \
  --region "$REGION" \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query 'Subnets[0].SubnetId' --output text)"

SG_ID="$(aws ec2 create-security-group \
  --region "$REGION" \
  --group-name "bootcamp-n11-vpce-sg-$(date +%s)" \
  --description "Rahbar Logistics N11 VPC Endpoint SG" \
  --vpc-id "$VPC_ID" \
  --tag-specifications "ResourceType=security-group,Tags=[{Key=Name,Value=bootcamp-n11-vpce-sg},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'GroupId' --output text)"

aws ec2 authorize-security-group-ingress \
  --region "$REGION" \
  --group-id "$SG_ID" \
  --protocol tcp \
  --port 443 \
  --cidr "$VPC_CIDR" >/dev/null

VPCE_ID="$(aws ec2 create-vpc-endpoint \
  --region "$REGION" \
  --vpc-id "$VPC_ID" \
  --vpc-endpoint-type Interface \
  --service-name "$SERVICE_NAME" \
  --subnet-ids "$SUBNET_ID" \
  --security-group-ids "$SG_ID" \
  --private-dns-enabled \
  --tag-specifications "ResourceType=vpc-endpoint,Tags=[{Key=Name,Value=bootcamp-n11-ec2-vpce},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'VpcEndpoint.VpcEndpointId' --output text)"

for _ in $(seq 1 30); do
  STATE="$(aws ec2 describe-vpc-endpoints \
    --region "$REGION" \
    --vpc-endpoint-ids "$VPCE_ID" \
    --query 'VpcEndpoints[0].State' --output text)"
  [[ "$STATE" == "available" ]] && break
  sleep 4
done

echo "CREATED VPCE_ID=$VPCE_ID SG_ID=$SG_ID VPC_ID=$VPC_ID"
