variable "name_prefix" {
  description = "Prefix used to name every resource (e.g. \"myapp-prod\"). The pool is \"<name_prefix>-users\" and the app client \"<name_prefix>-client\"."
  type        = string
}

variable "tags" {
  description = "Common tags merged into every resource created by this module."
  type        = map(string)
  default     = {}
}

variable "user_pool_tier" {
  description = <<-EOT
    Cognito feature plan. `LITE` covers email and password sign-in, refresh and
    token revocation at the lowest per-user price; `ESSENTIALS` and `PLUS`
    cost more per monthly active user and add features this module does not
    configure.
  EOT
  type        = string
  default     = "LITE"

  validation {
    condition     = contains(["LITE", "ESSENTIALS", "PLUS"], var.user_pool_tier)
    error_message = "user_pool_tier must be \"LITE\", \"ESSENTIALS\" or \"PLUS\"."
  }
}

variable "deletion_protection" {
  description = "Whether the pool refuses deletion (`ACTIVE`) or not (`INACTIVE`). Keep `ACTIVE` wherever real users live: deleting a pool deletes every account in it."
  type        = string
  default     = "ACTIVE"

  validation {
    condition     = contains(["ACTIVE", "INACTIVE"], var.deletion_protection)
    error_message = "deletion_protection must be \"ACTIVE\" or \"INACTIVE\"."
  }
}

variable "password_minimum_length" {
  description = "Minimum password length."
  type        = number
  default     = 10

  validation {
    condition     = var.password_minimum_length >= 8 && var.password_minimum_length <= 99
    error_message = "password_minimum_length must be between 8 and 99."
  }
}

variable "access_token_validity_minutes" {
  description = "Lifetime of an access token, in minutes. Short, because a revoked refresh token cannot recall an access token that is already out."
  type        = number
  default     = 15

  validation {
    condition     = var.access_token_validity_minutes >= 5 && var.access_token_validity_minutes <= 1440
    error_message = "access_token_validity_minutes must be between 5 and 1440."
  }
}

variable "id_token_validity_minutes" {
  description = "Lifetime of an ID token, in minutes."
  type        = number
  default     = 15

  validation {
    condition     = var.id_token_validity_minutes >= 5 && var.id_token_validity_minutes <= 1440
    error_message = "id_token_validity_minutes must be between 5 and 1440."
  }
}

variable "refresh_token_validity_days" {
  description = "Lifetime of a refresh token, in days: how long a session lasts without signing in again."
  type        = number
  default     = 30

  validation {
    condition     = var.refresh_token_validity_days >= 1 && var.refresh_token_validity_days <= 3650
    error_message = "refresh_token_validity_days must be between 1 and 3650."
  }
}

variable "writable_attributes" {
  description = <<-EOT
    Attributes a user may set through the app client. Leaves out `email_verified`,
    `phone_number_verified`, `sub` and `updated_at`, so a caller cannot mark their
    own address verified even if the application forgets to forbid it.
  EOT
  type        = list(string)
  default = [
    "email",
    "name",
    "given_name",
    "family_name",
    "middle_name",
    "nickname",
    "preferred_username",
    "picture",
    "profile",
    "website",
    "gender",
    "birthdate",
    "zoneinfo",
    "locale",
    "phone_number",
    "address",
  ]
}

variable "ses_email_arn" {
  description = <<-EOT
    ARN of a verified SES identity to send verification and reset emails from.
    `null` uses Cognito's default sender, which is limited to 50 emails a day and
    sends from a no-reply address: fine for development, not for launch.
  EOT
  type        = string
  default     = null
}
