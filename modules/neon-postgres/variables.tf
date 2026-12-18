variable "name" {
  description = "Neon project name (e.g. \"myapp-prod\")."
  type        = string
}

variable "org_id" {
  description = "Neon organization ID (e.g. \"org-cool-sea-12345678\"). Not a secret. The Neon plan (Free or Launch) belongs to the organization, not the project."
  type        = string
}

variable "region_id" {
  description = "Neon region. Keep it next to the Lambda: a query is a round trip."
  type        = string
  default     = "aws-us-east-2"
}

variable "pg_version" {
  description = "Postgres major version."
  type        = number
  default     = 17
}

variable "database_name" {
  description = "Name of the application database."
  type        = string
  default     = "app"
}

variable "owner_role_name" {
  description = "Role that owns the database and runs migrations."
  type        = string
  default     = "app_owner"
}

variable "app_role_name" {
  description = "Least-privilege role the running service connects as. It owns nothing; the migrations grant it table privileges (the sample migration grants to a role named \"app\")."
  type        = string
  default     = "app"
}

variable "autoscaling_min_cu" {
  description = "Smallest compute size, in compute units."
  type        = number
  default     = 0.25
}

variable "autoscaling_max_cu" {
  description = "Largest compute size, in compute units. This is the cost cap: a traffic spike or a scraper cannot scale the database past it."
  type        = number
  default     = 1
}

variable "suspend_timeout_seconds" {
  description = "Idle seconds before the compute suspends (scale to zero). null leaves it to Neon (5 minutes), the only value a Free organization accepts: any explicit value fails with HTTP 412. -1 never suspends and needs a paid plan."
  type        = number
  default     = null
}

variable "history_retention_seconds" {
  description = "Point-in-time restore window. null uses the plan's default; the maximum depends on the plan (6 hours on Free)."
  type        = number
  default     = null
}

variable "app_secret_id" {
  description = "ID or ARN of an existing Secrets Manager secret to receive the app role's pooled connection URL (use it as the service's database URL). The module writes the value with a write-only argument, so it is never in state."
  type        = string
}

variable "migrate_secret_id" {
  description = "ID or ARN of an existing Secrets Manager secret to receive the owner role's direct (unpooled) connection URL, for Alembic migrations."
  type        = string
}

variable "secret_version" {
  description = "Increase to rewrite both secrets (for example after rotating a role's password). Write-only values cannot be diffed, so Terraform only rewrites them when this changes."
  type        = number
  default     = 1
}
