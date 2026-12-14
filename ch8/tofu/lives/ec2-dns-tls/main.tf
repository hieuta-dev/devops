provider "aws" {
  region = "ap-southeast-2"
}

data "aws_caller_identity" "current" {}
module "instances" {
  source  = "../../modules/ec2-instances"
  name          = "ec2-dns-example"
  num_instances = 3                                   
  instance_type = "t3.micro"
  ami_name      = "sample-app-packer-*"               
  http_port     = var.app_http_port                                
  user_data     = file("${path.module}/user-data.sh") 
}

module "alb" {
    source = "../../modules/alb"
    name = "ec2-dns-example-alb"
    app_http_port = var.app_http_port
    app_health_check_path = "/health"
    alb_http_port = var.app_https_port
}



resource "aws_security_group_rule" "ec2_allow_alb" {
  type      = "ingress"
  protocol  = "tcp"
  from_port = var.app_http_port
  to_port   = var.app_http_port

  security_group_id        = module.instances.security_group_id
  source_security_group_id = module.alb.security_group_id
}

resource "aws_lb_target_group_attachment" "sample_app" {
  count = length(module.instances.instance_ids)

  target_group_arn = module.alb.target_group_arn
  target_id        = module.instances.instance_ids[count.index]
  port             = var.app_http_port
}

data "aws_route53_zone" "zone" {                     
  name = "hieu-ta.com"
}

resource "aws_route53_record" "www" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = "www.hieu-ta.com"
  type    = "A"

  alias {
    name                   = module.alb.alb_dns_name
    zone_id                = module.alb.zone_id
    evaluate_target_health = true
  }
}


resource "aws_route53_record" "root" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = "hieu-ta.com"
  type    = "A"

  alias {
    name                   = module.alb.alb_dns_name
    zone_id                = module.alb.zone_id
    evaluate_target_health = true
  }
}


data "aws_secretsmanager_secret" "tls" {
  name = "certificate"
}

data "aws_secretsmanager_secret_version" "tls" {
  secret_id = data.aws_secretsmanager_secret.tls.id
}

locals {
  tls = jsondecode(
    data.aws_secretsmanager_secret_version.tls.secret_string
  )
}
resource "aws_acm_certificate" "tls" {
  certificate_body  = local.tls.cert
  private_key       = local.tls.key
  certificate_chain = local.tls.chain


  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = module.alb.alb_arn
  port              = 443
  protocol          = "HTTPS"

  ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn = aws_acm_certificate.tls.arn

  default_action {
    type             = "forward"
    target_group_arn = module.alb.target_group_arn
  }
}


resource "aws_lb_listener_rule" "redirect_root" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 100

  condition {
    host_header {
      values = ["hieu-ta.com"]
    }
  }

  action {
    type = "redirect"

    redirect {
      host        = "www.hieu-ta.com"
      protocol    = "#{protocol}"
      port        = "#{port}"
      path        = "/#{path}"
      query       = "#{query}"
      status_code = "HTTP_301"
    }
  }
}
resource "aws_lb_listener" "http" {
  load_balancer_arn = module.alb.alb_arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}