import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.tasks.Shell
import hudson.util.Secret
import com.cloudbees.plugins.credentials.CredentialsScope
import com.cloudbees.plugins.credentials.SecretBytes
import com.cloudbees.plugins.credentials.SystemCredentialsProvider
import com.cloudbees.plugins.credentials.domains.Domain
import org.jenkinsci.plugins.plaincredentials.impl.FileCredentialsImpl
import org.jenkinsci.plugins.plaincredentials.impl.StringCredentialsImpl
import org.jenkinsci.plugins.credentialsbinding.impl.FileBinding
import org.jenkinsci.plugins.credentialsbinding.impl.StringBinding
import org.jenkinsci.plugins.credentialsbinding.impl.SecretBuildWrapper

def readSecret = { name ->
    def process = new ProcessBuilder(
        'aws', 'secretsmanager', 'get-secret-value',
        '--secret-id', name,
        '--region', 'us-east-1',
        '--query', 'SecretString',
        '--output', 'text'
    ).start()

    def value = process.inputStream.getText('UTF-8').trim()

    if (process.waitFor() != 0) {
        throw new IllegalStateException("Cannot read AWS secret: ${name}")
    }

    value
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
    Secret.fromString(readSecret('task4/oauth2'))
)

[key, oauth].each { credential ->
    def existing = store.getCredentials(domain).find { it.id == credential.id }

    if (existing) {
        store.updateCredentials(domain, existing, credential)
    } else {
        store.addCredentials(domain, credential)
    }
}

def jenkins = Jenkins.get()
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