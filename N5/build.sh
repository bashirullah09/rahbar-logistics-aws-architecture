#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"

ROLE_NAME="bootcamp-n5-ssm-instance-role"
PROFILE_NAME="bootcamp-n5-ssm-instance-profile"
ADMIN_POLICY_NAME="bootcamp-n5-ssm-named-admin"
TEST_USER="n5-debug-dev"

cat << 'TRUST' > /tmp/n5-trust.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "Service": "ec2.amazonaws.com" },
      "Action": "sts:AssumeRole"
    }
  ]
}
TRUST

aws iam create-role \
  --role-name "$ROLE_NAME" \
  --assume-role-policy-document "file:///tmp/n5-trust.json" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null 2>&1 || true

aws iam attach-role-policy \
  --role-name "$ROLE_NAME" \
  --policy-arn "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" >/dev/null 2>&1 || true

aws iam create-instance-profile \
  --instance-profile-name "$PROFILE_NAME" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null 2>&1 || true

aws iam add-role-to-instance-profile \
  --instance-profile-name "$PROFILE_NAME" \
  --role-name "$ROLE_NAME" >/dev/null 2>&1 || true

cat << POL_END > /tmp/n5-admin-pol.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowScopedSsmSessionAndPortForward",
      "Effect": "Allow",
      "Action": [
        "ssm:StartSession",
        "ssm:TerminateSession",
        "ssm:DescribeSessions",
        "ec2:DescribeInstances"
      ],
      "Resource": "*"
    }
  ]
}
POL_END

POL_ARN="$(aws iam create-policy \
  --policy-name "$ADMIN_POLICY_NAME" \
  --policy-document "file:///tmp/n5-admin-pol.json" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" \
  --query 'Policy.Arn' --output text 2>/dev/null || echo "arn:aws:iam::${ACCOUNT_ID}:policy/${ADMIN_POLICY_NAME}")"

aws iam create-user \
  --user-name "$TEST_USER" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null 2>&1 || true

aws iam attach-user-policy \
  --user-name "$TEST_USER" \
  --policy-arn "$POL_ARN" >/dev/null 2>&1 || true

rm -f /tmp/n5-*.json
echo "CREATED ROLE=$ROLE_NAME PROFILE=$PROFILE_NAME USER=$TEST_USER POLICY=$POL_ARN"
