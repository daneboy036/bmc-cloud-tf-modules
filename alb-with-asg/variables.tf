variable "name" {
  type        = string
  description = "Name of the ALB"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}
variable "security_group_ids" {
  type        = list(string)
  description = "List of security group IDs to associate with the ALB"
  default     = []
}

variable "subnet_ids" {
  type        = list(string)
  description = "List of subnet IDs to deploy the ALB in"
}

variable "asg_id" {
  type        = string
  description = "ID of the Auto Scaling Group to attach to the ALB"
}

variable "tag_name" {
  type        = string
  description = "Tag Name for the ALB"
  default     = "alb-with-asg"
}
# stuff for https
