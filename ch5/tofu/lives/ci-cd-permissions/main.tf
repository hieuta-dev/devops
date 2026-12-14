provider "aws" {
  region = "ap-southeast-2"
}

module "oidc_provider" {
  source  = "../../modules/github-aws-oidc"
  provider_url = "https://token.actions.githubusercontent.com" 
}
module "iam_roles" {
  source  = "../../modules/gh-actions-iam-roles"

  name              = "lambda-sample"                           
  oidc_provider_arn = module.oidc_provider.oidc_provider_arn    

  enable_iam_role_for_testing = true                            
  enable_iam_role_for_plan  = true                                
  enable_iam_role_for_apply = true                                

  tofu_state_bucket         = "tofu-state-para-${var.environment}" 
  tofu_state_dynamodb_table = "tofu-state-para-${var.environment}"
  github_repo      = "hieuta-dev@290800895/devops@1453745753" 
  lambda_base_name = "lambda-sample"
  enable_kms = true
  tofu_state_kms_key_arn = "arn:aws:kms:ap-southeast-2:106217160565:key/92be8344-6878-45a0-96dd-6b65fa2c218c"           
}