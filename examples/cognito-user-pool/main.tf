provider "aws" {
  region = "us-east-2"
}

module "cognito_user_pool" {
  source = "../../modules/cognito-user-pool"

  name_prefix = "example-app-prod"

  # Disposable example only; keep the default (`ACTIVE`) wherever real users live.
  deletion_protection = "INACTIVE"

  tags = {
    Project     = "example-app"
    Environment = "production"
  }
}

output "user_pool_id" {
  value = module.cognito_user_pool.user_pool_id
}

output "client_id" {
  value = module.cognito_user_pool.client_id
}

output "issuer" {
  value = module.cognito_user_pool.issuer
}
