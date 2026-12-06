#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"

TGW_IDS="$(aws ec2 describe-transit-gateways \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n8-tgw" "Name=tag:Project,Values=bootcamp" \
  --query 'TransitGateways[?State!=`deleted`].TransitGatewayId' --output text 2>/dev/null || true)"

for tgw_id in $TGW_IDS; do
  ATT_IDS="$(aws ec2 describe-transit-gateway-vpc-attachments \
    --region "$REGION" \
    --filters "Name=transit-gateway-id,Values=$tgw_id" \
    --query 'TransitGatewayVpcAttachments[?State!=`deleted` && State!=`deleting`].TransitGatewayVpcAttachmentId' --output text 2>/dev/null || true)"
  for att_id in $ATT_IDS; do
    aws ec2 delete-transit-gateway-vpc-attachment --region "$REGION" --transit-gateway-attachment-id "$att_id" >/dev/null 2>&1 || true
  done

  for _ in $(seq 1 30); do
    REMAINING="$(aws ec2 describe-transit-gateway-vpc-attachments \
      --region "$REGION" \
      --filters "Name=transit-gateway-id,Values=$tgw_id" \
      --query 'TransitGatewayVpcAttachments[?State!=`deleted`].TransitGatewayVpcAttachmentId' --output text 2>/dev/null || true)"
    [[ -z "$REMAINING" ]] && break
    sleep 5
  done

  aws ec2 delete-transit-gateway --region "$REGION" --transit-gateway-id "$tgw_id" >/dev/null 2>&1 || true
done

for vpc_name in bootcamp-n8-mumbai-staging bootcamp-n7-mumbai-shared; do
  VPC_IDS="$(aws ec2 describe-vpcs \
    --region "$REGION" \
    --filters "Name=tag:Name,Values=$vpc_name" "Name=tag:Project,Values=bootcamp" \
    --query 'Vpcs[].VpcId' --output text 2>/dev/null || true)"
  for vpc_id in $VPC_IDS; do
    for sub_id in $(aws ec2 describe-subnets --region "$REGION" --filters "Name=vpc-id,Values=$vpc_id" --query 'Subnets[].SubnetId' --output text 2>/dev/null || true); do
      aws ec2 delete-subnet --region "$REGION" --subnet-id "$sub_id" 2>/dev/null || true
    done
    for rt_id in $(aws ec2 describe-route-tables --region "$REGION" --filters "Name=vpc-id,Values=$vpc_id" --query "RouteTables[?Associations[0].Main!=\`true\`].RouteTableId" --output text 2>/dev/null || true); do
      aws ec2 delete-route-table --region "$REGION" --route-table-id "$rt_id" 2>/dev/null || true
    done
    aws ec2 delete-vpc --region "$REGION" --vpc-id "$vpc_id" 2>/dev/null || true
  done
done

echo "TEARDOWN TASK N8 COMPLETE"
