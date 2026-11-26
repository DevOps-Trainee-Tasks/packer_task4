#!/bin/bash
set -eo pipefail

dnf install -y nginx curl-minimal tar gzip docker
systemctl enable --now docker

cp -a /tmp/site/. /usr/share/nginx/html/
chmod -R a+rX /usr/share/nginx/html/

curl -fsSL https://github.com/oauth2-proxy/oauth2-proxy/releases/download/v7.15.6/oauth2-proxy-v7.15.6.linux-amd64.tar.gz | tar -xz -C /opt

docker pull quay.io/keycloak/keycloak:26.8.2
install -d -o 1000 -g 0 -m 700 /var/lib/keycloak