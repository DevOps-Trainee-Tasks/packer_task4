#!/bin/bash
set -e

dnf install -y fontconfig java-21-amazon-corretto
curl -fsSL https://pkg.jenkins.io/rpm-stable/jenkins.repo -o /etc/yum.repos.d/jenkins.repo
rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key
dnf install -y jenkins

curl -fsSL https://github.com/jenkinsci/plugin-installation-manager-tool/releases/download/2.16.0/jenkins-plugin-manager-2.16.0.jar -o /tmp/jenkins-plugin-manager.jar
java -jar /tmp/jenkins-plugin-manager.jar \
  --war /usr/share/java/jenkins.war \
  --plugin-download-directory /var/lib/jenkins/plugins \
  --plugins credentials-binding
chown -R jenkins:jenkins /var/lib/jenkins/plugins

mkdir -p /etc/systemd/system/jenkins.service.d
cat > /etc/systemd/system/jenkins.service.d/listen.conf <<'EOF'
[Service]
Environment="JENKINS_LISTEN_ADDRESS=127.0.0.1"
EOF

mkdir -p /var/lib/jenkins/ansible /var/lib/jenkins/init.groovy.d
cp -a /home/ec2-user/ansible/. /var/lib/jenkins/ansible/
chown -R jenkins:jenkins /var/lib/jenkins/ansible

mv /tmp/task4-deploy.sh /usr/local/bin/task4-deploy
chmod 755 /usr/local/bin/task4-deploy

mv /tmp/task4.groovy /var/lib/jenkins/init.groovy.d/task4.groovy
chmod 644 /var/lib/jenkins/init.groovy.d/task4.groovy

systemctl daemon-reload
systemctl enable jenkins