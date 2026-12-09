variable "name_prefix" {
  description = "Name of the API, and the suffix of its access log group."
  type        = string
}

variable "tags" {
  description = "Common tags merged into every resource created by this module."
  type        = map(string)
  default     = {}
}

variable "lambda_function_name" {
  description = "Name of the function every request goes to."
  type        = string
}

variable "lambda_invoke_arn" {
  description = "Invoke ARN of that function."
  type        = string
}

variable "domain_name" {
  description = "Custom domain of the API (e.g. \"api.example.com\")."
  type        = string
}

variable "certificate_arn" {
  description = "ARN of an ISSUED ACM certificate covering domain_name, in the API's own region."
  type        = string
}

variable "hosted_zone_id" {
  description = "ID of the public Route 53 hosted zone that holds domain_name."
  type        = string
}

variable "throttling_rate_limit" {
  description = "Steady-state requests per second across the API. Requests over it get 429."
  type        = number
  default     = 50
}

variable "throttling_burst_limit" {
  description = "Requests the API accepts in a burst above the rate."
  type        = number
  default     = 100
}

variable "log_retention_days" {
  description = "Days to keep access logs. Must be a value CloudWatch Logs accepts."
  type        = number
  default     = 14

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.log_retention_days)
    error_message = "log_retention_days must be a CloudWatch Logs retention value (1, 3, 5, 7, 14, 30, ... 3653)."
  }
}
