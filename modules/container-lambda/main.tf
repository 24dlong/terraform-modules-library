# Lambda function running a container image that serves HTTP through the
# AWS Lambda Web Adapter. It has no public entry point of its own: put one in
# front of it (the http-api module). The function only exists once `image_tag`
# is set, because Lambda cannot be created before its image has been pushed.

locals {
  function_name = "${var.name_prefix}-${var.name_suffix}"
  create_lambda = var.image_tag != null
  image_uri     = local.create_lambda ? "${aws_ecr_repository.this.repository_url}:${var.image_tag}" : null
}

resource "aws_cloudwatch_log_group" "this" {
  #checkov:skip=CKV_AWS_158:KMS encryption is opt-in via kms_key_arn; CloudWatch Logs encrypts at rest by default.
  #checkov:skip=CKV_AWS_338:Retention is intentionally short (log_retention_days, default 14) as a cost guard.
  name              = "/aws/lambda/${local.function_name}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn

  tags = merge(var.tags, {
    Name = "/aws/lambda/${local.function_name}"
  })
}

resource "aws_lambda_function" "this" {
  #checkov:skip=CKV_AWS_50:X-Ray is not used; the application exports OpenTelemetry traces.
  #checkov:skip=CKV_AWS_115:Reserved concurrency is opt-in via reserved_concurrent_executions.
  #checkov:skip=CKV_AWS_116:Invoked synchronously; a DLQ only applies to async invokes.
  #checkov:skip=CKV_AWS_117:No VPC resources to reach.
  #checkov:skip=CKV_AWS_173:Environment variables hold non-secret config only; KMS is opt-in via kms_key_arn.
  #checkov:skip=CKV_AWS_272:Code signing does not apply to container image functions.
  count = local.create_lambda ? 1 : 0

  function_name = local.function_name
  role          = aws_iam_role.this.arn
  package_type  = "Image"
  image_uri     = local.image_uri
  architectures = [var.architecture]
  memory_size   = var.memory_size
  timeout       = var.timeout
  kms_key_arn   = var.kms_key_arn

  reserved_concurrent_executions = var.reserved_concurrent_executions

  dynamic "environment" {
    for_each = length(var.environment_variables) > 0 ? [1] : []

    content {
      variables = var.environment_variables
    }
  }

  tags = merge(var.tags, {
    Name = local.function_name
  })

  depends_on = [
    aws_cloudwatch_log_group.this,
    aws_iam_role_policy.execution,
    aws_ecr_repository_policy.this,
  ]
}
