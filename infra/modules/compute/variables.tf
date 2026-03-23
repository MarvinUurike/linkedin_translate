variable "vpc_id" {
  description = "The VPC ID where the instance will be deployed"
  type        = string
}

variable "public_subnet_id" {
  description = "The public subnet ID where the instance will be deployed"
  type        = string
}

variable "security_group_id" {
  description = "The security group ID for the instance"
  type        = string
}

variable "instance_type" {
  description = "The EC2 instance type"
  type        = string
}

variable "key_name" {
  description = "The key pair name for SSH access"
  type        = string
}
