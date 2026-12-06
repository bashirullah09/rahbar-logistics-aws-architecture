#!/usr/bin/env bash
set -euo pipefail

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
POLICY_ARN="arn:aws:iam::${ACCOUNT_ID}:policy/bootcamp-i5-squad-self-service"

for u in dev-tracking-1 dev-tracking-2 dev-pickups-1 dev-pickups-2 dev-tracking-3; do
  aws iam detach-user-policy --user-name "$u" --policy-arn "$POLICY_ARN" 2>/dev/null || true
  aws iam delete-user --user-name "$u" 2>/dev/null || true
done

aws iam delete-policy --policy-arn "$POLICY_ARN" 2>/dev/null || true
echo "TEARDOWN TASK I5 COMPLETE"
