#!/bin/bash
set -e

key=$(mktemp)
trap 'rm -f "$key"' EXIT

aws secretsmanager get-secret-value \
  --secret-id task4/ansible-ssh-key \
  --region us-east-1 \
  --query SecretString \
  --output text > "$key"

cd /var/lib/jenkins/ansible
ANSIBLE_SSH_COMMON_ARGS='-o StrictHostKeyChecking=accept-new' ansible-playbook -i inventory.ini site.yml --private-key "$key"