
variable "ssh_cidr" {
  description = "Public IPv4 address allowed to SSH into the EC2 server"
  type        = string
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_key_pair" "lab" {
  key_name = "ai-knowledge-assistant-aws"

  public_key = file(
    pathexpand("~/.ssh/ai-knowledge-assistant-aws.pub")
  )

  tags = {
    Name    = "ai-knowledge-assistant-aws"
    Project = "ai-knowledge-assistant"
  }
}

resource "aws_security_group" "ec2_ssh" {
  name        = "ai-knowledge-assistant-ssh"
  description = "Allow SSH from the lab administrator"
  vpc_id      = aws_vpc.lab.id

  ingress {
    description = "SSH from trusted IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }


  ingress {
    description = "HTTP web traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }


  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "ai-knowledge-assistant-ssh"
    Project = "ai-knowledge-assistant"
  }
}

resource "aws_instance" "app_server" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.ec2_ssh.id]
  key_name                    = aws_key_pair.lab.key_name
  associate_public_ip_address = true

  tags = {
    Name    = "ai-knowledge-assistant-server"
    Project = "ai-knowledge-assistant"
  }
}

output "ec2_instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.app_server.id
}

output "ec2_public_ip" {
  description = "EC2 public IP address"
  value       = aws_instance.app_server.public_ip
}

output "ec2_public_dns" {
  description = "EC2 public DNS name"
  value       = aws_instance.app_server.public_dns
}