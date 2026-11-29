packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = ">= 1.8.4"
    }
  }
}

source "amazon-ebs" "fake_service" {
  region                                    = "ap-northeast-1"
  instance_type                             = "t3.micro"
  subnet_id                                 = var.build_subnet_id
  associate_public_ip_address               = true
  temporary_security_group_source_public_ip = true
  ssh_interface                             = "public_ip"
  ssh_username                              = "ec2-user"
  ami_name                                  = "retail-bank-${var.service_name}-{{timestamp}}"

  source_ami_filter {
    filters = {
      name                = "al2023-ami-2023.*-x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }

    owners      = ["amazon"]
    most_recent = true
  }

  tags = {
    Name = "retail-bank-${var.service_name}"
  }
}

build {
  sources = ["source.amazon-ebs.fake_service"]

  provisioner "shell" {
    script = "${path.root}/scripts/install-fake-service.sh"

    environment_vars = [
      "SERVICE_NAME=${var.service_name}",
      "SERVICE_PORT=${var.service_port}",
    ]
  }
}