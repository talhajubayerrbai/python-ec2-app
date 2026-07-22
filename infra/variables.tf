variable "project_name" {
  description = "Project name used to prefix all resources"
  type        = string
}

variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ssh_public_key" {
  description = "SSH public key to register as an AWS Key Pair"
  type        = string
  sensitive   = true
}
