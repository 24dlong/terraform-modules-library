output "api_id" {
  description = "ID of the HTTP API."
  value       = aws_apigatewayv2_api.this.id
}

output "url" {
  description = "Base URL of the API on its custom domain."
  value       = "https://${aws_apigatewayv2_domain_name.this.domain_name}"
}

output "access_log_group_name" {
  description = "Name of the access log group."
  value       = aws_cloudwatch_log_group.access.name
}
