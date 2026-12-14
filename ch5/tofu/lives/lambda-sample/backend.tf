terraform {
   encryption {
    key_provider "aws_kms" "tofu_state_key" {
      kms_key_id = "alias/tofu-state-key-${var.environment}"
      region     = "ap-southeast-2"
      key_spec   = "AES_256"
    }

    # <2>
    method "aes_gcm" "tofu_state_key" {
      keys = key_provider.aws_kms.tofu_state_key
    }

    # <3>
    method "unencrypted" "migrate" {}

    # <4>
    state {
      method = method.aes_gcm.tofu_state_key
      fallback {
        method = method.unencrypted.migrate
      }
    }    
  }
  backend "s3" {
    
    bucket         = "tofu-state-para-${var.environment}"  # <1>
    key            = "ch5/lambda-sample/terraform.tfstate" # <2>
    region         = "ap-southeast-2"                          # <3>
    encrypt        = true                                 # <4>

    dynamodb_table = "tofu-state-para-${var.environment}"  # <5>
  }
}