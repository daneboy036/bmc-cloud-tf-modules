locals {
  name_tag_prefix = "${var.name_prefix}-"
}

resource "aws_vpc" "vpc" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_support

  tags = {
    Name = "${local.name_tag_prefix}${var.vpc_name}"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "${local.name_tag_prefix}IGW"
  }
}

resource "aws_eip" "nat_eip" {
  count = var.include_nat_gateway ? 1 : 0

  tags = {
    Name = "${local.name_tag_prefix}nat_gw_eip"
  }
}

resource "aws_nat_gateway" "nat" {
  # if you don't provide an allocation_id terraform will create one an associate it with the nat gateway
  count         = var.include_nat_gateway ? 1 : 0
  allocation_id = aws_eip.nat_eip[0].id           # even though we only have at most 1 nat gateway, we still need to reference it as an array because we use count to create it
  subnet_id     = aws_subnet.public_subnets[0].id # we only need 1 and to have it live in a single public subnet...for learning there's no need to spend the money putting one in each az we have a public subnet

  tags = {
    Name = "${local.name_tag_prefix}nat"
  }

  # the nat gateway relies on an igw to provide internet access to instnaces in private subnets
  # it's best to explicitly specify the dependency
  depends_on = [aws_internet_gateway.igw]
}


resource "aws_subnet" "public_subnets" {
  count                   = length(var.public_subnets)
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.public_subnets[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${local.name_tag_prefix}public-${var.availability_zones[count.index]}"
  }
}

resource "aws_subnet" "private_subnets" {
  count                   = length(var.private_subnets)
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.private_subnets[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false
  tags = {
    Name = "${local.name_tag_prefix}private-${var.availability_zones[count.index]}"
  }
}


# route table
resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "${local.name_tag_prefix}public-rt"
  }
}

# this will route any traffic that's not local through the internet gateway
resource "aws_route" "public_route" {
  route_table_id         = aws_route_table.public_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_rt_associations" {
  count          = length(aws_subnet.public_subnets)
  subnet_id      = aws_subnet.public_subnets[count.index].id
  route_table_id = aws_route_table.public_route_table.id
}

resource "aws_route_table" "private_route_table" {

  vpc_id = aws_vpc.vpc.id
  tags = {
    Name = "${local.name_tag_prefix}private-rt"
  }
}

resource "aws_route" "private_route_to_nat_gw" {
  count                  = var.include_nat_gateway ? 1 : 0
  route_table_id         = aws_route_table.private_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat[0].id
}

resource "aws_route_table_association" "private_rt_associations" {
  count          = length(aws_subnet.private_subnets)
  subnet_id      = aws_subnet.private_subnets[count.index].id
  route_table_id = aws_route_table.private_route_table.id
}

# default security groups
resource "aws_security_group" "web_sg" {
  name        = "${local.name_tag_prefix}Web-Server-SG"
  description = "Allow HTTP inbound traffic from anywhere"
  vpc_id      = aws_vpc.vpc.id

  # create the new one before destroying the old so no resource is unprotected
  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${local.name_tag_prefix}Web-Server-SG"
  }
}

resource "aws_vpc_security_group_egress_rule" "web_sg_allow_all_outbound" {
  security_group_id = aws_security_group.web_sg.id

  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
  # if you want to use "-1" for protocol then ommit from_port and to_port
}

resource "aws_vpc_security_group_ingress_rule" "web_sg_allow_http_inbound" {
  security_group_id = aws_security_group.web_sg.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
  cidr_ipv4   = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "web_sg_allow_https_inbound" {
  security_group_id = aws_security_group.web_sg.id

  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
  cidr_ipv4   = "0.0.0.0/0"
}

resource "aws_security_group" "bastion_sg" {
  name        = "${local.name_tag_prefix}Bastion-SG"
  description = "Allow SSH inbound traffic from single IP"
  vpc_id      = aws_vpc.vpc.id

  # create the new one before destroying the old so no resource is unprotected
  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${local.name_tag_prefix}Bastion-SG"
  }
}

resource "aws_vpc_security_group_egress_rule" "bastion_sg_allow_all_outbound" {
  security_group_id = aws_security_group.bastion_sg.id

  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "bastion_sg_allow_http_inbound" {
  security_group_id = aws_security_group.bastion_sg.id

  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
  cidr_ipv4   = length(var.my_ip) > 0 ? "${var.my_ip}" : "0.0.0.0/0"
}
