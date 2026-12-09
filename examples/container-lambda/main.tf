provider "aws" {
  region = "us-east-2"
}

variable "image_tag" {
  description = "Tag of an image already pushed to the example ECR repository. Leave null for the first apply."
  type        = string
  default     = null
}

module "container_lambda" {
  source = "../../modules/container-lambda"

  name_prefix = "example-app-prod"
  image_tag   = var.image_tag

  # Disposable example only; keep false wherever real images live.
  force_delete = true

  tags = {
    Project     = "example-app"
    Environment = "production"
  }
}

output "ecr_repository_url" {
  value = module.container_lambda.ecr_repository_url
}
