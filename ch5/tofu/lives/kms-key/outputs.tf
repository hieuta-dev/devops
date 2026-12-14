output "kms_arn" {
  description = "The ARN of the KMS key"
  value       = module.key.key_arn
}