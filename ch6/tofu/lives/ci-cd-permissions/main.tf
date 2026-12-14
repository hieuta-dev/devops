provider "aws" {
  region = "${var.region}"
}

locals {
  github_oidc_provider_url = "https://token.actions.githubusercontent.com"
}

module "oidc_provider" {
  count        = var.reuse_github_oidc_provider ? 0 : 1
  source       = "../../modules/github-aws-oidc"
  provider_url = local.github_oidc_provider_url
}

moved {
  from = module.oidc_provider
  to   = module.oidc_provider[0]
}

data "aws_iam_openid_connect_provider" "github_actions" {
  count = var.reuse_github_oidc_provider ? 1 : 0
  url   = local.github_oidc_provider_url
}

module "iam_roles" {
  source  = "../../modules/gh-actions-iam-roles"

  name              = "lambda-sample-${var.environment}"                           
  oidc_provider_arn = var.reuse_github_oidc_provider ? data.aws_iam_openid_connect_provider.github_actions[0].arn : module.oidc_provider[0].oidc_provider_arn

  enable_iam_role_for_testing = true                            
  enable_iam_role_for_plan  = true                                
  enable_iam_role_for_apply = true                                

  tofu_state_bucket         = "tofu-state-para-${var.environment}" 
  tofu_state_dynamodb_table = "tofu-state-para-${var.environment}"
  github_repo         = "hieuta-dev@290800895/devops@1453745753"
  github_apply_branch = "${var.environment}"
  lambda_base_name    = "lambda-sample-${var.environment}"
  
}
