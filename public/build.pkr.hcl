build {
  sources = ["source.amazon-ebs.public"]

  provisioner "shell" {
    script = "scripts/install-web.sh"
    execute_command = "sudo bash '{{ .Path }}'"
  }
}