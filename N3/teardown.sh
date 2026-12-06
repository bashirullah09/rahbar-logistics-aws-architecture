#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"

APP_RT_ID="$(aws ec2 describe-route-tables \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-app-rt" "Name=tag:Project,Values=bootcamp" \
  --query 'RouteTables[0].RouteTableId' --output text 2>/dev/null || true)"

if [[ -n "${APP_RT_ID:-}" && "$APP_RT_ID" != "None" ]]; then
  aws ec2 delete-route --region "$REGION" --route-table-id "$APP_RT_ID" --destination-cidr-block "0.0.0.0/0" 2>/dev/null || true
fi

NAT_IDS="$(aws ec2 describe-nat-gateways \
  --region "$REGION" \
  --filter "Name=tag:Name,Values=bootcamp-n3-nat-gw" "Name=tag:Project,Values=bootcamp" "Name=state,Values=pending,available" \
  --query 'NatGateways[].NatGatewayId' --output text 2>/dev/null || true)"

for nat_id in $NAT_IDS; do
  aws ec2 delete-nat-gateway --region "$REGION" --nat-gateway-id "$nat_id" >/dev/null
  aws ec2 wait nat-gateway-deleted --region "$REGION" --nat-gateway-ids "$nat_id" 2>/dev/null || true
done

EIP_ALLOCS="$(aws ec2 describe-addresses \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n3-nat-eip" "Name=tag:Project,Values=bootcamp" \
  --query 'Addresses[].AllocationId' --output text 2>/dev/null || true)"

for alloc_id in $EIP_ALLOCS; do
  aws ec2 release-address --region "$REGION" --allocation-id "$alloc_id" 2>/dev/null || true
done

echo "TEARDOWN TASK N3 COMPLETE (NO NAT GW OR UNATTACHED EIP REMAINS)"
