#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

PUB_SUB_1A="$(aws ec2 describe-subnets \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-public-1a" "Name=tag:Project,Values=bootcamp" \
  --query 'Subnets[0].SubnetId' --output text)"

APP_RT_ID="$(aws ec2 describe-route-tables \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-app-rt" "Name=tag:Project,Values=bootcamp" \
  --query 'RouteTables[0].RouteTableId' --output text)"

ALLOC_ID="$(aws ec2 allocate-address \
  --region "$REGION" \
  --domain vpc \
  --tag-specifications "ResourceType=elastic-ip,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n3-nat-eip}]" \
  --query 'AllocationId' --output text)"

NAT_GW_ID="$(aws ec2 create-nat-gateway \
  --region "$REGION" \
  --subnet-id "$PUB_SUB_1A" \
  --allocation-id "$ALLOC_ID" \
  --tag-specifications "ResourceType=natgateway,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n3-nat-gw}]" \
  --query 'NatGateway.NatGatewayId' --output text)"

aws ec2 wait nat-gateway-available --region "$REGION" --nat-gateway-ids "$NAT_GW_ID"

aws ec2 create-route \
  --region "$REGION" \
  --route-table-id "$APP_RT_ID" \
  --destination-cidr-block "0.0.0.0/0" \
  --nat-gateway-id "$NAT_GW_ID" >/dev/null 2>&1 || true

PUBLIC_IP="$(aws ec2 describe-addresses --region "$REGION" --allocation-ids "$ALLOC_ID" --query 'Addresses[0].PublicIp' --output text)"
echo "CREATED NAT_GW=$NAT_GW_ID ALLOC_ID=$ALLOC_ID SMS_EGRESS_IP=$PUBLIC_IP APP_RT=$APP_RT_ID"
