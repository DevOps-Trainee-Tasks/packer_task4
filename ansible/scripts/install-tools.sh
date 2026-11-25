#!/bin/bash
set -e

sudo dnf install -y ansible-core git
git clone https://github.com/DevOps-Trainee-Tasks/ansible_task4.git ~/ansible