resource "aws_cloudfront_distribution" "website" {
  enabled = true

  default_root_object = var.default_root_object

  aliases = var.certificate_arn != null ? ["cloudfront.hieu-ta.com"] : []

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = var.bucket_name
    cache_policy_id        = aws_cloudfront_cache_policy.policy.id
    viewer_protocol_policy = var.certificate_arn != null ? "redirect-to-https" : "allow-all"
    compress               = true
  }

  origin {
    domain_name              = var.bucket_regional_domain_name
    origin_id                = var.bucket_name
    origin_access_control_id = var.origin_access_control_id

    s3_origin_config {
      origin_access_identity = ""
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = var.certificate_arn == null

    acm_certificate_arn      = var.certificate_arn
    ssl_support_method       = var.certificate_arn != null ? "sni-only" : null
    minimum_protocol_version = var.certificate_arn != null ? "TLSv1.2_2021" : null
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
      locations        = []
    }
  }
}

resource "aws_cloudfront_cache_policy" "policy" {
  name = "${var.bucket_name}-policy"

  min_ttl     = var.min_ttl
  max_ttl     = var.max_ttl
  default_ttl = var.default_ttl

  parameters_in_cache_key_and_forwarded_to_origin {
    cookies_config {
      cookie_behavior = "none"
    }
    headers_config {
      header_behavior = "none"
    }
    query_strings_config {
      query_string_behavior = "all"
    }
  }
}
