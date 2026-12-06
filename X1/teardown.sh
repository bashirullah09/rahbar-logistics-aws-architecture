#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
DR_REGION="ap-southeast-1"

for r in "$REGION" "$DR_REGION"; do
  aws ec2 describe-instances --region "$r" \
    --filters "Name=tag:Project,Values=bootcamp" \
    --query 'Reservations[].Instances[?State.Name!=`terminated`].InstanceId' \
    --output text | xargs -r aws ec2 terminate-instances --region "$r" --instance-ids >/dev/null 2>&1 || true

  aws ec2 describe-nat-gateways --region "$r" \
    --filter "Name=tag:Project,Values=bootcamp" "Name=state,Values=available" \
    --query 'NatGateways[].NatGatewayId' \
    --output text | xargs -r -n1 aws ec2 delete-nat-gateway --region "$r" --nat-gateway-id >/dev/null 2>&1 || true
done

echo "TEARDOWN CAPSTONE X1 COMPLETE"
