source "amazon-ebs" "ansible" {
  region = var.aws_region
  source_ami = var.source_ami
  instance_type = var.instance_type
  ssh_username = "ec2-user"
  ami_name = "task4-ansible-{{timestamp}}"
  temporary_security_group_source_public_ip = true
}
