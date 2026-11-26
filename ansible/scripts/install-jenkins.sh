#!/bin/bash
set -e

dnf install -y fontconfig java-21-amazon-corretto
curl -fsSL https://pkg.jenkins.io/rpm-stable/jenkins.repo -o /etc/yum.repos.d/jenkins.repo
rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key
dnf install -y jenkins

mkdir -p /etc/systemd/system/jenkins.service.d
cat > /etc/systemd/system/jenkins.service.d/listen.conf <<'EOF'
[Service]
Environment="JENKINS_LISTEN_ADDRESS=127.0.0.1"
EOF

mkdir -p /var/lib/jenkins/ansible /var/lib/jenkins/init.groovy.d
cp -a /home/ec2-user/ansible/. /var/lib/jenkins/ansible/
chown -R jenkins:jenkins /var/lib/jenkins/ansible

cat > /usr/local/bin/task4-deploy <<'EOF'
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
EOF
chmod 755 /usr/local/bin/task4-deploy

cat > /var/lib/jenkins/init.groovy.d/task4.groovy <<'EOF'
import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.tasks.Shell

def jenkins = Jenkins.get()
if (jenkins.getItem('task4-deploy') == null) {
    def job = jenkins.createProject(FreeStyleProject.class, 'task4-deploy')
    job.buildersList.add(new Shell('/usr/local/bin/task4-deploy'))
    job.save()
}
EOF
chmod 644 /var/lib/jenkins/init.groovy.d/task4.groovy

systemctl daemon-reload
systemctl enable --now jenkins