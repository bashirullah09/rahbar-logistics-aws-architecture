#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
BUCKET_NAME="bootcamp-i3-shared-${ACCOUNT_ID}-${REGION}"

aws s3api create-bucket \
  --region "$REGION" \
  --bucket "$BUCKET_NAME" \
  --create-bucket-configuration "LocationConstraint=$REGION" >/dev/null 2>&1 || true

aws s3api put-bucket-tagging \
  --region "$REGION" \
  --bucket "$BUCKET_NAME" \
  --tagging "TagSet=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV}]"

cat << 'TRUST' > /tmp/i3-trust.json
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

validate_policy_doc() {
  local doc_path="$1"
  python3 - "$doc_path" << 'PY'
import json, sys
with open(sys.argv[1]) as f:
    data = json.load(f)
assert "Statement" in data and len(data["Statement"]) > 0, "Missing statements"
for st in data["Statement"]:
    if st.get("Effect") == "Allow":
        actions = st.get("Action", [])
        if isinstance(actions, str):
            actions = [actions]
        assert "*" not in actions, "Wildcard action not allowed"
        res = st.get("Resource", [])
        if isinstance(res, str):
            res = [res]
        assert "*" not in res, "Wildcard resource not allowed"
print("POLICY_VALIDATED:", sys.argv[1])
PY
}

setup_workload() {
  local wname="$1"
  local policy_file="$2"
  local role_name="bootcamp-i3-${wname}-role"
  local profile_name="bootcamp-i3-${wname}-profile"

  validate_policy_doc "$policy_file"

  aws iam create-role \
    --role-name "$role_name" \
    --assume-role-policy-document "file:///tmp/i3-trust.json" \
    --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null 2>&1 || true

  aws iam put-role-policy \
    --role-name "$role_name" \
    --policy-name "bootcamp-i3-${wname}-s3" \
    --policy-document "file://$policy_file"

  aws iam create-instance-profile \
    --instance-profile-name "$profile_name" \
    --tags "Key=Project,Value=$PROJECT" "Key=Owner,Value=$OWNER" "Key=Env,Value=$ENV" >/dev/null 2>&1 || true

  aws iam add-role-to-instance-profile \
    --instance-profile-name "$profile_name" \
    --role-name "$role_name" >/dev/null 2>&1 || true
}

cat << JSON_END > /tmp/i3-pol-notes.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:ListBucket"],
      "Resource": "arn:aws:s3:::${BUCKET_NAME}",
      "Condition": {"StringLike": {"s3:prefix": ["photos/", "photos/*"]}}
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "arn:aws:s3:::${BUCKET_NAME}/photos/*"
    }
  ]
}
JSON_END

cat << JSON_END > /tmp/i3-pol-tasks.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:ListBucket"],
      "Resource": "arn:aws:s3:::${BUCKET_NAME}",
      "Condition": {"StringLike": {"s3:prefix": ["pod/", "pod/*"]}}
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "arn:aws:s3:::${BUCKET_NAME}/pod/*"
    }
  ]
}
JSON_END

cat << JSON_END > /tmp/i3-pol-reconcile.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:ListBucket"],
      "Resource": "arn:aws:s3:::${BUCKET_NAME}",
      "Condition": {"StringLike": {"s3:prefix": ["photos/", "photos/*", "pod/", "pod/*", "reports/", "reports/*"]}}
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject"],
      "Resource": [
        "arn:aws:s3:::${BUCKET_NAME}/photos/*",
        "arn:aws:s3:::${BUCKET_NAME}/pod/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": ["s3:PutObject"],
      "Resource": "arn:aws:s3:::${BUCKET_NAME}/reports/*"
    }
  ]
}
JSON_END

setup_workload "notes-api" "/tmp/i3-pol-notes.json"
setup_workload "tasks-api" "/tmp/i3-pol-tasks.json"
setup_workload "reconcile" "/tmp/i3-pol-reconcile.json"

rm -f /tmp/i3-*.json
echo "CREATED TASK I3 BUCKET=$BUCKET_NAME AND WORKLOAD ROLES"
