variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "instance_type" {
  description = "EC2 instance type (t3.xlarge for CPU)"
  type        = string
  default     = "t3.xlarge"
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
  default     = "linkedin-key"
}
