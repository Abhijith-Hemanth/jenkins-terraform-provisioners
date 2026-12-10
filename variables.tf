
variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "ami_id" {
  description = "Amazon Linux 2023 AMI"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "key_name" {
  description = "AWS EC2 key pair name"
  type        = string
}

variable "private_key_path" {
  description = "Path to SSH private key"
  type        = string
}
variable "jenkins_security_group_id" {
  description = "Security group ID of Jenkins EC2"
  type        = string
}