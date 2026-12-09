# container-lambda

ECR repository plus a Lambda function running a container image that serves
HTTP through the
[AWS Lambda Web Adapter](https://github.com/aws/aws-lambda-web-adapter). The
function has no public entry point of its own; put the `http-api` module in
front of it.

Security defaults: the execution role can only write to this function's log
group, ECR tags are immutable and scanned on push, and log retention is
bounded.

## Container image requirements

The image includes the Lambda Web Adapter extension, serves HTTP on
`AWS_LWA_PORT` (default `8080`), answers `AWS_LWA_READINESS_CHECK_PATH`, and
is built for `architecture` (`linux/arm64` by default).

## Two-phase apply (`image_tag`)

1. Apply with `image_tag = null`: ECR repository, role and log group.
2. The application repository pushes `<ecr_repository_url>:<version>`.
3. Apply with `image_tag = "<version>"`: creates the function. Later deploys
   and rollbacks change `image_tag` only.

See [`docs/MODULE_STANDARDS.md`](../../docs/MODULE_STANDARDS.md) and
[`examples/container-lambda`](../../examples/container-lambda).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | < 7.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cloudwatch_log_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_ecr_lifecycle_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_lifecycle_policy) | resource |
| [aws_ecr_repository.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository) | resource |
| [aws_ecr_repository_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository_policy) | resource |
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.additional](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_lambda_function.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_function) | resource |
| [aws_iam_policy_document.assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.ecr](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_additional_policy_arns"></a> [additional\_policy\_arns](#input\_additional\_policy\_arns) | ARNs of additional IAM managed policies to attach to the Lambda execution role. | `list(string)` | `[]` | no |
| <a name="input_architecture"></a> [architecture](#input\_architecture) | Instruction set architecture of the Lambda function. Must match the pushed image's platform. | `string` | `"arm64"` | no |
| <a name="input_environment_variables"></a> [environment\_variables](#input\_environment\_variables) | Non-secret environment variables for the Lambda function (e.g.<br/>`APP_CORS_ORIGINS`). Values are<br/>stored in Terraform state and visible in the Lambda console; deliver<br/>secrets through Secrets Manager (`secret_arns`) instead. | `map(string)` | `{}` | no |
| <a name="input_force_delete"></a> [force\_delete](#input\_force\_delete) | Whether to allow Terraform to delete the ECR repository even if it still<br/>contains images. Must remain `false` in any environment that holds real<br/>application images; only intended for disposable test/example deployments. | `bool` | `false` | no |
| <a name="input_image_retention_count"></a> [image\_retention\_count](#input\_image\_retention\_count) | Number of most recent tagged images kept in the ECR repository. Older tagged images expire, so keep this above the number of releases you may need to roll back to. | `number` | `20` | no |
| <a name="input_image_tag"></a> [image\_tag](#input\_image\_tag) | Tag of the container image in this module's ECR repository to run (the<br/>application release version, e.g. `"1.4.0"`). While `null`, only the ECR<br/>repository, IAM role and log group are created. | `string` | `null` | no |
| <a name="input_kms_key_arn"></a> [kms\_key\_arn](#input\_kms\_key\_arn) | ARN of a customer-managed KMS key used to encrypt the ECR repository, the<br/>CloudWatch log group, and the function's environment variables. The key<br/>policy must allow the CloudWatch Logs service principal for this region.<br/>When omitted (`null`), AWS-managed encryption is used for all three. | `string` | `null` | no |
| <a name="input_log_retention_days"></a> [log\_retention\_days](#input\_log\_retention\_days) | Number of days to retain the Lambda function's CloudWatch logs. Must be a value CloudWatch Logs accepts; `0` (never expire) is intentionally not allowed. | `number` | `14` | no |
| <a name="input_memory_size"></a> [memory\_size](#input\_memory\_size) | Amount of memory in MB available to the Lambda function. | `number` | `512` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix used to name every resource (e.g. "myapp-prod"). The ECR repository and the Lambda function are "<name\_prefix>-<name\_suffix>". | `string` | n/a | yes |
| <a name="input_name_suffix"></a> [name\_suffix](#input\_name\_suffix) | What the service is, appended to name\_prefix. | `string` | `"api"` | no |
| <a name="input_reserved_concurrent_executions"></a> [reserved\_concurrent\_executions](#input\_reserved\_concurrent\_executions) | Reserved concurrency for the Lambda function. `null` leaves the function on the account's unreserved concurrency pool. | `number` | `null` | no |
| <a name="input_secret_arns"></a> [secret\_arns](#input\_secret\_arns) | ARNs of Secrets Manager secrets the function may read with<br/>`secretsmanager:GetSecretValue` at startup. Secrets encrypted with a<br/>customer-managed KMS key also need `kms:Decrypt` on that key, granted via<br/>`additional_policy_arns` or the key policy. | `list(string)` | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Common tags merged into every resource created by this module. | `map(string)` | `{}` | no |
| <a name="input_timeout"></a> [timeout](#input\_timeout) | Lambda function timeout in seconds. | `number` | `15` | no |
| <a name="input_untagged_image_expiration_days"></a> [untagged\_image\_expiration\_days](#input\_untagged\_image\_expiration\_days) | Number of days after push that untagged images (e.g. intermediate build layers) are expired from the ECR repository. | `number` | `7` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_ecr_repository_arn"></a> [ecr\_repository\_arn](#output\_ecr\_repository\_arn) | ARN of the ECR repository (for granting the application repo's CI push access). |
| <a name="output_ecr_repository_name"></a> [ecr\_repository\_name](#output\_ecr\_repository\_name) | Name of the ECR repository. |
| <a name="output_ecr_repository_url"></a> [ecr\_repository\_url](#output\_ecr\_repository\_url) | URL of the ECR repository the application publishes images to (`<account>.dkr.ecr.<region>.amazonaws.com/<name>`). |
| <a name="output_execution_role_arn"></a> [execution\_role\_arn](#output\_execution\_role\_arn) | ARN of the Lambda execution role. |
| <a name="output_execution_role_name"></a> [execution\_role\_name](#output\_execution\_role\_name) | Name of the Lambda execution role (for attaching extra inline policies outside this module). |
| <a name="output_function_arn"></a> [function\_arn](#output\_function\_arn) | ARN of the Lambda function. `null` until `image_tag` is set. |
| <a name="output_function_name"></a> [function\_name](#output\_function\_name) | Name of the Lambda function. `null` until `image_tag` is set. |
| <a name="output_image_uri"></a> [image\_uri](#output\_image\_uri) | Image URI the function runs (`<ecr_repository_url>:<image_tag>`). `null` until `image_tag` is set. |
| <a name="output_invoke_arn"></a> [invoke\_arn](#output\_invoke\_arn) | ARN API Gateway invokes the function with. `null` until `image_tag` is set. |
| <a name="output_log_group_name"></a> [log\_group\_name](#output\_log\_group\_name) | Name of the Lambda function's CloudWatch log group. |
<!-- END_TF_DOCS -->
