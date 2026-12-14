provider "aws" {
  region = "${var.region}"
}

resource "aws_lambda_layer_version" "certbot" {
  layer_name = "certbot-dependencies"

  filename         = "${path.module}/certbot-layer.zip"
  source_code_hash = filebase64sha256(
    "${path.module}/certbot-layer.zip"
  )

  compatible_runtimes      = ["python3.12"]
  compatible_architectures = ["x86_64"]
}


module "function" {
  source  = "../../modules/lambda"
  name        = "${var.name}-${var.environment}"     
  src_dir     = "${path.module}/src" 
  runtime     = "python3.12"         
  handler     = "handler.lambda_handler"      
  memory_size = var.memory_size                  
  timeout     = 800               
  layers =  [aws_lambda_layer_version.certbot.arn]

  environment_variables = {          
    DOMAIN     = "www.hieu-ta.com"
    SECRET_ID  = "certificate"
    ACME_EMAIL = var.acme_email
  }

  create_url = false

}


data "aws_secretsmanager_secret" "tls" {
  name = "certificate"
}

data "aws_iam_policy_document" "certbot" {
  statement {
    sid    = "Route53ReadAccess"
    effect = "Allow"

    actions = [
      "route53:ListHostedZones",
      "route53:GetChange"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "Route53DNSChallenge"
    effect = "Allow"

    actions = [
      "route53:ChangeResourceRecordSets"
    ]

    resources = [
      "arn:aws:route53:::hostedzone/${var.hosted_zone_id}"
    ]

    condition {
      test     = "ForAllValues:StringEquals"
      variable = "route53:ChangeResourceRecordSetsRecordTypes"
      values   = ["TXT"]
    }

    condition {
      test     = "ForAllValues:StringEquals"
      variable = "route53:ChangeResourceRecordSetsNormalizedRecordNames"
      values   = ["_acme-challenge.www.hieu-ta.com"]
    }
  }


  statement {
  sid    = "ManageCertificateSecret"
  effect = "Allow"

  actions = [
    "secretsmanager:DescribeSecret",
    "secretsmanager:GetSecretValue",
    "secretsmanager:CreateSecret",
    "secretsmanager:PutSecretValue"
  ]

  resources = [
    "arn:aws:secretsmanager:${var.region}:${data.aws_caller_identity.current.account_id}:secret:certificate-*"
  ]
}
}

resource "aws_iam_policy" "certbot" {
  name   = "${var.name}-${var.environment}-certbot-policy"
  policy = data.aws_iam_policy_document.certbot.json
}

resource "aws_iam_role_policy_attachment" "certbot" {
  role       = module.function.iam_role_name
  policy_arn = aws_iam_policy.certbot.arn
}

data "aws_caller_identity" "current" {}