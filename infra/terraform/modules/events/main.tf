
locals {
  name = "${var.project_name}-${var.environment}-day8"
}

# Dead-letter queue

resource "aws_sqs_queue" "transactions_dlq" {
  name                      = "${local.name}-transactions-dlq"
  message_retention_seconds = 1209600
  sqs_managed_sse_enabled   = true

  tags = {
    Name        = "${local.name}-transactions-dlq"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Main transaction event queue

resource "aws_sqs_queue" "transactions" {
  name                       = "${local.name}-transactions"
  visibility_timeout_seconds = 180
  message_retention_seconds  = 345600
  sqs_managed_sse_enabled    = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.transactions_dlq.arn
    maxReceiveCount     = 3
  })

  tags = {
    Name        = "${local.name}-transactions"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Lambda execution role

resource "aws_iam_role" "processor" {
  name = "${local.name}-processor-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${local.name}-processor-role"
  }
}

# Dedicated Lambda log group

resource "aws_cloudwatch_log_group" "processor" {
  name              = "/aws/lambda/${local.name}-processor"
  retention_in_days = 7

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}

# Least-privilege permissions:
# - Write processed event records to the existing DynamoDB table.
# - Use the existing application KMS key for DynamoDB encryption.
# - Consume messages from the Day 8 source queue.
# - Write logs to the dedicated CloudWatch log group.

resource "aws_iam_role_policy" "processor" {
  name = "${local.name}-processor-policy"
  role = aws_iam_role.processor.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "WriteEventRecords"
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem"
        ]
        Resource = var.dynamodb_table_arn
      },
      {
        Sid    = "UseApplicationKmsKeyForDynamoDB"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey"
        ]
        Resource = var.kms_key_arn
      },
      {
        Sid    = "ConsumeTransactionQueue"
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = aws_sqs_queue.transactions.arn
      },
      {
        Sid    = "WriteXRayTraces"
        Effect = "Allow"
        Action = [
          "xray:PutTraceSegments",
          "xray:PutTelemetryRecords"
        ]
        Resource = "*"
      },
      {
        Sid    = "WriteLambdaLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.processor.arn}:*"
      }
    ]
  })
}

# Event processor Lambda

resource "aws_lambda_function" "processor" {
  function_name = "${local.name}-processor"
  description   = "Processes synthetic FinSecure banking transaction events"
  role          = aws_iam_role.processor.arn

  runtime = "python3.14"
  handler = "handler.lambda_handler"

  filename         = "${path.module}/../../../lambda/day08/function.zip"
  source_code_hash = filebase64sha256("${path.module}/../../../lambda/day08/function.zip")

  timeout     = 30
  memory_size = 128

  tracing_config {
    mode = "Active"
  }

  environment {
    variables = {
      TABLE_NAME = var.dynamodb_table_name
    }
  }

  depends_on = [
    aws_iam_role_policy.processor,
    aws_cloudwatch_log_group.processor
  ]

  tags = {
    Name        = "${local.name}-processor"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Poll one message at a time.
# Failed messages are retried by SQS and eventually sent to the DLQ.

resource "aws_lambda_event_source_mapping" "transactions" {
  event_source_arn = aws_sqs_queue.transactions.arn
  function_name    = aws_lambda_function.processor.arn

  batch_size                         = 1
  maximum_batching_window_in_seconds = 0
  enabled                            = true

  depends_on = [
    aws_iam_role_policy.processor
  ]
}
