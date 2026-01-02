data "aws_iam_policy_document" "launch_template_assume_role" {
  statement {
    sid    = "EC2AssumeRole"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"] # list of identifiers for principals (iam principal arns, aws service role...)
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "instance_role" {
  name               = "${var.name_prefix}-instance-role"
  assume_role_policy = data.aws_iam_policy_document.launch_template_assume_role.json
}

resource "aws_iam_role_policy_attachment" "ssm_managed_instance_core" {
  count      = var.enable_session_manager ? 1 : 0
  role       = aws_iam_role.instance_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "instance_profile" {
  name = "${var.name_prefix}-instance-profile"
  role = aws_iam_role.instance_role.name
}

resource "aws_launch_template" "web_server_lt" {
  name_prefix = var.name_prefix
  description = "Launch Template for ASG"

  iam_instance_profile {
    name = aws_iam_instance_profile.instance_profile.name
  }

  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key


  vpc_security_group_ids = var.asg_security_ids

  user_data = filebase64(var.user_data)
  tags = {
    Name = var.name
  }
}

resource "aws_autoscaling_group" "asg" {
  vpc_zone_identifier = var.subnet_ids
  desired_capacity    = var.desired_capacity
  max_size            = var.max_size
  min_size            = var.min_size
  launch_template {
    id      = aws_launch_template.web_server_lt.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling" # make sure old instnaces are replaced when launch template is updated
  }

  tag {
    key                 = "Name"
    value               = var.name
    propagate_at_launch = false
  }

}
