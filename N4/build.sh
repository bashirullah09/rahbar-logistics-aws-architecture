#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

VPC_ID="$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=bootcamp-n2-mumbai-dev" "Name=tag:Project,Values=bootcamp" \
  --query 'Vpcs[0].VpcId' --output text)"

create_sg() {
  local name="$1"
  local desc="$2"
  aws ec2 create-security-group \
    --region "$REGION" \
    --vpc-id "$VPC_ID" \
    --group-name "$name" \
    --description "$desc" \
    --tag-specifications "ResourceType=security-group,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=$name}]" \
    --query 'GroupId' --output text 2>/dev/null || \
  aws ec2 describe-security-groups \
    --region "$REGION" \
    --filters "Name=vpc-id,Values=$VPC_ID" "Name=group-name,Values=$name" \
    --query 'SecurityGroups[0].GroupId' --output text
}

ALB_SG="$(create_sg "bootcamp-n4-alb-sg" "ALB tier security group")"
APP_SG="$(create_sg "bootcamp-n4-app-sg" "App tier security group")"
DB_SG="$(create_sg "bootcamp-n4-db-sg" "Database tier security group")"

# ALB: allow 80 & 443 from internet; egress 8080 to APP_SG
aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$ALB_SG" --protocol tcp --port 80 --cidr 0.0.0.0/0 2>/dev/null || true
aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$ALB_SG" --protocol tcp --port 443 --cidr 0.0.0.0/0 2>/dev/null || true

# APP: allow 8080 ONLY from ALB_SG (no inbound SSH/admin ports)
aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$APP_SG" --protocol tcp --port 8080 --source-group "$ALB_SG" 2>/dev/null || true

# DB: allow 5432 ONLY from APP_SG; remove default 0.0.0.0/0 egress so DB cannot reach internet
aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$DB_SG" --protocol tcp --port 5432 --source-group "$APP_SG" 2>/dev/null || true
aws ec2 revoke-security-group-egress --region "$REGION" --group-id "$DB_SG" --protocol -1 --cidr 0.0.0.0/0 2>/dev/null || true

# Custom NACL blocking 203.0.113.0/24 explicitly
NACL_ID="$(aws ec2 create-network-acl \
  --region "$REGION" \
  --vpc-id "$VPC_ID" \
  --tag-specifications "ResourceType=network-acl,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n4-nacl}]" \
  --query 'NetworkAcl.NetworkAclId' --output text)"

aws ec2 create-network-acl-entry --region "$REGION" --network-acl-id "$NACL_ID" --rule-number 100 --protocol -1 --rule-action deny --ingress --cidr-block 203.0.113.0/24
aws ec2 create-network-acl-entry --region "$REGION" --network-acl-id "$NACL_ID" --rule-number 200 --protocol -1 --rule-action allow --ingress --cidr-block 0.0.0.0/0
aws ec2 create-network-acl-entry --region "$REGION" --network-acl-id "$NACL_ID" --rule-number 100 --protocol -1 --rule-action deny --egress --cidr-block 203.0.113.0/24
aws ec2 create-network-acl-entry --region "$REGION" --network-acl-id "$NACL_ID" --rule-number 200 --protocol -1 --rule-action allow --egress --cidr-block 0.0.0.0/0

# Associate all mumbai-dev subnets with the NACL
for assoc_id in $(aws ec2 describe-network-acls --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" --query 'NetworkAcls[].Associations[].NetworkAclAssociationId' --output text); do
  aws ec2 replace-network-acl-association --region "$REGION" --association-id "$assoc_id" --network-acl-id "$NACL_ID" >/dev/null 2>&1 || true
done

echo "CREATED ALB_SG=$ALB_SG APP_SG=$APP_SG DB_SG=$DB_SG NACL=$NACL_ID"
