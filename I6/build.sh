#!/usr/bin/env bash
set -euo pipefail

PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"

BOUNDARY_NAME="bootcamp-i6-workload-ceiling"
CONTRACTOR_POLICY_NAME="bootcamp-i6-contractor-delegated-admin"
CONTRACTOR_USER="contractor-i6"

# 1. CTO-approved maximum permission ceiling for workload roles
cat << 'BOUNDARY_END' > /tmp/i6-boundary.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "CeilingWorkloadReadAndLogs",
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "cloudwatch:PutMetricData"
      ],
      "Resource": "*"
    },
    {
      "Sid": "CeilingScopedBucketPrefix",
      "Effect": "Allow",
      "Action": [
        "s3:ListBucket",
        "s3:GetObject",
        "s3:PutObject"
      ],
      "Resource": [
        "arn:aws:s3:::bootcamp-i3-shared-*",
        "arn:aws:s3:::bootcamp-i3-shared-*/*"
      ]
    },
    {
      "Sid": "ExplicitlyDenyIamAndEscalationInsideCeiling",
      "Effect": "Deny",
      "Action": [
        "iam:*",
        "sts:AssumeRole"
      ],
      "Resource": "*"
    }
  ]
}
BOUNDARY_END

BOUNDARY_ARN="$(aws iam create-policy \
  --policy-name "$BOUNDARY_NAME" \
  --policy-document "file:///tmp/i6-boundary.json" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" \
  --query 'Policy.Arn' --output text 2>/dev/null || echo "arn:aws:iam::${ACCOUNT_ID}:policy/${BOUNDARY_NAME}")"

# 2. Contractor delegated admin policy (cannot escalate or bypass boundary)
cat << DEL_END > /tmp/i6-contractor-policy.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowCreateAndTagWorkloadRolesWithBoundary",
      "Effect": "Allow",
      "Action": [
        "iam:CreateRole",
        "iam:GetRole",
        "iam:TagRole",
        "iam:CreateInstanceProfile",
        "iam:AddRoleToInstanceProfile",
        "iam:GetInstanceProfile"
      ],
      "Resource": [
        "arn:aws:iam::${ACCOUNT_ID}:role/workload-*",
        "arn:aws:iam::${ACCOUNT_ID}:instance-profile/workload-*"
      ],
      "Condition": {
        "StringEquals": {
          "iam:PermissionsBoundary": "${BOUNDARY_ARN}"
        }
      }
    },
    {
      "Sid": "AllowScopedInlinePolicyOnWorkloadRoles",
      "Effect": "Allow",
      "Action": [
        "iam:PutRolePolicy",
        "iam:GetRolePolicy"
      ],
      "Resource": "arn:aws:iam::${ACCOUNT_ID}:role/workload-*",
      "Condition": {
        "StringEquals": {
          "iam:PermissionsBoundary": "${BOUNDARY_ARN}"
        }
      }
    },
    {
      "Sid": "AllowPassWorkloadRoleAndAttachToInstance",
      "Effect": "Allow",
      "Action": [
        "iam:PassRole"
      ],
      "Resource": "arn:aws:iam::${ACCOUNT_ID}:role/workload-*"
    },
    {
      "Sid": "AllowEc2InstanceProfileAssociation",
      "Effect": "Allow",
      "Action": [
        "ec2:AssociateIamInstanceProfile",
        "ec2:ReplaceIamInstanceProfileAssociation",
        "ec2:DescribeIamInstanceProfileAssociations",
        "ec2:DescribeInstances"
      ],
      "Resource": "*"
    },
    {
      "Sid": "ExplicitlyBlockBoundaryTamperingAndSelfEscalation",
      "Effect": "Deny",
      "Action": [
        "iam:DeleteRolePermissionsBoundary",
        "iam:PutRolePermissionsBoundary",
        "iam:AttachUserPolicy",
        "iam:PutUserPolicy",
        "iam:AttachGroupPolicy",
        "iam:PutGroupPolicy",
        "iam:CreatePolicy",
        "iam:CreatePolicyVersion",
        "iam:SetDefaultPolicyVersion",
        "iam:CreateAccessKey",
        "iam:UpdateAssumeRolePolicy"
      ],
      "Resource": "*"
    }
  ]
}
DEL_END

CONTRACTOR_POL_ARN="$(aws iam create-policy \
  --policy-name "$CONTRACTOR_POLICY_NAME" \
  --policy-document "file:///tmp/i6-contractor-policy.json" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" \
  --query 'Policy.Arn' --output text 2>/dev/null || echo "arn:aws:iam::${ACCOUNT_ID}:policy/${CONTRACTOR_POLICY_NAME}")"

aws iam create-user \
  --user-name "$CONTRACTOR_USER" \
  --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null 2>&1 || true

aws iam attach-user-policy \
  --user-name "$CONTRACTOR_USER" \
  --policy-arn "$CONTRACTOR_POL_ARN"

rm -f /tmp/i6-*.json
echo "CREATED TASK I6 BOUNDARY=$BOUNDARY_ARN AND CONTRACTOR=$CONTRACTOR_USER"
