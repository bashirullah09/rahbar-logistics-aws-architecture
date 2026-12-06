#!/usr/bin/env bash
set -euo pipefail

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
BOUNDARY_ARN="arn:aws:iam::${ACCOUNT_ID}:policy/bootcamp-i6-workload-ceiling"
CONTRACTOR_POL_ARN="arn:aws:iam::${ACCOUNT_ID}:policy/bootcamp-i6-contractor-delegated-admin"
CONTRACTOR_USER="contractor-i6"

# Clean up any test workload roles/profiles created during I6
for r in $(aws iam list-roles --query "Roles[?starts_with(RoleName, 'workload-i6-')].RoleName" --output text 2>/dev/null || true); do
  for p in $(aws iam list-instance-profiles-for-role --role-name "$r" --query "InstanceProfiles[].InstanceProfileName" --output text 2>/dev/null || true); do
    aws iam remove-role-from-instance-profile --instance-profile-name "$p" --role-name "$r" 2>/dev/null || true
    aws iam delete-instance-profile --instance-profile-name "$p" 2>/dev/null || true
  done
  for pol in $(aws iam list-role-policies --role-name "$r" --query "PolicyNames[]" --output text 2>/dev/null || true); do
    aws iam delete-role-policy --role-name "$r" --policy-name "$pol" 2>/dev/null || true
  done
  aws iam delete-role --role-name "$r" 2>/dev/null || true
done

aws iam detach-user-policy --user-name "$CONTRACTOR_USER" --policy-arn "$CONTRACTOR_POL_ARN" 2>/dev/null || true
aws iam delete-user --user-name "$CONTRACTOR_USER" 2>/dev/null || true
aws iam delete-policy --policy-arn "$CONTRACTOR_POL_ARN" 2>/dev/null || true
aws iam delete-policy --policy-arn "$BOUNDARY_ARN" 2>/dev/null || true

echo "TEARDOWN TASK I6 COMPLETE"
