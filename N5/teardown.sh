#!/usr/bin/env bash
set -euo pipefail

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
ROLE_NAME="bootcamp-n5-ssm-instance-role"
PROFILE_NAME="bootcamp-n5-ssm-instance-profile"
ADMIN_POLICY_NAME="bootcamp-n5-ssm-named-admin"
POL_ARN="arn:aws:iam::${ACCOUNT_ID}:policy/${ADMIN_POLICY_NAME}"
TEST_USER="n5-debug-dev"

aws iam detach-user-policy --user-name "$TEST_USER" --policy-arn "$POL_ARN" 2>/dev/null || true
aws iam delete-user --user-name "$TEST_USER" 2>/dev/null || true
aws iam delete-policy --policy-arn "$POL_ARN" 2>/dev/null || true

aws iam remove-role-from-instance-profile --instance-profile-name "$PROFILE_NAME" --role-name "$ROLE_NAME" 2>/dev/null || true
aws iam delete-instance-profile --instance-profile-name "$PROFILE_NAME" 2>/dev/null || true
aws iam detach-role-policy --role-name "$ROLE_NAME" --policy-arn "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" 2>/dev/null || true
aws iam delete-role --role-name "$ROLE_NAME" 2>/dev/null || true

echo "TEARDOWN TASK N5 COMPLETE"
