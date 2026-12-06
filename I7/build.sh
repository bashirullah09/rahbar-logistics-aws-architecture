#!/usr/bin/env bash
set -euo pipefail

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
CONTRACTOR_USER="${1:-contractor-i6}"
CONTRACTOR_POL_ARN="arn:aws:iam::${ACCOUNT_ID}:policy/bootcamp-i6-contractor-delegated-admin"

echo "=== IAM ACCESS REVIEW SNAPSHOT ==="
aws iam list-users --query 'Users[].{User:UserName,CreateDate:CreateDate,PasswordLastUsed:PasswordLastUsed}' --output table

echo "=== CONTRACTOR ACCESS KEYS & POLICIES ==="
aws iam list-access-keys --user-name "$CONTRACTOR_USER" --output table 2>/dev/null || true
aws iam list-attached-user-policies --user-name "$CONTRACTOR_USER" --output table 2>/dev/null || true

if aws iam get-user --user-name "$CONTRACTOR_USER" >/dev/null 2>&1; then
  for key_id in $(aws iam list-access-keys --user-name "$CONTRACTOR_USER" --query 'AccessKeyMetadata[].AccessKeyId' --output text); do
    aws iam update-access-key --user-name "$CONTRACTOR_USER" --access-key-id "$key_id" --status Inactive
    aws iam delete-access-key --user-name "$CONTRACTOR_USER" --access-key-id "$key_id"
  done
  aws iam delete-login-profile --user-name "$CONTRACTOR_USER" 2>/dev/null || true
  aws iam detach-user-policy --user-name "$CONTRACTOR_USER" --policy-arn "$CONTRACTOR_POL_ARN" 2>/dev/null || true
  echo "OFFBOARDED CONTRACTOR USER: $CONTRACTOR_USER"
fi

echo "=== VERIFY WORKLOAD ROLES REMAIN PRESENT ==="
aws iam list-roles --query "Roles[?starts_with(RoleName, 'workload-i6-')].{RoleName:RoleName,Arn:Arn}" --output table
