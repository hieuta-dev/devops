provider "aws" {
  region = "${var.region}"
}

module "state" {
  source  = "../../modules/state-bucket"
  name = "tofu-state-para-${var.environment}"
}