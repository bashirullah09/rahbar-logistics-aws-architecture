#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

DEV_VPC_ID="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-mumbai-dev" "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[0].VpcId' --output text)"

SHARED_VPC_ID="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n7-mumbai-shared" "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[0].VpcId' --output text 2>/dev/null || true)"

if [[ -z "${SHARED_VPC_ID:-}" || "$SHARED_VPC_ID" == "None" ]]; then
  SHARED_VPC_ID="$(aws ec2 create-vpc \
    --region "$REGION" \
    --cidr-block "10.40.0.0/16" \
    --tag-specifications "ResourceType=vpc,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n7-mumbai-shared}]" \
    --query 'Vpc.VpcId' --output text)"
  aws ec2 modify-vpc-attribute --region "$REGION" --vpc-id "$SHARED_VPC_ID" --enable-dns-support "{\"Value\":true}"
  aws ec2 modify-vpc-attribute --region "$REGION" --vpc-id "$SHARED_VPC_ID" --enable-dns-hostnames "{\"Value\":true}"
fi

SHARED_RT_ID="$(aws ec2 create-route-table \
  --region "$REGION" \
  --vpc-id "$SHARED_VPC_ID" \
  --tag-specifications "ResourceType=route-table,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n7-shared-rt}]" \
  --query 'RouteTable.RouteTableId' --output text)"

aws ec2 create-subnet \
  --region "$REGION" \
  --vpc-id "$SHARED_VPC_ID" \
  --availability-zone "ap-south-1a" \
  --cidr-block "10.40.0.0/24" \
  --tag-specifications "ResourceType=subnet,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n7-shared-1a}]" \
  --query 'Subnet.SubnetId' --output text >/dev/null

PCX_ID="$(aws ec2 create-vpc-peering-connection \
  --region "$REGION" \
  --vpc-id "$DEV_VPC_ID" \
  --peer-vpc-id "$SHARED_VPC_ID" \
  --tag-specifications "ResourceType=vpc-peering-connection,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n7-dev-shared-peering}]" \
  --query 'VpcPeeringConnection.VpcPeeringConnectionId' --output text)"

aws ec2 accept-vpc-peering-connection --region "$REGION" --vpc-peering-connection-id "$PCX_ID" >/dev/null

APP_RT_ID="$(aws ec2 describe-route-tables \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-app-rt" "Name=tag:Project,Values=bootcamp" \
  --query 'RouteTables[0].RouteTableId' --output text)"

aws ec2 create-route --region "$REGION" --route-table-id "$APP_RT_ID" --destination-cidr-block "10.40.0.0/16" --vpc-peering-connection-id "$PCX_ID" >/dev/null 2>&1 || true
aws ec2 create-route --region "$REGION" --route-table-id "$SHARED_RT_ID" --destination-cidr-block "10.10.0.0/16" --vpc-peering-connection-id "$PCX_ID" >/dev/null 2>&1 || true

echo "CREATED PEERING=$PCX_ID DEV_VPC=$DEV_VPC_ID SHARED_VPC=$SHARED_VPC_ID SHARED_RT=$SHARED_RT_ID"
