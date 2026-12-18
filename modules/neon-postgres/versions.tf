terraform {
  # 1.11: write-only arguments (`secret_string_wo`), which keep the database
  # passwords out of state. Ephemeral resources need 1.10.
  required_version = ">= 1.11, < 2.0.0"

  required_providers {
    neon = {
      source = "neondatabase/neon"
      # The one exact pin in this repository. Terraform never selects a
      # pre-release unless the constraint names it exactly, and the official
      # provider (successor to the archived kislerdm/neon) is in beta.
      # Loosen to a range when 1.0 ships.
      version = "0.19.0-beta.4"
    }
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0.0"
    }
  }
}
