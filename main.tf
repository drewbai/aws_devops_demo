terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region to deploy to"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project/name prefix for resources"
  type        = string
  default     = "aws-devops-demo"
}

# Useful data for ARNs
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# IAM role for Lambda (least privilege: basic logging)
resource "aws_iam_role" "lambda_exec_role" {
  name = "${var.project}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = { Service = "lambda.amazonaws.com" }
        Action   = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    project = var.project
  }
}

# Attach AWS managed policy for CloudWatch Logs
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda function
resource "aws_lambda_function" "hello" {
  function_name = "${var.project}-hello"
  role          = aws_iam_role.lambda_exec_role.arn
  handler       = "lambda_function.handler"
  runtime       = "python3.12"
  filename      = "${path.module}/build/lambda.zip" # created externally via commands

  source_code_hash = filebase64sha256("${path.module}/build/lambda.zip")

  memory_size = 128
  timeout     = 5

  environment {
    variables = {
      LOG_LEVEL    = "INFO"
      SERVICE_NAME = var.project
    }
  }

  tags = {
    project = var.project
  }
}

# HTTP API (API Gateway v2)
resource "aws_apigatewayv2_api" "http_api" {
  name          = "${var.project}-http-api"
  protocol_type = "HTTP"

  tags = {
    project = var.project
  }
}

# Lambda proxy integration
resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id                 = aws_apigatewayv2_api.http_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.hello.invoke_arn
  payload_format_version = "2.0"
}

# Route: GET /hello
resource "aws_apigatewayv2_route" "hello_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "GET /hello"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

# Default stage with auto deploy
resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_access_logs.arn
    format          = jsonencode({
      requestId  = "$context.requestId",
      ip         = "$context.identity.sourceIp",
      requestTime= "$context.requestTime",
      httpMethod = "$context.httpMethod",
      routeKey   = "$context.routeKey",
      status     = "$context.status",
      protocol   = "$context.protocol",
      responseLength = "$context.responseLength"
    })
  }

  tags = {
    project = var.project
  }
}

# Log group for API access logs
resource "aws_cloudwatch_log_group" "api_access_logs" {
  name              = "/aws/apigw/${var.project}-http-api"
  retention_in_days = 14

  tags = {
    project = var.project
  }
}

# Allow API Gateway to invoke the Lambda (least privilege for route)
resource "aws_lambda_permission" "apigw_invoke" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.hello.function_name
  principal     = "apigateway.amazonaws.com"

  # arn:aws:execute-api:region:account:api-id/*/GET/hello
  source_arn = format(
    "arn:aws:execute-api:%s:%s:%s/*/GET/hello",
    data.aws_region.current.name,
    data.aws_caller_identity.current.account_id,
    aws_apigatewayv2_api.http_api.id
  )

  depends_on = [aws_apigatewayv2_route.hello_route]
}

# Output base invoke URL (no stage path because $default stage)
output "api_endpoint" {
  description = "Base URL for the HTTP API"
  value       = aws_apigatewayv2_stage.default.invoke_url
}
