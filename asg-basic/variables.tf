variable "name" {
  type        = string
  description = "Name of the Auto Scaling Group"
}

variable "name_prefix" {
  type        = string
  description = "Prefix for names of instances in ASG"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for the Auto Scaling Group"
  default     = "t3.micro"
}

variable "desired_capacity" {
  type        = number
  description = "Desired number of instances in the Auto Scaling Group"
  default     = 2
}

variable "max_size" {
  type        = number
  description = "Maximum number of instances in the Auto Scaling Group"
  default     = 3
}

variable "min_size" {
  type        = number
  description = "Minimum number of instances in the Auto Scaling Group"
  default     = 1
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where the Auto Scaling Group will be deployed"
}

variable "subnet_ids" {
  type        = list(string)
  description = "List of subnet IDs for the Auto Scaling Group"
}

variable "ami_id" {
  type        = string
  description = "AMI ID for the EC2 instances in the Auto Scaling Group"
}

variable "user_data" {
  type        = string
  description = "The path to your user data script"
  default     = ""
}

variable "key" {
  type        = string
  description = "The key name to use for the EC2 instances"
  default     = "BMC7-General"
}

variable "asg_security_ids" {
  type        = list(string)
  description = "List of security group IDs to attach to instances in the ASG"
}

variable "enable_session_manager" {
  type        = bool
  description = "Whether to enable AWS Systems Manager Session Manager. If this is enabled, the instance role will contain the attached policy 'arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore'. Your chosen AMI must also support SSM."
  default     = true
}
