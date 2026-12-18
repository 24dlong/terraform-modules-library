# The project creates its default branch, the application database and the
# owner role. The compute is the project's primary one: its size and idle
# timeout are set here, so there is no separate endpoint to manage.
resource "neon_project" "this" {
  name      = var.name
  org_id    = var.org_id
  region_id = var.region_id

  pg_version    = var.pg_version
  database_name = var.database_name
  database_user = var.owner_role_name

  autoscaling_limit_min_cu  = var.autoscaling_min_cu
  autoscaling_limit_max_cu  = var.autoscaling_max_cu
  suspend_timeout_seconds   = var.suspend_timeout_seconds
  history_retention_seconds = var.history_retention_seconds
}

# Roles are created through the branch's read-write compute.
resource "neon_role" "app" {
  project_id = neon_project.this.id
  branch_id  = neon_project.this.branch.id
  name       = var.app_role_name
}

# Passwords and connection URLs are ephemeral: read at apply time, never
# written to state or to an output.
ephemeral "neon_connection_uri" "app" {
  project_id = neon_project.this.id
  branch_id  = neon_project.this.branch.id
  database   = var.database_name
  role       = neon_role.app.name
}

ephemeral "neon_connection_uri" "owner" {
  project_id = neon_project.this.id
  branch_id  = neon_project.this.branch.id
  database   = var.database_name
  role       = var.owner_role_name
}

# The service uses the pooled endpoint (PgBouncer, transaction mode): Lambda
# opens a connection per invocation.
resource "aws_secretsmanager_secret_version" "app" {
  secret_id                = var.app_secret_id
  secret_string_wo         = ephemeral.neon_connection_uri.app.uri_pooler
  secret_string_wo_version = var.secret_version
}

# Migrations use the direct endpoint: session-level features need it.
resource "aws_secretsmanager_secret_version" "migrate" {
  secret_id                = var.migrate_secret_id
  secret_string_wo         = ephemeral.neon_connection_uri.owner.uri
  secret_string_wo_version = var.secret_version
}
