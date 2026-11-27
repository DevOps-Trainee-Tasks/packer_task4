import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.tasks.Shell
import hudson.util.Secret
import hudson.security.HudsonPrivateSecurityRealm
import hudson.security.FullControlOnceLoggedInAuthorizationStrategy
import groovy.json.JsonSlurper
import groovy.json.JsonOutput
import com.cloudbees.plugins.credentials.CredentialsScope
import com.cloudbees.plugins.credentials.SecretBytes
import com.cloudbees.plugins.credentials.SystemCredentialsProvider
import com.cloudbees.plugins.credentials.domains.Domain
import org.jenkinsci.plugins.plaincredentials.impl.FileCredentialsImpl
import org.jenkinsci.plugins.plaincredentials.impl.StringCredentialsImpl
import org.jenkinsci.plugins.credentialsbinding.impl.FileBinding
import org.jenkinsci.plugins.credentialsbinding.impl.StringBinding
import org.jenkinsci.plugins.credentialsbinding.impl.SecretBuildWrapper

def jenkins = Jenkins.get()

def realm = jenkins.securityRealm instanceof HudsonPrivateSecurityRealm
    ? jenkins.securityRealm
    : new HudsonPrivateSecurityRealm(false, false, null)

def authorization = new FullControlOnceLoggedInAuthorizationStrategy()
authorization.setAllowAnonymousRead(false)

jenkins.setSecurityRealm(realm)
jenkins.setAuthorizationStrategy(authorization)
jenkins.save()

def readSecret = { name ->
    for (int attempt = 0; attempt < 30; attempt++) {
        def command = new ProcessBuilder(
            'aws', 'secretsmanager', 'get-secret-value',
            '--secret-id', name,
            '--region', 'us-east-1',
            '--query', 'SecretString',
            '--output', 'text',
            '--cli-connect-timeout', '5',
            '--cli-read-timeout', '5'
        )

        command.environment().put('AWS_MAX_ATTEMPTS', '1')
        def process = command.start()
        def value = process.inputStream.getText('UTF-8').trim()

        if (process.waitFor() == 0 && value) {
            return value
        }

        Thread.sleep(10000)
    }

    throw new IllegalStateException("Cannot read AWS secret: ${name}")
}

def oauthSecrets = new JsonSlurper().parseText(readSecret('task4/oauth2'))
def adminPassword = oauthSecrets.remove('jenkins-admin-password')

if (!adminPassword) {
    throw new IllegalStateException('Missing jenkins-admin-password in task4/oauth2')
}

if (!realm.getAllUsers().any { it.id == 'admin' }) {
    realm.createAccount('admin', adminPassword)
}

def domain = Domain.global()
def store = SystemCredentialsProvider.getInstance().getStore()

def key = new FileCredentialsImpl(
    CredentialsScope.GLOBAL,
    'task4-ansible-ssh-key',
    '',
    'task4-ansible-ssh.pem',
    SecretBytes.fromRawBytes(readSecret('task4/ansible-ssh-key').getBytes('UTF-8'))
)

def oauth = new StringCredentialsImpl(
    CredentialsScope.GLOBAL,
    'task4-oauth2',
    '',
    Secret.fromString(JsonOutput.toJson(oauthSecrets))
)

[key, oauth].each { credential ->
    def existing = store.getCredentials(domain).find { it.id == credential.id }

    if (existing) {
        store.updateCredentials(domain, existing, credential)
    } else {
        store.addCredentials(domain, credential)
    }
}

def job = jenkins.getItem('task4-deploy')

if (job == null) {
    job = jenkins.createProject(FreeStyleProject.class, 'task4-deploy')
    job.buildersList.add(new Shell('/usr/local/bin/task4-deploy'))
}

if (!job.buildWrappersList.any { it instanceof SecretBuildWrapper }) {
    job.buildWrappersList.add(new SecretBuildWrapper([
        new FileBinding('ANSIBLE_SSH_KEY', 'task4-ansible-ssh-key'),
        new StringBinding('OAUTH2_SECRETS', 'task4-oauth2')
    ]))
}

job.save()