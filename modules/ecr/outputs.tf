output "repository_urls" {
  description = "Map of service name to repository URL, e.g. order-api => 123456789012.dkr.ecr.ap-southeast-2.amazonaws.com/orbitcart/order-api."
  value       = { for k, r in aws_ecr_repository.this : k => r.repository_url }
}

output "repository_arns" {
  description = "Map of service name to repository ARN, for IAM policies such as the CI push role."
  value       = { for k, r in aws_ecr_repository.this : k => r.arn }
}

output "registry_id" {
  description = "Registry ID (the AWS account ID that owns the repositories)."
  value       = one(distinct([for r in aws_ecr_repository.this : r.registry_id]))
}

output "kms_key_arn" {
  description = "ARN of the KMS key that encrypts the images."
  value       = aws_kms_key.ecr.arn
}
