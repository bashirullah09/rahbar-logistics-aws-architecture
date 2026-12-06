#!/usr/bin/env bash
set -euo pipefail

PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
PREFIX="bootcamp-i2"

for grp in "${PREFIX}-developers" "${PREFIX}-finance" "${PREFIX}-auditors" "${PREFIX}-devops-contractor"; do
  aws iam create-group --group-name "$grp" >/dev/null 2>&1 || true
done

# 1. Require MFA for group actions
cat << 'POLICY' > /tmp/i2-mfa-guard.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyWithoutMFA",
      "Effect": "Deny",
      "Action": "*",
      "Resource": "*",
      "Condition": {
        "BoolIfExists": {
          "aws:MultiFactorAuthAge": "false"
        },
        "Null": {
          "aws:MultiFactorAuthAge": "true"
        }
      }
    }
  ]
}
POLICY

# 2. Developers: read/write in dev/staging, read-only on Env=prod (cannot stop/terminate/modify prod)
cat << 'POLICY' > /tmp/i2-developers.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowReadAndDescribe",
      "Effect": "Allow",
      "Action": [
        "ec2:Describe*",
        "s3:ListAllMyBuckets",
        "s3:ListBucket",
        "logs:Describe*",
        "logs:Get*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "AllowNonProdEC2Changes",
      "Effect": "Allow",
      "Action": [
        "ec2:RunInstances",
        "ec2:StartInstances",
        "ec2:StopInstances",
        "ec2:CreateTags"
      ],
      "Resource": "arn:aws:ec2:ap-south-1:*:instance/*",
      "Condition": {
        "StringNotEquals": {
          "aws:ResourceTag/Env": "prod"
        }
      }
    },
    {
      "Sid": "DenyProdMutations",
      "Effect": "Deny",
      "Action": [
        "ec2:StopInstances",
        "ec2:TerminateInstances",
        "ec2:RebootInstances",
        "ec2:ModifyInstanceAttribute"
      ],
      "Resource": "*",
      "Condition": {
        "StringEquals": {
          "aws:ResourceTag/Env": "prod"
        }
      }
    }
  ]
}
POLICY

# 3. Finance manager: billing and budgets only; cannot list EC2 instances
cat << 'POLICY' > /tmp/i2-finance.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowBillingAndBudgets",
      "Effect": "Allow",
      "Action": [
        "aws-portal:ViewBilling",
        "aws-portal:ViewUsage",
        "budgets:ViewBudget",
        "budgets:ModifyBudget",
        "ce:Get*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "DenyEC2Instances",
      "Effect": "Deny",
      "Action": [
        "ec2:DescribeInstances"
      ],
      "Resource": "*"
    }
  ]
}
POLICY

# 4. External auditors: read configurations/list buckets, but cannot download S3 objects
cat << 'POLICY' > /tmp/i2-auditors.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowConfigAndBucketList",
      "Effect": "Allow",
      "Action": [
        "ec2:Describe*",
        "iam:Get*",
        "iam:List*",
        "s3:ListAllMyBuckets",
        "s3:GetBucketLocation",
        "s3:GetBucketPolicy"
      ],
      "Resource": "*"
    },
    {
      "Sid": "DenyS3ObjectRead",
      "Effect": "Deny",
      "Action": [
        "s3:GetObject",
        "s3:GetObjectVersion"
      ],
      "Resource": "*"
    }
  ]
}
POLICY

# 5. DevOps contractor: scoped lab infrastructure management
cat << 'POLICY' > /tmp/i2-contractor.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowLabInfra",
      "Effect": "Allow",
      "Action": [
        "ec2:Describe*",
        "ec2:RunInstances",
        "ec2:StartInstances",
        "ec2:StopInstances",
        "ec2:CreateTags"
      ],
      "Resource": "*"
    }
  ]
}
POLICY

put_and_attach() {
  local name="$1"
  local file="$2"
  local group="$3"
  local arn
  arn="$(aws iam create-policy \
    --policy-name "$name" \
    --policy-document "file://$file" \
    --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" \
    --query 'Policy.Arn' --output text 2>/dev/null || aws iam list-policies --scope Local --query "Policies[?PolicyName=='$name'].Arn | [0]" --output text)"
  aws iam attach-group-policy --group-name "$group" --policy-arn "$arn" >/dev/null
}

put_and_attach "${PREFIX}-mfa-guard" /tmp/i2-mfa-guard.json "${PREFIX}-developers"
put_and_attach "${PREFIX}-mfa-guard" /tmp/i2-mfa-guard.json "${PREFIX}-finance"
put_and_attach "${PREFIX}-mfa-guard" /tmp/i2-mfa-guard.json "${PREFIX}-auditors"
put_and_attach "${PREFIX}-mfa-guard" /tmp/i2-mfa-guard.json "${PREFIX}-devops-contractor"

put_and_attach "${PREFIX}-developers-policy" /tmp/i2-developers.json "${PREFIX}-developers"
put_and_attach "${PREFIX}-finance-policy" /tmp/i2-finance.json "${PREFIX}-finance"
put_and_attach "${PREFIX}-auditors-policy" /tmp/i2-auditors.json "${PREFIX}-auditors"
put_and_attach "${PREFIX}-contractor-policy" /tmp/i2-contractor.json "${PREFIX}-devops-contractor"

# Create sample test users in groups (no direct user policies attached)
for u in dev-test finance-test auditor-test contractor-test; do
  aws iam create-user --user-name "$u" \
    --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null 2>&1 || true
done

aws iam add-user-to-group --group-name "${PREFIX}-developers" --user-name dev-test
aws iam add-user-to-group --group-name "${PREFIX}-finance" --user-name finance-test
aws iam add-user-to-group --group-name "${PREFIX}-auditors" --user-name auditor-test
aws iam add-user-to-group --group-name "${PREFIX}-devops-contractor" --user-name contractor-test

rm -f /tmp/i2-*.json
echo "CREATED TASK I2 GROUPS, POLICIES, AND TEST USERS"
