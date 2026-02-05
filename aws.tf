provider "aws" {
    region = var.aws_region
}

data "aws_ami" "debian" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["debian-*"]
  }

  filter {
    name = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_key_pair" "ssh_key" {
  key_name           = var.aws_ssh_key_name
  include_public_key = true
}

resource "aws_route53_zone" "subdomain" {
  name = "aws.${var.domain}"
}

resource "aws_security_group" "web_sg" {
  name = "web_server_sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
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

resource "aws_security_group" "app_sg" {
  name = "app_server_sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  ami           = data.aws_ami.debian.id
  instance_type = "t3.micro"
  key_name      = data.aws_key_pair.ssh_key.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  tags = {
    Name = "web_server"
  }
}

resource "aws_instance" "app" {
  ami           = data.aws_ami.debian.id
  instance_type = "t3.micro"
  key_name      = data.aws_key_pair.ssh_key.key_name
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  tags = {
    Name = "app"
  }
}

resource "aws_route53_record" "web_record" {
  zone_id = aws_route53_zone.subdomain.zone_id
  name    = "web.aws.${var.domain}"
  type    = "A"
  ttl     = "300"
  records = [aws_instance.web.public_ip]
}

resource "aws_route53_record" "app_record" {
  zone_id = aws_route53_zone.subdomain.zone_id
  name    = "app.aws.${var.domain}"
  type    = "A"
  ttl     = "300"
  records = [aws_instance.app.private_ip] 
}
