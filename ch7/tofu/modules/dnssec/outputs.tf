output "dnssec_ds_record" {
  value = aws_route53_key_signing_key.dnssec.ds_record
}

output "dnssec_public_key" {
  value = aws_route53_key_signing_key.dnssec.public_key
}

output "dnssec_key_tag" {
  value = aws_route53_key_signing_key.dnssec.key_tag
}

output "dnssec_dnskey_record" {
  value = aws_route53_key_signing_key.dnssec.dnskey_record
}

output "dnssec_algorithm" {
  value = aws_route53_key_signing_key.dnssec.signing_algorithm_type
}

output "dnssec_flag" {
  value = aws_route53_key_signing_key.dnssec.flag
}