#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
BUCKET_NAME="bootcamp-i3-shared-${ACCOUNT_ID}-${REGION}"

for wname in notes-api tasks-api reconcile; do
  role_name="bootcamp-i3-${wname}-role"
  profile_name="bootcamp-i3-${wname}-profile"
  aws iam remove-role-from-instance-profile --instance-profile-name "$profile_name" --role-name "$role_name" 2>/dev/null || true
  aws iam delete-instance-profile --instance-profile-name "$profile_name" 2>/dev/null || true
  aws iam delete-role-policy --role-name "$role_name" --policy-name "bootcamp-i3-${wname}-s3" 2>/dev/null || true
  aws iam delete-role --role-name "$role_name" 2>/dev/null || true
done

aws s3 rb "s3://${BUCKET_NAME}" --force 2>/dev/null || true
echo "TEARDOWN TASK I3 COMPLETE"
