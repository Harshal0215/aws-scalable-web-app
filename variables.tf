variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-2" # Mumbai — closest free-tier region to India
}

variable "project_name" {
  description = "Name prefix used to tag/name all resources"
  type        = string
  default     = "scalable-webapp"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the two public subnets (one per AZ)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "instance_type" {
  description = "EC2 instance type — t2.micro/t3.micro are free-tier eligible"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair, used for SSH access. Leave empty to disable SSH."
  type        = string
  default     = ""
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH into instances (use YOUR_IP/32, never 0.0.0.0/0)"
  type        = string
  default     = "0.0.0.0/0" # CHANGE THIS in terraform.tfvars before applying
}

variable "asg_min_size" {
  description = "Minimum number of instances in the ASG"
  type        = number
  default     = 1
}

variable "asg_max_size" {
  description = "Maximum number of instances in the ASG (kept low to protect free-tier hours)"
  type        = number
  default     = 2
}

variable "asg_desired_capacity" {
  description = "Desired number of instances at steady state"
  type        = number
  default     = 1
}
