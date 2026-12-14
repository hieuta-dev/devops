provider "aws" {
  region = "ap-southeast-2"
}
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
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
  provider = aws.us_east_1
  certificate_body  = local.tls.cert
  private_key       = local.tls.key
  certificate_chain = local.tls.chain


  lifecycle {
    create_before_destroy = true
  }
}

module "s3_bucket" {
  source  = "../../modules/s3-website"

  name           = "static-website-hieuta" 
  index_document = "index.html"                            
}

resource "aws_s3_object" "content" {
  for_each = {                                   
    "index.html" = "text/html"
    "styles.css" = "text/css"
    "cover.png"  = "image/png"
  }

  bucket        = module.s3_bucket.bucket_name   
  key           = each.key                       
  source        = "content/${each.key}"          
  etag          = filemd5("content/${each.key}") 
  content_type  = each.value                     
  cache_control = "public, max-age=300"          
}

resource "aws_cloudfront_origin_access_control" "website" {
  name                              = "website-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

module "cloudfront" {
  source = "../../modules/cloudfront-s3"

  bucket_name                 = module.s3_bucket.bucket_name
  bucket_regional_domain_name = module.s3_bucket.bucket_regional_domain_name
  origin_access_control_id    = aws_cloudfront_origin_access_control.website.id
  min_ttl                     = 0
  max_ttl                     = 300
  default_ttl                 = 0

  default_root_object = "index.html"
  certificate_arn = aws_acm_certificate.tls.arn
}

resource "aws_s3_bucket_policy" "allow_cloudfront_access" {
  bucket = module.s3_bucket.bucket_name
  policy = data.aws_iam_policy_document.allow_cloudfront_access.json
}

data "aws_iam_policy_document" "allow_cloudfront_access" {
  statement {
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${module.s3_bucket.bucket_arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [module.cloudfront.arn]
    }
  }
}


data "aws_route53_zone" "zone" {                     
  name = "hieu-ta.com"
}

resource "aws_route53_record" "www" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = "cloudfront.hieu-ta.com"
  type    = "A"

  alias {
    name                   = module.cloudfront.domain_name
    zone_id                = module.cloudfront.hosted_zone_id
    evaluate_target_health = false
  }
}
