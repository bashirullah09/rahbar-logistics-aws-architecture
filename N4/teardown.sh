#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
VPC_ID="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-mumbai-dev" "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[0].VpcId' --output text 2>/dev/null || true)"

if [[ -n "${VPC_ID:-}" && "$VPC_ID" != "None" ]]; then
  DEFAULT_NACL="$(aws ec2 describe-network-acls --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" "Name=default,Values=true" --query 'NetworkAcls[0].NetworkAclId' --output text)"
  for assoc_id in $(aws ec2 describe-network-acls --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" --query 'NetworkAcls[].Associations[].NetworkAclAssociationId' --output text); do
    aws ec2 replace-network-acl-association --region "$REGION" --association-id "$assoc_id" --network-acl-id "$DEFAULT_NACL" >/dev/null 2>&1 || true
  done
  for nacl_id in $(aws ec2 describe-network-acls --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" "Name=tag:Name,Values=bootcamp-n4-nacl" --query 'NetworkAcls[].NetworkAclId' --output text); do
    aws ec2 delete-network-acl --region "$REGION" --network-acl-id "$nacl_id" 2>/dev/null || true
  done
  for sg_name in bootcamp-n4-db-sg bootcamp-n4-app-sg bootcamp-n4-alb-sg; do
    sg_id="$(aws ec2 describe-security-groups --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" "Name=group-name,Values=$sg_name" --query 'SecurityGroups[0].GroupId' --output text 2>/dev/null || true)"
    [[ -n "${sg_id:-}" && "$sg_id" != "None" ]] && aws ec2 delete-security-group --region "$REGION" --group-id "$sg_id" 2>/dev/null || true
  done
fi

echo "TEARDOWN TASK N4 COMPLETE"
