build {
  sources = ["source.amazon-ebs.ansible"]

  provisioner "shell" {
    script = "scripts/install-tools.sh"
  }
}