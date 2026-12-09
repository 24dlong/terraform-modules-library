provider "aws" {
  region = "us-east-2"
}

module "http_api" {
  source = "../../modules/http-api"

  name_prefix          = "example-app-prod"
  lambda_function_name = "example-app-prod-api"
  lambda_invoke_arn    = "arn:aws:apigateway:us-east-2:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-2:123456789012:function:example-app-prod-api/invocations"
  domain_name          = "api.example.com"
  certificate_arn      = "arn:aws:acm:us-east-2:123456789012:certificate/00000000-0000-0000-0000-000000000000"
  hosted_zone_id       = "Z00000000000000000000"

  tags = {
    Project     = "example-app"
    Environment = "production"
  }
}

output "url" {
  value = module.http_api.url
}
