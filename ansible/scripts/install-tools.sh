#!/bin/bash
set -e
sudo dnf install -y ansible-core openssh-clients git

git clone https://github.com/DevOps-Trainee-Tasks/ansible_task4.git ~/ansible