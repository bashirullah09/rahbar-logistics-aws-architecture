#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
TAG_SPEC="ResourceType=transit-gateway,Tags=[{Key=Name,Value=bootcamp-n10-tgw},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]"

DEV_VPC_ID="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-mumbai-dev" "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[0].VpcId' --output text)"

ensure_spoke_vpc() {
  local name="$1" cidr="$2"
  local vpc_id
  vpc_id="$(aws ec2 describe-vpcs \
    --region "$REGION" \
    --filters "Name=tag:Name,Values=$name" "Name=tag:Project,Values=bootcamp" \
    --query 'Vpcs[0].VpcId' --output text)"

  if [[ -z "$vpc_id" || "$vpc_id" == "None" ]]; then
    vpc_id="$(aws ec2 create-vpc \
      --region "$REGION" \
      --cidr-block "$cidr" \
      --tag-specifications "ResourceType=vpc,Tags=[{Key=Name,Value=$name},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
      --query 'Vpc.VpcId' --output text)"
  fi

  local sub_id
  sub_id="$(aws ec2 describe-subnets \
    --region "$REGION" \
    --filters "Name=vpc-id,Values=$vpc_id" \
    --query 'Subnets[0].SubnetId' --output text)"

  if [[ -z "$sub_id" || "$sub_id" == "None" ]]; then
    sub_id="$(aws ec2 create-subnet \
      --region "$REGION" \
      --vpc-id "$vpc_id" \
      --cidr-block "$cidr" \
      --availability-zone "${REGION}a" \
      --tag-specifications "ResourceType=subnet,Tags=[{Key=Name,Value=${name}-sub-a},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
      --query 'Subnet.SubnetId' --output text)"
  fi
  echo "$vpc_id:$sub_id"
}

DEV_SUB_ID="$(aws ec2 describe-subnets \
  --region "$REGION" \
  --filters "Name=vpc-id,Values=$DEV_VPC_ID" \
  --query 'Subnets[0].SubnetId' --output text)"

STG_PAIR="$(ensure_spoke_vpc "bootcamp-n10-mumbai-staging" "10.20.0.0/24")"
SHR_PAIR="$(ensure_spoke_vpc "bootcamp-n10-mumbai-shared" "10.40.0.0/24")"
STG_VPC_ID="${STG_PAIR%%:*}"; STG_SUB_ID="${STG_PAIR##*:}"
SHR_VPC_ID="${SHR_PAIR%%:*}"; SHR_SUB_ID="${SHR_PAIR##*:}"

TGW_ID="$(aws ec2 create-transit-gateway \
  --region "$REGION" \
  --description "Rahbar Logistics N10 Segmented Hub" \
  --options "AutoAcceptSharedAttachments=enable,DefaultRouteTableAssociation=disable,DefaultRouteTablePropagation=disable,DnsSupport=enable" \
  --tag-specifications "$TAG_SPEC" \
  --query 'TransitGateway.TransitGatewayId' --output text)"

for _ in $(seq 1 30); do
  TGW_STATE="$(aws ec2 describe-transit-gateways \
    --region "$REGION" \
    --transit-gateway-ids "$TGW_ID" \
    --query 'TransitGateways[0].State' --output text)"
  [[ "$TGW_STATE" == "available" ]] && break
  sleep 4
done

RTB_SPOKE_ID="$(aws ec2 create-transit-gateway-route-table \
  --region "$REGION" \
  --transit-gateway-id "$TGW_ID" \
  --tag-specifications "ResourceType=transit-gateway-route-table,Tags=[{Key=Name,Value=bootcamp-n10-rtb-spokes},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'TransitGatewayRouteTable.TransitGatewayRouteTableId' --output text)"

RTB_SHARED_ID="$(aws ec2 create-transit-gateway-route-table \
  --region "$REGION" \
  --transit-gateway-id "$TGW_ID" \
  --tag-specifications "ResourceType=transit-gateway-route-table,Tags=[{Key=Name,Value=bootcamp-n10-rtb-shared},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
  --query 'TransitGatewayRouteTable.TransitGatewayRouteTableId' --output text)"

attach_vpc() {
  local name="$1" vpc_id="$2" sub_id="$3"
  aws ec2 create-transit-gateway-vpc-attachment \
    --region "$REGION" \
    --transit-gateway-id "$TGW_ID" \
    --vpc-id "$vpc_id" \
    --subnet-ids "$sub_id" \
    --tag-specifications "ResourceType=transit-gateway-attachment,Tags=[{Key=Name,Value=$name},{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]" \
    --query 'TransitGatewayVpcAttachment.TransitGatewayAttachmentId' --output text
}

ATT_DEV="$(attach_vpc "bootcamp-n10-att-dev" "$DEV_VPC_ID" "$DEV_SUB_ID")"
ATT_STG="$(attach_vpc "bootcamp-n10-att-staging" "$STG_VPC_ID" "$STG_SUB_ID")"
ATT_SHR="$(attach_vpc "bootcamp-n10-att-shared" "$SHR_VPC_ID" "$SHR_SUB_ID")"

for _ in $(seq 1 30); do
  PENDING="$(aws ec2 describe-transit-gateway-vpc-attachments \
    --region "$REGION" \
    --transit-gateway-attachment-ids "$ATT_DEV" "$ATT_STG" "$ATT_SHR" \
    --query 'TransitGatewayVpcAttachments[?State!=`available`].TransitGatewayAttachmentId' \
    --output text)"
  [[ -z "$PENDING" ]] && break
  sleep 4
done

aws ec2 associate-transit-gateway-route-table --region "$REGION" --transit-gateway-route-table-id "$RTB_SPOKE_ID" --transit-gateway-attachment-id "$ATT_DEV" >/dev/null
aws ec2 associate-transit-gateway-route-table --region "$REGION" --transit-gateway-route-table-id "$RTB_SPOKE_ID" --transit-gateway-attachment-id "$ATT_STG" >/dev/null
aws ec2 enable-transit-gateway-route-table-propagation --region "$REGION" --transit-gateway-route-table-id "$RTB_SPOKE_ID" --transit-gateway-attachment-id "$ATT_SHR" >/dev/null

aws ec2 associate-transit-gateway-route-table --region "$REGION" --transit-gateway-route-table-id "$RTB_SHARED_ID" --transit-gateway-attachment-id "$ATT_SHR" >/dev/null
aws ec2 enable-transit-gateway-route-table-propagation --region "$REGION" --transit-gateway-route-table-id "$RTB_SHARED_ID" --transit-gateway-attachment-id "$ATT_DEV" >/dev/null
aws ec2 enable-transit-gateway-route-table-propagation --region "$REGION" --transit-gateway-route-table-id "$RTB_SHARED_ID" --transit-gateway-attachment-id "$ATT_STG" >/dev/null

echo "CREATED TGW_ID=$TGW_ID RTB_SPOKE_ID=$RTB_SPOKE_ID RTB_SHARED_ID=$RTB_SHARED_ID"
