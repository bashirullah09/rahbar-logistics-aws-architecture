#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"

VPCE_IDS="$(aws ec2 describe-vpc-endpoints \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n11-ec2-vpce" "Name=tag:Project,Values=bootcamp" \
  --query 'VpcEndpoints[?State!=`deleted`].VpcEndpointId' \
  --output text)"

if [[ -n "$VPCE_IDS" ]]; then
  aws ec2 delete-vpc-endpoints \
    --region "$REGION" \
    --vpc-endpoint-ids $VPCE_IDS >/dev/null 2>&1 || true

  for _ in $(seq 1 36); do
    REM="$(aws ec2 describe-vpc-endpoints \
      --region "$REGION" \
      --vpc-endpoint-ids $VPCE_IDS \
      --query 'VpcEndpoints[?State!=`deleted`].VpcEndpointId' \
      --output text 2>/dev/null || true)"
    [[ -z "$REM" ]] && break
    sleep 5
  done
fi

for sg_id in $(aws ec2 describe-security-groups \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n11-vpce-sg" "Name=tag:Project,Values=bootcamp" \
  --query 'SecurityGroups[].GroupId' \
  --output text); do
  aws ec2 delete-security-group --region "$REGION" --group-id "$sg_id" >/dev/null 2>&1 || true
done

echo "TEARDOWN TASK N11 COMPLETE"
