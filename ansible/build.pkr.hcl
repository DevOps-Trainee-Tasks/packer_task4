build {
  sources = ["source.amazon-ebs.ansible"]

  provisioner "shell" {
    script = "scripts/install-tools.sh"
  }

  provisioner "file" {
  source = "scripts/task4-deploy.sh"
  destination = "/tmp/task4-deploy.sh"
  }

  provisioner "file" {
  source = "scripts/task4.groovy"
  destination = "/tmp/task4.groovy"
  }

  provisioner "file" {
    source = "scripts/listen.conf"
    destination = "/tmp/listen.conf"
  }

  provisioner "shell" {
    script = "scripts/install-jenkins.sh"
    execute_command = "sudo bash '{{ .Path }}'"
  }
}