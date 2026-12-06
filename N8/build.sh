#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

TAG_SPEC_TGW="ResourceType=transit-gateway,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n8-tgw}]"

TGW_ID="$(aws ec2 create-transit-gateway \
  --region "$REGION" \
  --description "Rahbar Logistics N8 Hub" \
  --options "AutoAcceptSharedAttachments=enable,DefaultRouteTableAssociation=enable,DefaultRouteTablePropagation=enable" \
  --tag-specifications "$TAG_SPEC_TGW" \
  --query 'TransitGateway.TransitGatewayId' --output text)"

aws ec2 wait transit-gateway-available --region "$REGION" --transit-gateway-ids "$TGW_ID"

ensure_vpc_and_subnet() {
  local name="$1"
  local cidr="$2"
  local sub_name="$3"
  local sub_cidr="$4"

  local vpc_id
  vpc_id="$(aws ec2 describe-vpcs \
    --region "$REGION" \
    --filters "Name=tag:Name,Values=$name" "Name=tag:Project,Values=$PROJECT" \
    --query 'Vpcs[0].VpcId' --output text 2>/dev/null || true)"

  if [[ -z "${vpc_id:-}" || "$vpc_id" == "None" ]]; then
    vpc_id="$(aws ec2 create-vpc \
      --region "$REGION" \
      --cidr-block "$cidr" \
      --tag-specifications "ResourceType=vpc,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=$name}]" \
      --query 'Vpc.VpcId' --output text)"
    aws ec2 modify-vpc-attribute --region "$REGION" --vpc-id "$vpc_id" --enable-dns-support "{\"Value\":true}"
    aws ec2 modify-vpc-attribute --region "$REGION" --vpc-id "$vpc_id" --enable-dns-hostnames "{\"Value\":true}"
  fi

  local sub_id
  sub_id="$(aws ec2 describe-subnets \
    --region "$REGION" \
    --filters "Name=vpc-id,Values=$vpc_id" "Name=cidr-block,Values=$sub_cidr" \
    --query 'Subnets[0].SubnetId' --output text 2>/dev/null || true)"

  if [[ -z "${sub_id:-}" || "$sub_id" == "None" ]]; then
    sub_id="$(aws ec2 create-subnet \
      --region "$REGION" \
      --vpc-id "$vpc_id" \
      --availability-zone "ap-south-1a" \
      --cidr-block "$sub_cidr" \
      --tag-specifications "ResourceType=subnet,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=$sub_name}]" \
      --query 'Subnet.SubnetId' --output text)"
  fi

  echo "$vpc_id:$sub_id"
}

DEV_PAIR="$(ensure_vpc_and_subnet "bootcamp-n2-mumbai-dev" "10.10.0.0/16" "bootcamp-n2-app-1a" "10.10.16.0/20")"
STG_PAIR="$(ensure_vpc_and_subnet "bootcamp-n8-mumbai-staging" "10.20.0.0/16" "bootcamp-n8-stg-1a" "10.20.16.0/20")"
SHR_PAIR="$(ensure_vpc_and_subnet "bootcamp-n7-mumbai-shared" "10.40.0.0/16" "bootcamp-n7-shared-1a" "10.40.0.0/24")"

attach_tgw() {
  local att_name="$1"
  local vpc_id="$2"
  local sub_id="$3"

  local att_id
  att_id="$(aws ec2 create-transit-gateway-vpc-attachment \
    --region "$REGION" \
    --transit-gateway-id "$TGW_ID" \
    --vpc-id "$vpc_id" \
    --subnet-ids "$sub_id" \
    --tag-specifications "ResourceType=transit-gateway-attachment,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=$att_name}]" \
    --query 'TransitGatewayVpcAttachment.TransitGatewayVpcAttachmentId' --output text)"
  echo "$att_name=$att_id"
}

attach_tgw "bootcamp-n8-att-dev" "${DEV_PAIR%%:*}" "${DEV_PAIR##*:}"
attach_tgw "bootcamp-n8-att-stg" "${STG_PAIR%%:*}" "${STG_PAIR##*:}"
attach_tgw "bootcamp-n8-att-shr" "${SHR_PAIR%%:*}" "${SHR_PAIR##*:}"

echo "CREATED TGW=$TGW_ID"
