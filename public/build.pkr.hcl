build {
  sources = ["source.amazon-ebs.public"]

  provisioner "file" {
    source = "site"
    destination = "/tmp"
  }

  provisioner "shell" {
    script = "scripts/install-web.sh"
    execute_command = "sudo bash '{{ .Path }}'"
  }
}