provider "aws" {
  region = "ap-southeast-2"
}

module "state" {
  source  = "../../modules/state-bucket"
  name = "tofu-state-para-${var.environment}"
}