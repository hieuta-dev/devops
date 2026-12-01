provider "aws" {
  region = "ap-southeast-2"
}

module "oidc_provider" {
  source  = "../../modules/github-aws-oidc"
  provider_url = "https://token.actions.githubusercontent.com" 
}
module "iam_roles" {
  source  = "brikis98/devops/book//modules/gh-actions-iam-roles"
  version = "1.0.0"

  name              = "lambda-sample"                           
  oidc_provider_arn = module.oidc_provider.oidc_provider_arn    

  enable_iam_role_for_testing = true                            


  github_repo      = "hieuta-dev@290800895/devops@1453745753" 
  lambda_base_name = "lambda-sample"                            
}