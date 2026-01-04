module "vpc" {
  source = "../vpc-basic"

  region              = var.region
  vpc_name            = "basic-vpc"
  name_prefix         = "testing"
  vpc_cidr            = "10.33.0.0/16"
  public_subnets      = ["10.33.1.0/24", "10.33.2.0/24", "10.33.3.0/24"]
  private_subnets     = ["10.33.11.0/24", "10.33.12.0/24", "10.33.13.0/24"]
  availability_zones  = ["us-east-1a", "us-east-1b", "us-east-1c"]
  include_nat_gateway = true
  my_ip               = var.my_ip
  enable_dns_support  = true
}
