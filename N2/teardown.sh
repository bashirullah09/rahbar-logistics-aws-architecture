#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
VPC_IDS="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-mumbai-dev" "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[].VpcId' --output text)"

for vpc_id in $VPC_IDS; do
  for sub_id in $(aws ec2 describe-subnets --region "$REGION" --filters "Name=vpc-id,Values=$vpc_id" --query 'Subnets[].SubnetId' --output text); do
    aws ec2 delete-subnet --region "$REGION" --subnet-id "$sub_id" 2>/dev/null || true
  done
  for rt_id in $(aws ec2 describe-route-tables --region "$REGION" --filters "Name=vpc-id,Values=$vpc_id" --query "RouteTables[?Associations[0].Main!=\`true\`].RouteTableId" --output text); do
    aws ec2 delete-route-table --region "$REGION" --route-table-id "$rt_id" 2>/dev/null || true
  done
  for igw_id in $(aws ec2 describe-internet-gateways --region "$REGION" --filters "Name=attachment.vpc-id,Values=$vpc_id" --query 'InternetGateways[].InternetGatewayId' --output text); do
    aws ec2 detach-internet-gateway --region "$REGION" --internet-gateway-id "$igw_id" --vpc-id "$vpc_id" 2>/dev/null || true
    aws ec2 delete-internet-gateway --region "$REGION" --internet-gateway-id "$igw_id" 2>/dev/null || true
  done
  aws ec2 delete-vpc --region "$REGION" --vpc-id "$vpc_id" 2>/dev/null || true
done

echo "TEARDOWN TASK N2 COMPLETE"
