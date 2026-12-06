#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
ALERT_EMAIL="${1:-}"

if [[ -z "$ALERT_EMAIL" ]]; then
  echo "Usage: $0 <finance-or-admin-email@example.com>" >&2
  exit 1
fi

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"

aws iam update-account-password-policy \
  --minimum-password-length 14 \
  --require-symbols \
  --require-numbers \
  --require-uppercase-characters \
  --require-lowercase-characters \
  --allow-users-to-change-password \
  --no-hard-expiry

TOPIC_ARN="$(aws sns create-topic \
  --region "$REGION" \
  --name "bootcamp-i1-root-signin-alert" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" \
  --query TopicArn --output text)"

aws sns subscribe \
  --region "$REGION" \
  --topic-arn "$TOPIC_ARN" \
  --protocol email \
  --notification-endpoint "$ALERT_EMAIL" >/dev/null

aws events put-rule \
  --region "$REGION" \
  --name "bootcamp-i1-root-signin-rule" \
  --event-pattern '{"source":["aws.signin"],"detail-type":["AWS Console Sign In via CloudTrail"],"detail":{"userIdentity":{"type":["Root"]}}}' \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null

aws events put-targets \
  --region "$REGION" \
  --rule "bootcamp-i1-root-signin-rule" \
  --targets "Id=1,Arn=$TOPIC_ARN" >/dev/null

ANALYZER_ARN="$(aws accessanalyzer list-analyzers \
  --region "$REGION" \
  --query "analyzers[?name=='bootcamp-i1-external-access'].arn | [0]" \
  --output text)"

if [[ -z "$ANALYZER_ARN" || "$ANALYZER_ARN" == "None" ]]; then
  ANALYZER_ARN="$(aws accessanalyzer create-analyzer \
    --region "$REGION" \
    --analyzer-name "bootcamp-i1-external-access" \
    --type ACCOUNT \
    --tags "Project=$PROJECT,Owner=$OWNER,Env=$ENV" \
    --query arn --output text)"
fi

if ! aws budgets describe-budget \
  --account-id "$ACCOUNT_ID" \
  --budget-name "bootcamp-i1-monthly-spend" >/dev/null 2>&1; then
  aws budgets create-budget \
    --account-id "$ACCOUNT_ID" \
    --budget '{
      "BudgetName": "bootcamp-i1-monthly-spend",
      "BudgetLimit": {"Amount": "10", "Unit": "USD"},
      "TimeUnit": "MONTHLY",
      "BudgetType": "COST"
    }' \
    --notifications-with-subscribers "[{
      \"Notification\": {
        \"NotificationType\": \"ACTUAL\",
        \"ComparisonOperator\": \"GREATER_THAN\",
        \"Threshold\": 80,
        \"ThresholdPercentage\": 80
      },
      \"Subscribers\": [{
        \"SubscriptionType\": \"EMAIL\",
        \"Address\": \"$ALERT_EMAIL\"
      }]
    }]" \
    --resource-tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null
fi

echo "CREATED: ACCOUNT=$ACCOUNT_ID TOPIC_ARN=$TOPIC_ARN ANALYZER_ARN=$ANALYZER_ARN"
