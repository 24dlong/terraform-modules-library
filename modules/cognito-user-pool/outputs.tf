output "user_pool_id" {
  description = "ID of the user pool (e.g. `us-east-2_AbCdEfGhI`)."
  value       = aws_cognito_user_pool.this.id
}

output "user_pool_arn" {
  description = "ARN of the user pool."
  value       = aws_cognito_user_pool.this.arn
}

output "client_id" {
  description = "ID of the public app client the application signs users in with."
  value       = aws_cognito_user_pool_client.this.id
}

output "issuer" {
  description = "The `iss` claim of the pool's tokens. Its `/.well-known/jwks.json` holds the keys that verify them."
  value       = "https://${aws_cognito_user_pool.this.endpoint}"
}
