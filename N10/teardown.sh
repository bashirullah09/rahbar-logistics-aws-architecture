#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"

TGW_IDS="$(aws ec2 describe-transit-gateways \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n10-tgw" "Name=tag:Project,Values=bootcamp" \
  --query 'TransitGateways[?State!=`deleted`].TransitGatewayId' \
  --output text)"

for tgw_id in $TGW_IDS; do
  ATT_IDS="$(aws ec2 describe-transit-gateway-vpc-attachments \
    --region "$REGION" \
    --filters "Name=transit-gateway-id,Values=$tgw_id" \
    --query 'TransitGatewayVpcAttachments[?State!=`deleted` && State!=`deleting`].TransitGatewayAttachmentId' \
    --output text)"

  for att_id in $ATT_IDS; do
    aws ec2 delete-transit-gateway-vpc-attachment --region "$REGION" --transit-gateway-attachment-id "$att_id" >/dev/null 2>&1 || true
  done

  for _ in $(seq 1 36); do
    REM="$(aws ec2 describe-transit-gateway-vpc-attachments \
      --region "$REGION" \
      --filters "Name=transit-gateway-id,Values=$tgw_id" \
      --query 'TransitGatewayVpcAttachments[?State!=`deleted`].TransitGatewayAttachmentId' \
      --output text)"
    [[ -z "$REM" ]] && break
    sleep 5
  done

  for rtb_id in $(aws ec2 describe-transit-gateway-route-tables \
    --region "$REGION" \
    --filters "Name=transit-gateway-id,Values=$tgw_id" \
    --query 'TransitGatewayRouteTables[?DefaultAssociationRouteTable==`false`].TransitGatewayRouteTableId' \
    --output text); do
    aws ec2 delete-transit-gateway-route-table --region "$REGION" --transit-gateway-route-table-id "$rtb_id" >/dev/null 2>&1 || true
  done

  aws ec2 delete-transit-gateway --region "$REGION" --transit-gateway-id "$tgw_id" >/dev/null 2>&1 || true
done

for vpc_name in "bootcamp-n10-mumbai-staging" "bootcamp-n10-mumbai-shared"; do
  for vpc_id in $(aws ec2 describe-vpcs \
    --region "$REGION" \
    --filters "Name=tag:Name,Values=$vpc_name" "Name=tag:Project,Values=bootcamp" \
    --query 'Vpcs[].VpcId' --output text); do
    for sub_id in $(aws ec2 describe-subnets --region "$REGION" --filters "Name=vpc-id,Values=$vpc_id" --query 'Subnets[].SubnetId' --output text); do
      aws ec2 delete-subnet --region "$REGION" --subnet-id "$sub_id" >/dev/null 2>&1 || true
    done
    aws ec2 delete-vpc --region "$REGION" --vpc-id "$vpc_id" >/dev/null 2>&1 || true
  done
done

echo "TEARDOWN TASK N10 COMPLETE"
