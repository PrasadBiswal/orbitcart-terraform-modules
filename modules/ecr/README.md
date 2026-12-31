# ecr

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0, < 7.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_ecr_lifecycle_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_lifecycle_policy) | resource |
| [aws_ecr_repository.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository) | resource |
| [aws_ecr_repository_policy.cross_account_pull](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository_policy) | resource |
| [aws_kms_alias.ecr](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.ecr](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_force_delete"></a> [force\_delete](#input\_force\_delete) | Allow destroying repositories that still contain images. true for dev (destroyed every session), false for prod. | `bool` | `false` | no |
| <a name="input_keep_last_images"></a> [keep\_last\_images](#input\_keep\_last\_images) | How many tagged images to keep per repository. Older ones are deleted; this is how far back you can roll back. | `number` | `10` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix for repository names and the KMS alias, e.g. orbitcart gives orbitcart/order-api. | `string` | n/a | yes |
| <a name="input_pull_account_ids"></a> [pull\_account\_ids](#input\_pull\_account\_ids) | Other AWS accounts allowed to pull images (e.g. the prod account), so images are promoted without rebuilding. | `list(string)` | `[]` | no |
| <a name="input_repositories"></a> [repositories](#input\_repositories) | One repository per service, e.g. ["order-api", "cart-api"]. | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Extra tags for every resource (provider default\_tags still apply). | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_kms_key_arn"></a> [kms\_key\_arn](#output\_kms\_key\_arn) | ARN of the KMS key that encrypts the images. |
| <a name="output_registry_id"></a> [registry\_id](#output\_registry\_id) | Registry ID (the AWS account ID that owns the repositories). |
| <a name="output_repository_arns"></a> [repository\_arns](#output\_repository\_arns) | Map of service name to repository ARN, for IAM policies such as the CI push role. |
| <a name="output_repository_urls"></a> [repository\_urls](#output\_repository\_urls) | Map of service name to repository URL, e.g. order-api => 123456789012.dkr.ecr.ap-southeast-2.amazonaws.com/orbitcart/order-api. |
<!-- END_TF_DOCS -->
