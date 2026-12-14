resource "aws_cloudwatch_log_group" "main" {
  name              = var.name
  retention_in_days = var.retention_in_days
}

resource "aws_iam_role" "ec2_cloudwatch_agent" {
  name = "${var.name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "cloudwatch" {
  role       = aws_iam_role.ec2_cloudwatch_agent.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.name}-ec2-profile"
  role = aws_iam_role.ec2_cloudwatch_agent.name
}

module "ec2-pl-cloudwatch" {
  source = "../../modules/ec2-instances"

  name          = "ec2-pl-cloudwatch"
  num_instances = 2
  instance_type = "t3.micro"
  ami_name      = "ec2-cloudwatch-*"
  http_port     = 8080
  user_data     = file("${path.module}/user-data.sh")

  iam_instance_profile = aws_iam_instance_profile.ec2.name

  depends_on = [
    aws_cloudwatch_log_group.main,
    aws_iam_role_policy_attachment.cloudwatch
  ]
}