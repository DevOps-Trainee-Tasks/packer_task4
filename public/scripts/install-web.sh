#!/bin/bash
set -eo pipefail
dnf install -y nginx curl-minimal tar gzip
cp -a /tmp/site/. /usr/share/nginx/html/
chmod -R a+rX /usr/share/nginx/html
rm -rf /tmp/site

curl -fsSL https://github.com/oauth2-proxy/oauth2-proxy/releases/download/v7.15.6/oauth2-proxy-v7.15.6.linux-amd64.tar.gz | tar -xz -C /opt