# modules/compute/main.tf

resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "generated" {
  key_name   = var.key_name
  public_key = tls_private_key.ssh.public_key_openssh
}

resource "local_file" "private_key" {
  content         = tls_private_key.ssh.private_key_pem
  filename        = "${path.root}/${var.key_name}.pem"
  file_permission = "0600"
}

data "aws_ami" "dlami" {
  most_recent = true

  owners = ["898082745236"]

  filter {
    name   = "name"
    values = ["Deep Learning OSS Nvidia Driver AMI GPU PyTorch 2.*Ubuntu 22.04*"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

resource "aws_instance" "app_server" {
  ami           = data.aws_ami.dlami.id
  instance_type = var.instance_type
  subnet_id     = var.public_subnet_id
  vpc_security_group_ids = [var.security_group_id]
  key_name      = aws_key_pair.generated.key_name

  iam_instance_profile   = "linkedin-translate-ec2-profile"

  root_block_device {
    volume_size = 100 
    volume_type = "gp3"
  }

  user_data = <<-EOF
              #!/bin/bash
              set -e

              # Update and install basic deps
              apt-get update -y
              apt-get install -y ca-certificates curl gnupg git awscli

              # Install Docker
              install -m 0755 -d /etc/apt/keyrings
              curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
              chmod a+r /etc/apt/keyrings/docker.gpg
              echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
              apt-get update -y
              apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

              # Login to ECR and Pull Image
              REGION=$(curl -s http://169.254.169.254/latest/meta-data/placement/region)
              ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
              ECR_URL="$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/linkedin-backend"

              aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ECR_URL
              
              docker pull $ECR_URL:latest
              docker run -d -p 8000:8000 --name backend \
                -e API_KEY="your-secret-key-here" \
                --restart unless-stopped \
                $ECR_URL:latest
              EOF

  tags = {
    Name = "linkedin-translate-cpu-instance"
  }
}

output "instance_public_ip" {
  value = aws_instance.app_server.public_ip
}
