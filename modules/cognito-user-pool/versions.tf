terraform {
  required_version = ">= 1.9, < 2.0.0"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # 6.x: the `user_pool_tier` argument (Lite, Essentials, Plus).
      version = ">= 6.0, < 7.0.0"
    }
  }
}
