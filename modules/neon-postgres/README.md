# neon-postgres

A [Neon](https://neon.com) Postgres project for a service that runs on Lambda
outside a VPC: one project, its default branch, the application database, an
owner role for migrations and a least-privilege role for the running service.
Neon is a managed Postgres that scales to zero and resumes in under a second,
reached over the public internet with TLS and a password.

What it sets, and why:

- **A compute size cap.** `autoscaling_max_cu` (default 1) is the cost ceiling:
  a traffic spike or a scraper cannot scale the database past it. The minimum
  is 0.25 and the compute suspends when idle (Neon's 5 minutes unless
  `suspend_timeout_seconds` is set, which a Free organization refuses), so an idle
  database costs storage only.
- **Two roles.** `owner` creates the schema and runs migrations. `app` is what
  the service connects as; it owns nothing, and the migrations grant it table
  privileges, so a compromised service cannot drop a table.
- **Connection URLs never in state.** Both URLs are ephemeral values the module
  writes to Secrets Manager with a write-only argument (`secret_string_wo`),
  and the roles' passwords are not stored by the provider. The service gets the
  **pooled** URL (Lambda opens a connection per invocation); migrations get the
  **direct** one.

You create the two secrets (name, KMS key, resource policy are yours) and pass
their IDs; the module only writes values. Both are required: a `count` that depends on a
secret created in the same apply cannot be planned.

## Setup

- **API key.** The provider reads `NEON_API_KEY`. Keep it out of Terraform
  files: in CI, pass it as a masked environment variable (in this project, one
  `NEON_API_KEY=...` line in the per-environment `TERRAFORM_SECRETS` secret).
  An organization API key is enough for everything here.
- **Organization.** `org_id` is not a secret and belongs in `terraform.tfvars`.
  The Neon plan (Free or Launch) belongs to the organization, not to a project:
  upgrade the organization in the Neon console before real data lives here.
  Free suspends compute when its monthly quota runs out and restores only the
  last 6 hours; neither suits production.
- **Beta provider.** This module needs `neondatabase/neon`, the official
  successor to the archived `kislerdm/neon`, which is still a beta. Its version
  is pinned exactly because Terraform ignores pre-releases otherwise; a root
  that calls this module must declare the same `neondatabase/neon` source.
- **Terraform 1.11 or later**, for write-only arguments.

## Rotating, and leaving

- To rotate a role's password, reset it in Neon, then increase
  `secret_version` so Terraform rewrites both secrets. Write-only values cannot
  be diffed, so nothing else triggers a rewrite.
- Deleting the module deletes the project and its data. There is no
  `prevent_destroy` here because a module cannot take it as an input; put one
  on the module call in the root that owns real data.
- The service reads one URL from one secret and uses only standard Postgres, so
  moving to RDS is a `pg_dump`, a new secret value and a new URL: nothing in
  the application changes.

See [`docs/MODULE_STANDARDS.md`](../../docs/MODULE_STANDARDS.md) and
[`examples/neon-postgres`](../../examples/neon-postgres).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0, < 7.0.0 |
| <a name="requirement_neon"></a> [neon](#requirement\_neon) | 0.19.0-beta.4 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_secretsmanager_secret_version.app](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws_secretsmanager_secret_version.migrate](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [neon_project.this](https://registry.terraform.io/providers/neondatabase/neon/0.19.0-beta.4/docs/resources/project) | resource |
| [neon_role.app](https://registry.terraform.io/providers/neondatabase/neon/0.19.0-beta.4/docs/resources/role) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_app_role_name"></a> [app\_role\_name](#input\_app\_role\_name) | Least-privilege role the running service connects as. It owns nothing; the migrations grant it table privileges (the sample migration grants to a role named "app"). | `string` | `"app"` | no |
| <a name="input_app_secret_id"></a> [app\_secret\_id](#input\_app\_secret\_id) | ID or ARN of an existing Secrets Manager secret to receive the app role's pooled connection URL (use it as the service's database URL). The module writes the value with a write-only argument, so it is never in state. | `string` | n/a | yes |
| <a name="input_autoscaling_max_cu"></a> [autoscaling\_max\_cu](#input\_autoscaling\_max\_cu) | Largest compute size, in compute units. This is the cost cap: a traffic spike or a scraper cannot scale the database past it. | `number` | `1` | no |
| <a name="input_autoscaling_min_cu"></a> [autoscaling\_min\_cu](#input\_autoscaling\_min\_cu) | Smallest compute size, in compute units. | `number` | `0.25` | no |
| <a name="input_database_name"></a> [database\_name](#input\_database\_name) | Name of the application database. | `string` | `"app"` | no |
| <a name="input_history_retention_seconds"></a> [history\_retention\_seconds](#input\_history\_retention\_seconds) | Point-in-time restore window. null uses the plan's default; the maximum depends on the plan (6 hours on Free). | `number` | `null` | no |
| <a name="input_migrate_secret_id"></a> [migrate\_secret\_id](#input\_migrate\_secret\_id) | ID or ARN of an existing Secrets Manager secret to receive the owner role's direct (unpooled) connection URL, for Alembic migrations. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Neon project name (e.g. "myapp-prod"). | `string` | n/a | yes |
| <a name="input_org_id"></a> [org\_id](#input\_org\_id) | Neon organization ID (e.g. "org-cool-sea-12345678"). Not a secret. The Neon plan (Free or Launch) belongs to the organization, not the project. | `string` | n/a | yes |
| <a name="input_owner_role_name"></a> [owner\_role\_name](#input\_owner\_role\_name) | Role that owns the database and runs migrations. | `string` | `"app_owner"` | no |
| <a name="input_pg_version"></a> [pg\_version](#input\_pg\_version) | Postgres major version. | `number` | `17` | no |
| <a name="input_region_id"></a> [region\_id](#input\_region\_id) | Neon region. Keep it next to the Lambda: a query is a round trip. | `string` | `"aws-us-east-2"` | no |
| <a name="input_secret_version"></a> [secret\_version](#input\_secret\_version) | Increase to rewrite both secrets (for example after rotating a role's password). Write-only values cannot be diffed, so Terraform only rewrites them when this changes. | `number` | `1` | no |
| <a name="input_suspend_timeout_seconds"></a> [suspend\_timeout\_seconds](#input\_suspend\_timeout\_seconds) | Idle seconds before the compute suspends (scale to zero). null leaves it to Neon (5 minutes), the only value a Free organization accepts: any explicit value fails with HTTP 412. -1 never suspends and needs a paid plan. | `number` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_app_role_name"></a> [app\_role\_name](#output\_app\_role\_name) | Role the running service connects as. |
| <a name="output_branch_id"></a> [branch\_id](#output\_branch\_id) | ID of the project's default branch. |
| <a name="output_database_name"></a> [database\_name](#output\_database\_name) | Name of the application database. |
| <a name="output_host"></a> [host](#output\_host) | Direct (unpooled) host name of the primary compute. |
| <a name="output_host_pooler"></a> [host\_pooler](#output\_host\_pooler) | Pooled host name of the primary compute. |
| <a name="output_owner_role_name"></a> [owner\_role\_name](#output\_owner\_role\_name) | Role that owns the database and runs migrations. |
| <a name="output_project_id"></a> [project\_id](#output\_project\_id) | Neon project ID. |
<!-- END_TF_DOCS -->
