terraform {
  backend "s3" {
    
    bucket         = "tofu-state-para-${var.environment}"  # <1>
    key            = "ch6/lambda-sample/terraform.tfstate" # <2>
    region         = var.region                         # <3>
    encrypt        = true                                 # <4>

    dynamodb_table = "tofu-state-para-${var.environment}"  # <5>
  }
}