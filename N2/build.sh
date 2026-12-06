#!/usr/bin/env bash
set -euo pipefail

REGION="ap-south-1"
PROJECT="bootcamp"
OWNER="${OWNER:-bashir}"
ENV="lab"

TAG_SPEC="ResourceType=vpc,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n2-mumbai-dev}]"

VPC_ID="$(aws ec2 create-vpc \
  --region "$REGION" \
  --cidr-block "10.10.0.0/16" \
  --tag-specifications "$TAG_SPEC" \
  --query 'Vpc.VpcId' --output text)"

aws ec2 modify-vpc-attribute --region "$REGION" --vpc-id "$VPC_ID" --enable-dns-support "{\"Value\":true}"
aws ec2 modify-vpc-attribute --region "$REGION" --vpc-id "$VPC_ID" --enable-dns-hostnames "{\"Value\":true}"

IGW_ID="$(aws ec2 create-internet-gateway \
  --region "$REGION" \
  --tag-specifications "ResourceType=internet-gateway,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=bootcamp-n2-igw}]" \
  --query 'InternetGateway.InternetGatewayId' --output text)"

aws ec2 attach-internet-gateway --region "$REGION" --internet-gateway-id "$IGW_ID" --vpc-id "$VPC_ID"

create_rt() {
  local name="$1"
  aws ec2 create-route-table \
    --region "$REGION" \
    --vpc-id "$VPC_ID" \
    --tag-specifications "ResourceType=route-table,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=$name}]" \
    --query 'RouteTable.RouteTableId' --output text
}

PUB_RT="$(create_rt "bootcamp-n2-public-rt")"
APP_RT="$(create_rt "bootcamp-n2-app-rt")"
DB_RT="$(create_rt "bootcamp-n2-db-rt")"

aws ec2 create-route --region "$REGION" --route-table-id "$PUB_RT" --destination-cidr-block "0.0.0.0/0" --gateway-id "$IGW_ID" >/dev/null

create_sub() {
  local name="$1"
  local az="$2"
  local cidr="$3"
  local rt_id="$4"
  local pub_ip="$5"

  local sub_id
  sub_id="$(aws ec2 create-subnet \
    --region "$REGION" \
    --vpc-id "$VPC_ID" \
    --availability-zone "$az" \
    --cidr-block "$cidr" \
    --tag-specifications "ResourceType=subnet,Tags=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER},{Key=Env,Value=$ENV},{Key=Name,Value=$name}]" \
    --query 'Subnet.SubnetId' --output text)"

  aws ec2 modify-subnet-attribute --region "$REGION" --subnet-id "$sub_id" --map-public-ip-on-launch "{\"Value\":$pub_ip}"
  aws ec2 associate-route-table --region "$REGION" --subnet-id "$sub_id" --route-table-id "$rt_id" >/dev/null
  echo "$name=$sub_id"
}

create_sub "bootcamp-n2-public-1a" "ap-south-1a" "10.10.0.0/24"  "$PUB_RT" "true"
create_sub "bootcamp-n2-app-1a"    "ap-south-1a" "10.10.16.0/20" "$APP_RT" "false"
create_sub "bootcamp-n2-db-1a"     "ap-south-1a" "10.10.8.0/24"  "$DB_RT"  "false"

create_sub "bootcamp-n2-public-1b" "ap-south-1b" "10.10.32.0/24" "$PUB_RT" "true"
create_sub "bootcamp-n2-app-1b"    "ap-south-1b" "10.10.48.0/20" "$APP_RT" "false"
create_sub "bootcamp-n2-db-1b"     "ap-south-1b" "10.10.40.0/24" "$DB_RT"  "false"

create_sub "bootcamp-n2-public-1c" "ap-south-1c" "10.10.64.0/24" "$PUB_RT" "true"
create_sub "bootcamp-n2-app-1c"    "ap-south-1c" "10.10.80.0/20" "$APP_RT" "false"
create_sub "bootcamp-n2-db-1c"     "ap-south-1c" "10.10.72.0/24" "$DB_RT"  "false"

echo "CREATED VPC=$VPC_ID IGW=$IGW_ID PUB_RT=$PUB_RT APP_RT=$APP_RT DB_RT=$DB_RT"
