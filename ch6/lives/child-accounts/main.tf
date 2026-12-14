provider "aws" {
  region = "ap-southeast-2"
}

module "child_accounts" {
  source  = "../../modules/aws-organizations"

  create_organization = false                 

  accounts = {                               
    development = "truonganhhieu1930+dev@gmail.com"
    staging     = "truonganhhieu1930+stage@gmail.com"
    production  = "truonganhhieu1930+prod@gmail.com"
  }
}