#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"

aws budgets delete-budget \
  --account-id "$ACCOUNT_ID" \
  --budget-name "bootcamp-i1-monthly-spend" 2>/dev/null || true

aws accessanalyzer delete-analyzer \
  --region "$REGION" \
  --analyzer-name "bootcamp-i1-external-access" 2>/dev/null || true

aws events remove-targets \
  --region "$REGION" \
  --rule "bootcamp-i1-root-signin-rule" \
  --ids "1" 2>/dev/null || true

aws events delete-rule \
  --region "$REGION" \
  --name "bootcamp-i1-root-signin-rule" 2>/dev/null || true

TOPIC_ARN="$(aws sns list-topics --region "$REGION" \
  --query "Topics[?ends_with(TopicArn, ':bootcamp-i1-root-signin-alert')].TopicArn | [0]" \
  --output text)"

if [[ -n "$TOPIC_ARN" && "$TOPIC_ARN" != "None" ]]; then
  aws sns delete-topic --region "$REGION" --topic-arn "$TOPIC_ARN"
fi

aws iam delete-account-password-policy 2>/dev/null || true

echo "TEARDOWN COMPLETE"
