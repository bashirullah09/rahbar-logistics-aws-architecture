#!/usr/bin/env bash
set -euo pipefail

PREFIX="bootcamp-i2"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"

for u in dev-test finance-test auditor-test contractor-test; do
  for grp in "${PREFIX}-developers" "${PREFIX}-finance" "${PREFIX}-auditors" "${PREFIX}-devops-contractor"; do
    aws iam remove-user-from-group --group-name "$grp" --user-name "$u" 2>/dev/null || true
  done
  aws iam delete-user --user-name "$u" 2>/dev/null || true
done

for grp in "${PREFIX}-developers" "${PREFIX}-finance" "${PREFIX}-auditors" "${PREFIX}-devops-contractor"; do
  for pol in $(aws iam list-attached-group-policies --group-name "$grp" --query 'AttachedPolicies[].PolicyArn' --output text 2>/dev/null || true); do
    aws iam detach-group-policy --group-name "$grp" --policy-arn "$pol" 2>/dev/null || true
  done
  aws iam delete-group --group-name "$grp" 2>/dev/null || true
done

for pname in "${PREFIX}-mfa-guard" "${PREFIX}-developers-policy" "${PREFIX}-finance-policy" "${PREFIX}-auditors-policy" "${PREFIX}-contractor-policy"; do
  parn="arn:aws:iam::${ACCOUNT_ID}:policy/${pname}"
  aws iam delete-policy --policy-arn "$parn" 2>/dev/null || true
done

echo "TEARDOWN TASK I2 COMPLETE"
