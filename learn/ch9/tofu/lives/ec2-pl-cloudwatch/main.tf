resource "aws_cloudwatch_log_group" "main" {
  name              = "ec2-dns-example"
  retention_in_days = var.retention_in_days
}



module "instances" {
  source  = "../../modules/ec2-instance"
  name          = "ec2-dns-example"
  num_instances = 3                                   
  instance_type = "t3.micro"
  ami_name      = "ec2-cloudwatch-*"               
  http_port     = 8080      
  key_name = "234"                         
  user_data     = file("${path.module}/user-data.sh") 
  enable_cloudwatch = true
  depends_on = [
    aws_cloudwatch_log_group.main
  ]
}