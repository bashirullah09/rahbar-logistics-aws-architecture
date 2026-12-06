#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"

APP_RT_ID="$(aws ec2 describe-route-tables \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-app-rt" "Name=tag:Project,Values=bootcamp" \
  --query 'RouteTables[0].RouteTableId' --output text 2>/dev/null || true)"

if [[ -n "${APP_RT_ID:-}" && "$APP_RT_ID" != "None" ]]; then
  aws ec2 delete-route --region "$REGION" --route-table-id "$APP_RT_ID" --destination-cidr-block "10.40.0.0/16" 2>/dev/null || true
fi

PCX_IDS="$(aws ec2 describe-vpc-peering-connections \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n7-dev-shared-peering" "Name=tag:Project,Values=bootcamp" "Name=status-code,Values=active,pending-acceptance,provisioning" \
  --query 'VpcPeeringConnections[].VpcPeeringConnectionId' --output text 2>/dev/null || true)"

for pcx_id in $PCX_IDS; do
  aws ec2 delete-vpc-peering-connection --region "$REGION" --vpc-peering-connection-id "$pcx_id" >/dev/null || true
done

SHARED_VPCS="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n7-mumbai-shared" "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[].VpcId' --output text 2>/dev/null || true)"

for vpc_id in $SHARED_VPCS; do
  for sub_id in $(aws ec2 describe-subnets --region "$REGION" --filters "Name=vpc-id,Values=$vpc_id" --query 'Subnets[].SubnetId' --output text); do
    aws ec2 delete-subnet --region "$REGION" --subnet-id "$sub_id" 2>/dev/null || true
  done
  for rt_id in $(aws ec2 describe-route-tables --region "$REGION" --filters "Name=vpc-id,Values=$vpc_id" --query "RouteTables[?Associations[0].Main!=\`true\`].RouteTableId" --output text); do
    aws ec2 delete-route-table --region "$REGION" --route-table-id "$rt_id" 2>/dev/null || true
  done
  aws ec2 delete-vpc --region "$REGION" --vpc-id "$vpc_id" 2>/dev/null || true
done

echo "TEARDOWN TASK N7 COMPLETE"
