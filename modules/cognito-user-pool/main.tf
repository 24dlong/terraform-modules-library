# One user pool and one public app client, for an application whose own backend
# signs users in on their behalf (a client with no secret, called from a server
# that keeps the tokens). Users sign in with their email address.

resource "aws_cognito_user_pool" "this" {
  name           = "${var.name_prefix}-users"
  user_pool_tier = var.user_pool_tier

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]
  deletion_protection      = var.deletion_protection
  mfa_configuration        = "OFF"

  username_configuration {
    case_sensitive = false
  }

  password_policy {
    minimum_length                   = var.password_minimum_length
    require_lowercase                = true
    require_uppercase                = true
    require_numbers                  = true
    require_symbols                  = true
    temporary_password_validity_days = 7
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  email_configuration {
    email_sending_account = var.ses_email_arn == null ? "COGNITO_DEFAULT" : "DEVELOPER"
    source_arn            = var.ses_email_arn
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-users"
  })
}

resource "aws_cognito_user_pool_client" "this" {
  name         = "${var.name_prefix}-client"
  user_pool_id = aws_cognito_user_pool.this.id

  # The application's backend is the only caller and cannot hold a client secret
  # in a browser or phone, so the client is public.
  generate_secret = false

  # Password sign-in and refresh only: no SRP, no admin flows, no custom auth.
  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
  ]

  # Sign-in and password reset answer the same for a missing account as a wrong
  # password, so the endpoints cannot be used to list who has an account.
  prevent_user_existence_errors = "ENABLED"

  # Lets the application sign a user out by revoking the refresh token.
  enable_token_revocation = true

  supported_identity_providers = ["COGNITO"]

  access_token_validity  = var.access_token_validity_minutes
  id_token_validity      = var.id_token_validity_minutes
  refresh_token_validity = var.refresh_token_validity_days

  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }

  write_attributes = var.writable_attributes
}
