
data "aws_iam_policy_document" "dnssec_kms" {
  statement {
    sid    = "EnableIAMPermissions"
    effect = "Allow"

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${var.account_id}:root"
      ]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowRoute53DNSSEC"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["dnssec-route53.amazonaws.com"]
    }

    actions = [
      "kms:DescribeKey",
      "kms:GetPublicKey",
      "kms:Sign"
    ]

    resources = ["*"]

    condition {
        test     = "ArnEquals"
        variable = "aws:SourceArn"
        values = [
        "arn:aws:route53:::hostedzone/${var.hosted_zone_id}"
        ]
    }
  }

  statement {
    sid    = "AllowRoute53CreateGrant"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["dnssec-route53.amazonaws.com"]
    }

    actions   = ["kms:CreateGrant"]
    resources = ["*"]

    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }
  }
}

resource "aws_kms_key" "dnssec" {
  description              = "DNSSEC key for hieu-ta.com"
  customer_master_key_spec = "ECC_NIST_P256"
  key_usage                = "SIGN_VERIFY"
  deletion_window_in_days  = 30

  policy = data.aws_iam_policy_document.dnssec_kms.json

}

resource "aws_route53_key_signing_key" "dnssec" {
  hosted_zone_id = var.hosted_zone_id

  key_management_service_arn = aws_kms_key.dnssec.arn

  name   = "hieu_ta_ksk"
  status = "ACTIVE"
}

resource "aws_route53_hosted_zone_dnssec" "dnssec" {
  depends_on = [
    aws_route53_key_signing_key.dnssec
  ]

  hosted_zone_id =  var.hosted_zone_id
}