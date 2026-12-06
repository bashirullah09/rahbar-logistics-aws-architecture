#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
GUARDRAIL_NAME="bootcamp-n6-prevent-public-exposure"
TEST_USER="n6-guardrail-test"

aws s3control put-public-access-block \
  --account-id "$ACCOUNT_ID" \
  --public-access-block-configuration \
    "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

cat << 'POL' > /tmp/n6-guardrail.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyPublicDbInstance",
      "Effect": "Deny",
      "Action": [
        "rds:CreateDBInstance",
        "rds:ModifyDBInstance"
      ],
      "Resource": "*",
      "Condition": {
        "Bool": {
          "rds:PubliclyAccessible": "true"
        }
      }
    },
    {
      "Sid": "DenyPublicPostgresIngress",
      "Effect": "Deny",
      "Action": "ec2:AuthorizeSecurityGroupIngress",
      "Resource": "*",
      "Condition": {
        "NumericEquals": {
          "ec2:FromPort": "5432"
        },
        "IpAddress": {
          "ec2:SourceIp": "0.0.0.0/0"
        }
      }
    },
    {
      "Sid": "DenyDisablingS3PublicAccessBlock",
      "Effect": "Deny",
      "Action": "s3:PutBucketPublicAccessBlock",
      "Resource": "*",
      "Condition": {
        "StringNotEquals": {
          "s3:PublicAccessBlockConfiguration.BlockPublicAcls": "true"
        }
      }
    }
  ]
}
POL

POL_ARN="$(aws iam create-policy \
  --policy-name "$GUARDRAIL_NAME" \
  --policy-document "file:///tmp/n6-guardrail.json" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" \
  --query 'Policy.Arn' --output text 2>/dev/null || echo "arn:aws:iam::${ACCOUNT_ID}:policy/${GUARDRAIL_NAME}")"

aws iam create-user \
  --user-name "$TEST_USER" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null 2>&1 || true

aws iam attach-user-policy \
  --user-name "$TEST_USER" \
  --policy-arn "$POL_ARN" >/dev/null 2>&1 || true

rm -f /tmp/n6-guardrail.json

echo "=== S3 ACCOUNT PUBLIC ACCESS BLOCK ==="
aws s3control get-public-access-block --account-id "$ACCOUNT_ID" \
  --query 'PublicAccessBlockConfiguration' | cat

echo "=== SG EXPOSURE CHECK (0.0.0.0/0 ON 22 OR 5432) ==="
aws ec2 describe-security-groups \
  --region "$REGION" \
  --query 'SecurityGroups[?IpPermissions[?FromPort==`5432` || FromPort==`22`]].{GroupId:GroupId,Name:GroupName,Perms:IpPermissions}' | cat

echo "=== POLICY GUARDRAIL SIMULATION (PUBLIC DB) ==="
aws iam simulate-principal-policy \
  --policy-source-arn "arn:aws:iam::${ACCOUNT_ID}:user/${TEST_USER}" \
  --action-names "rds:CreateDBInstance" \
  --context-entries '[{"ContextKeyName":"rds:PubliclyAccessible","ContextKeyValues":["true"],"ContextKeyType":"boolean"}]' \
  --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' | cat
