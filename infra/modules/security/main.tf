variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

resource "aws_security_group" "main" {
  name        = "linkedin-translate-sg"
  description = "Security group for LinkedIn Translate project"
  vpc_id      = var.vpc_id

  # SSH for management
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # FastAPI port
  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound for model downloads
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "linkedin-translate-sg"
  }
}

output "security_group_id" {
  value = aws_security_group.main.id
}
