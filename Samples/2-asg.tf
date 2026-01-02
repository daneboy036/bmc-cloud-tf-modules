resource "aws_security_group" "asg_from_alb_sg" {
  name        = "HttpFromALBSG"
  description = "Allow HTTP inbound traffic from the alb"
  vpc_id      = module.vpc.vpc_id

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "HttpFromALBSG"
  }
}


resource "aws_vpc_security_group_ingress_rule" "asg_from_alb_sg_allow_http_inbound" {
  security_group_id = aws_security_group.asg_from_alb_sg.id

  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = module.vpc.web_security_group_id
}

resource "aws_vpc_security_group_egress_rule" "asg_from_alb_sg_allow_all_outbound" {
  security_group_id = aws_security_group.asg_from_alb_sg.id

  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}

module "asg" {
  source = "../asg-basic"

  name_prefix            = "armageddon-instance"
  name                   = "Armageddon-ASG"
  instance_type          = var.instance_type
  desired_capacity       = 2
  max_size               = 2
  min_size               = 1
  vpc_id                 = module.vpc.vpc_id
  subnet_ids             = module.vpc.private_subnet_ids
  ami_id                 = var.ami_id
  user_data              = "user_data.sh"
  key                    = "BMC7-General"
  asg_security_ids       = [aws_security_group.asg_from_alb_sg.id]
  enable_session_manager = true
}
