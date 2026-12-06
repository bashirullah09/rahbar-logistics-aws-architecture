#!/usr/bin/env bash
set -euo pipefail

PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
POLICY_NAME="bootcamp-i5-squad-self-service"

cat << 'POL_END' > /tmp/i5-squad-policy.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowDescribeAllInstances",
      "Effect": "Allow",
      "Action": [
        "ec2:DescribeInstances",
        "ec2:DescribeTags"
      ],
      "Resource": "*"
    },
    {
      "Sid": "AllowSquadInstanceLifecycle",
      "Effect": "Allow",
      "Action": [
        "ec2:StartInstances",
        "ec2:StopInstances",
        "ec2:TerminateInstances"
      ],
      "Resource": "arn:aws:ec2:ap-south-1:*:instance/*",
      "Condition": {
        "StringEquals": {
          "aws:ResourceTag/Squad": "${aws:PrincipalTag/Squad}"
        }
      }
    },
    {
      "Sid": "AllowTaggingOwnNewInstancesOnly",
      "Effect": "Allow",
      "Action": [
        "ec2:CreateTags"
      ],
      "Resource": "arn:aws:ec2:ap-south-1:*:instance/*",
      "Condition": {
        "StringEquals": {
          "aws:RequestTag/Squad": "${aws:PrincipalTag/Squad}",
          "ec2:CreateAction": "RunInstances"
        }
      }
    },
    {
      "Sid": "DenySquadTagTampering",
      "Effect": "Deny",
      "Action": [
        "ec2:CreateTags",
        "ec2:DeleteTags"
      ],
      "Resource": "arn:aws:ec2:ap-south-1:*:instance/*",
      "Condition": {
        "StringNotEquals": {
          "aws:ResourceTag/Squad": "${aws:PrincipalTag/Squad}"
        }
      }
    }
  ]
}
POL_END

POLICY_ARN="$(aws iam create-policy \
  --policy-name "$POLICY_NAME" \
  --policy-document "file:///tmp/i5-squad-policy.json" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" \
  --query 'Policy.Arn' --output text 2>/dev/null || echo "arn:aws:iam::${ACCOUNT_ID}:policy/${POLICY_NAME}")"

create_squad_dev() {
  local uname="$1"
  local squad="$2"
  aws iam create-user \
    --user-name "$uname" \
    --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" "Key=Squad,Value=$squad" >/dev/null 2>&1 || true
  aws iam tag-user \
    --user-name "$uname" \
    --tags "Key=Squad,Value=$squad"
  aws iam attach-user-policy \
    --user-name "$uname" \
    --policy-arn "$POLICY_ARN"
}

create_squad_dev "dev-tracking-1" "Tracking"
create_squad_dev "dev-tracking-2" "Tracking"
create_squad_dev "dev-pickups-1" "Pickups"
create_squad_dev "dev-pickups-2" "Pickups"

rm -f /tmp/i5-squad-policy.json
echo "CREATED TASK I5 SHARED POLICY AND 4 SQUAD DEVELOPERS"
