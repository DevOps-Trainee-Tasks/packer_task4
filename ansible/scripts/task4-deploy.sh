#!/bin/bash
set -e

cd /var/lib/jenkins/ansible

ANSIBLE_SSH_COMMON_ARGS='-o StrictHostKeyChecking=accept-new' \
  ansible-playbook -i inventory.ini site.yml --private-key "$ANSIBLE_SSH_KEY"