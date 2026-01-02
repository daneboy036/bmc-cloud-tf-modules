module "alb" {
  source = "../alb-with-asg"

  name               = "armageddon-alb"
  tag_name           = "Armageddon-ALB"
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.public_subnet_ids # alb must be in public subnets if it's not an intenral alb
  asg_id             = module.asg.asg_id
  security_group_ids = [module.vpc.web_security_group_id]
}
