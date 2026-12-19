#!/usr/bin/env bash
# Adds a TCP 5432 inbound rule for your current public IP only (/32). Needs the AWS CLI.
# Usage: SG_ID=sg-xxxxxxxx AWS_REGION=us-east-1 ./scripts/allow_my_ip.sh
set -euo pipefail
: "${SG_ID:?set SG_ID to the security group attached to the instance}"
: "${AWS_REGION:=us-east-1}"
MY_IP=$(curl -fsS https://checkip.amazonaws.com | tr -d '[:space:]')
echo "adding 5432/tcp from ${MY_IP}/32 to ${SG_ID}"
aws ec2 authorize-security-group-ingress --region "$AWS_REGION" --group-id "$SG_ID" \
  --protocol tcp --port 5432 --cidr "${MY_IP}/32"
