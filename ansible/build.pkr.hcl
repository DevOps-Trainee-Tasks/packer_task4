build {
  sources = ["source.amazon-ebs.ansible"]

  provisioner "shell" {
    script = "scripts/install-tools.sh"
  }

  provisioner "shell" {
    script = "scripts/install-jenkins.sh"
    execute_command = "sudo bash '{{ .Path }}'"
  }
}