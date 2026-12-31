terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  alias  = "virginia"
  region = "us-east-1"
}

provider "aws" {
  alias  = "mumbai"
  region = "ap-south-1"
}

data "aws_ami" "ubuntu_virginia" {
  provider    = aws.virginia
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

data "aws_ami" "ubuntu_mumbai" {
  provider    = aws.mumbai
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

data "aws_vpc" "virginia" {
  provider = aws.virginia
  default  = true
}

data "aws_vpc" "mumbai" {
  provider = aws.mumbai
  default  = true
}

resource "aws_security_group" "virginia" {
  provider    = aws.virginia
  name_prefix = "tf-nginx-"
  vpc_id      = data.aws_vpc.virginia.id
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "mumbai" {
  provider    = aws.mumbai
  name_prefix = "tf-nginx-"
  vpc_id      = data.aws_vpc.mumbai.id
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "virginia" {
  provider               = aws.virginia
  ami                    = data.aws_ami.ubuntu_virginia.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.virginia.id]
  user_data              = <<-EOT
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    echo "<h1>Nginx on EC2 in us-east-1 (N. Virginia)</h1>" > /var/www/html/index.html
    systemctl enable --now nginx
  EOT
  tags = {
    Name = "tf-nginx-us-east-1"
  }
}

resource "aws_instance" "mumbai" {
  provider               = aws.mumbai
  ami                    = data.aws_ami.ubuntu_mumbai.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.mumbai.id]
  user_data              = <<-EOT
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    echo "<h1>Nginx on EC2 in ap-south-1 (Mumbai)</h1>" > /var/www/html/index.html
    systemctl enable --now nginx
  EOT
  tags = {
    Name = "tf-nginx-ap-south-1"
  }
}

output "virginia_url" {
  value = "http://${aws_instance.virginia.public_ip}"
}

output "mumbai_url" {
  value = "http://${aws_instance.mumbai.public_ip}"
}
