terraform {
  required_providers {
    neon = {
      source  = "neondatabase/neon"
      version = "0.19.0-beta.4"
    }
  }
}

provider "aws" {
  region = "us-east-2"
}

# Reads NEON_API_KEY from the environment.
provider "neon" {}

# The secrets are created here and hold nothing but the value the module
# writes; the service reads one of them at startup.
resource "aws_secretsmanager_secret" "database_url" {
  # checkov:skip=CKV_AWS_149:Example only; use a customer-managed key (kms_key_id) in the real root.
  # checkov:skip=CKV2_AWS_57:The value is a Neon-issued password, rotated by resetting the role and bumping secret_version, not by a Lambda rotation.
  name                    = "example-app-prod/database-url"
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret" "database_url_migrate" {
  # checkov:skip=CKV_AWS_149:Example only; use a customer-managed key (kms_key_id) in the real root.
  # checkov:skip=CKV2_AWS_57:The value is a Neon-issued password, rotated by resetting the role and bumping secret_version, not by a Lambda rotation.
  name                    = "example-app-prod/database-url-migrate"
  recovery_window_in_days = 7
}

module "neon_postgres" {
  source = "../../modules/neon-postgres"

  name   = "example-app-prod"
  org_id = "org-cool-sea-12345678"

  app_secret_id     = aws_secretsmanager_secret.database_url.id
  migrate_secret_id = aws_secretsmanager_secret.database_url_migrate.id
}

output "project_id" {
  value = module.neon_postgres.project_id
}

output "host_pooler" {
  value = module.neon_postgres.host_pooler
}
