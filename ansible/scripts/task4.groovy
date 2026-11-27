import jenkins.model.Jenkins
import hudson.model.FreeStyleProject
import hudson.tasks.Shell

def jenkins = Jenkins.get()
if (jenkins.getItem('task4-deploy') == null) {
    def job = jenkins.createProject(FreeStyleProject.class, 'task4-deploy')
    job.buildersList.add(new Shell('/usr/local/bin/task4-deploy'))
    job.save()
}