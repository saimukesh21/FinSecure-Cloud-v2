data "aws_caller_identity" "telemetry" {}

locals {
  telemetry_oidc_issuer = "oidc.eks.ap-south-2.amazonaws.com/id/28B30CB5A9E7DDF69FF4D5DB49672213"
  telemetry_role_name   = "finsecure-cloud-dev-api-telemetry-role"
}

resource "aws_iam_role" "api_telemetry" {
  name        = local.telemetry_role_name
  description = "IRSA role for FinSecure API OpenTelemetry traces and logs"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = "arn:aws:iam::${data.aws_caller_identity.telemetry.account_id}:oidc-provider/${local.telemetry_oidc_issuer}"
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.telemetry_oidc_issuer}:aud" = "sts.amazonaws.com"
          "${local.telemetry_oidc_issuer}:sub" = "system:serviceaccount:finsecure-dev:finsecure-api"
        }
      }
    }]
  })

  tags = {
    Name        = local.telemetry_role_name
    Project     = "finsecure-cloud"
    Environment = "dev"
    Purpose     = "day11-observability"
  }
}

resource "aws_iam_role_policy" "api_telemetry" {
  name = "finsecure-cloud-dev-api-telemetry-policy"
  role = aws_iam_role.api_telemetry.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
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
        Sid    = "WriteApplicationAndTraceLogs"
        Effect = "Allow"
        Action = [
          "logs:PutLogEvents"
        ]
        Resource = [
          "arn:aws:logs:ap-south-2:${data.aws_caller_identity.telemetry.account_id}:log-group:/aws/eks/finsecure-cloud-dev/application:log-stream:finsecure-api",
          "arn:aws:logs:ap-south-2:${data.aws_caller_identity.telemetry.account_id}:log-group:/aws/eks/finsecure-cloud-dev/traces:log-stream:finsecure-api"
        ]
      }
    ]
  })
}
