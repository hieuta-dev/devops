module "key" {
  source  = "../../modules/kms-key"
  
  name = "tofu-state-key-${var.environment}"
}
