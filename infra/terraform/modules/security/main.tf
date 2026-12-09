
data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  account_id  = data.aws_caller_identity.current.account_id
  region      = data.aws_region.current.region

  audit_bucket_name = "${local.name_prefix}-${local.account_id}-${local.region}-audit"
  logs_bucket_name  = "${local.name_prefix}-${local.account_id}-${local.region}-s3-logs"
}

# ------------------------------------------------------------
# KMS customer-managed encryption key
# ------------------------------------------------------------

data "aws_iam_policy_document" "kms_key" {
  statement {
    sid    = "EnableAccountIAMPermissions"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }
}

resource "aws_kms_key" "finsecure" {
  description             = "FinSecure ${var.environment} encryption key"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.kms_key.json

  tags = {
    Name = "${local.name_prefix}-kms-key"
  }
}

resource "aws_kms_alias" "finsecure" {
  name          = "alias/${local.name_prefix}-key"
  target_key_id = aws_kms_key.finsecure.key_id
}

# ------------------------------------------------------------
# Secrets Manager - secret metadata only
# ------------------------------------------------------------

resource "aws_secretsmanager_secret" "application" {
  name                    = "${local.name_prefix}/application/demo"
  description             = "Synthetic development-only application secret"
  kms_key_id              = aws_kms_key.finsecure.arn
  recovery_window_in_days = 7

  tags = {
    Name = "${local.name_prefix}-application-secret"
  }
}

# ------------------------------------------------------------
# IAM permission boundary
# ------------------------------------------------------------

data "aws_iam_policy_document" "application_boundary" {
  statement {
    sid    = "AllowApplicationSecretRead"
    effect = "Allow"

    actions = [
      "secretsmanager:DescribeSecret",
      "secretsmanager:GetSecretValue"
    ]

    resources = [aws_secretsmanager_secret.application.arn]
  }

  statement {
    sid    = "AllowDecryptForApplicationSecret"
    effect = "Allow"

    actions = [
      "kms:Decrypt",
      "kms:DescribeKey"
    ]

    resources = [aws_kms_key.finsecure.arn]
  }

  statement {
    sid    = "AllowBasicApplicationLogging"
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogStreams"
    ]

    resources = [
      "arn:aws:logs:${local.region}:${local.account_id}:log-group:/aws/finsecure/*"
    ]
  }
}

resource "aws_iam_policy" "application_boundary" {
  name        = "${local.name_prefix}-application-boundary"
  description = "Permission boundary for the FinSecure application role"
  policy      = data.aws_iam_policy_document.application_boundary.json
}

# ------------------------------------------------------------
# IAM application role and least-privilege policy
# ------------------------------------------------------------

data "aws_iam_policy_document" "application_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "application" {
  name                 = "${local.name_prefix}-application-role"
  description          = "Least-privilege EC2 application role"
  assume_role_policy   = data.aws_iam_policy_document.application_assume_role.json
  permissions_boundary = aws_iam_policy.application_boundary.arn

  tags = {
    Name = "${local.name_prefix}-application-role"
  }
}

data "aws_iam_policy_document" "application_access" {
  statement {
    sid    = "ReadApplicationSecret"
    effect = "Allow"

    actions = [
      "secretsmanager:DescribeSecret",
      "secretsmanager:GetSecretValue"
    ]

    resources = [aws_secretsmanager_secret.application.arn]
  }

  statement {
    sid    = "DecryptApplicationSecret"
    effect = "Allow"

    actions = [
      "kms:Decrypt",
      "kms:DescribeKey"
    ]

    resources = [aws_kms_key.finsecure.arn]
  }
}

resource "aws_iam_role_policy" "application" {
  name   = "${local.name_prefix}-application-policy"
  role   = aws_iam_role.application.id
  policy = data.aws_iam_policy_document.application_access.json
}

# ------------------------------------------------------------
# S3 audit and access-logs buckets
# ------------------------------------------------------------

resource "aws_s3_bucket" "audit" {
  bucket        = local.audit_bucket_name
  force_destroy = false

  tags = {
    Name = "${local.name_prefix}-audit"
  }
}

resource "aws_s3_bucket" "access_logs" {
  bucket        = local.logs_bucket_name
  force_destroy = false

  tags = {
    Name = "${local.name_prefix}-s3-access-logs"
  }
}

# ------------------------------------------------------------
# Block public access
# ------------------------------------------------------------

resource "aws_s3_bucket_public_access_block" "audit" {
  bucket                  = aws_s3_bucket.audit.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "access_logs" {
  bucket                  = aws_s3_bucket.access_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ------------------------------------------------------------
# Object ownership
# Audit bucket: ACLs disabled
# Access-logs bucket: ACLs enabled for S3 Log Delivery
# ------------------------------------------------------------

resource "aws_s3_bucket_ownership_controls" "audit" {
  bucket = aws_s3_bucket.audit.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_ownership_controls" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# S3 server access logging requires Log Delivery ACL permissions.
resource "aws_s3_bucket_acl" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id
  acl    = "private"

  depends_on = [
    aws_s3_bucket_ownership_controls.access_logs
  ]
}

# ------------------------------------------------------------
# S3 encryption
# ------------------------------------------------------------

resource "aws_s3_bucket_server_side_encryption_configuration" "audit" {
  bucket = aws_s3_bucket.audit.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# ------------------------------------------------------------
# S3 versioning
# ------------------------------------------------------------

resource "aws_s3_bucket_versioning" "audit" {
  bucket = aws_s3_bucket.audit.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

# ------------------------------------------------------------
# Audit bucket policy: CloudTrail and AWS Config
# ------------------------------------------------------------

data "aws_iam_policy_document" "audit_bucket" {
  statement {
    sid    = "AllowCloudTrailBucketAclCheck"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.audit.arn]
  }

  statement {
    sid    = "AllowCloudTrailWrite"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions = ["s3:PutObject"]

    resources = [
      "${aws_s3_bucket.audit.arn}/cloudtrail/AWSLogs/${local.account_id}/*"
    ]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }

  statement {
    sid    = "AllowConfigBucketAclCheck"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }

    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.audit.arn]
  }

  statement {
    sid    = "AllowConfigBucketLocation"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }

    actions   = ["s3:GetBucketLocation"]
    resources = [aws_s3_bucket.audit.arn]
  }

  statement {
    sid    = "AllowConfigWrite"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }

    actions = ["s3:PutObject"]

    resources = [
      "${aws_s3_bucket.audit.arn}/AWSLogs/${local.account_id}/Config/*"
    ]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }

  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.audit.arn,
      "${aws_s3_bucket.audit.arn}/*"
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "audit" {
  bucket = aws_s3_bucket.audit.id
  policy = data.aws_iam_policy_document.audit_bucket.json

  depends_on = [
    aws_s3_bucket_public_access_block.audit,
    aws_s3_bucket_ownership_controls.audit
  ]
}

# ------------------------------------------------------------
# S3 access-logs bucket policy
# ------------------------------------------------------------

data "aws_iam_policy_document" "access_logs_bucket" {
  statement {
    sid    = "AllowS3ServerAccessLogs"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["logging.s3.amazonaws.com"]
    }

    actions = ["s3:PutObject"]

    resources = [
      "${aws_s3_bucket.access_logs.arn}/*"
    ]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = [aws_s3_bucket.audit.arn]
    }
  }

  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.access_logs.arn,
      "${aws_s3_bucket.access_logs.arn}/*"
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id
  policy = data.aws_iam_policy_document.access_logs_bucket.json

  depends_on = [
    aws_s3_bucket_public_access_block.access_logs,
    aws_s3_bucket_ownership_controls.access_logs,
    aws_s3_bucket_acl.access_logs
  ]
}

# ------------------------------------------------------------
# S3 server access logging
# ------------------------------------------------------------

resource "aws_s3_bucket_logging" "audit" {
  bucket        = aws_s3_bucket.audit.id
  target_bucket = aws_s3_bucket.access_logs.id
  target_prefix = "s3-access/${local.account_id}/"

  depends_on = [
    aws_s3_bucket_policy.access_logs,
    aws_s3_bucket_server_side_encryption_configuration.audit,
    aws_s3_bucket_server_side_encryption_configuration.access_logs
  ]
}

# ------------------------------------------------------------
# CloudTrail management-event trail
# ------------------------------------------------------------

resource "aws_cloudtrail" "management" {
  name                          = "${local.name_prefix}-management-trail"
  s3_bucket_name                = aws_s3_bucket.audit.id
  s3_key_prefix                 = "cloudtrail"
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_logging                = true
  enable_log_file_validation    = true

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  depends_on = [
    aws_s3_bucket_policy.audit
  ]

  tags = {
    Name = "${local.name_prefix}-management-trail"
  }
}

# ------------------------------------------------------------
# AWS Config service role
# ------------------------------------------------------------

data "aws_iam_policy_document" "config_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "config" {
  name               = "${local.name_prefix}-config-role"
  assume_role_policy = data.aws_iam_policy_document.config_assume_role.json

  tags = {
    Name = "${local.name_prefix}-config-role"
  }
}

resource "aws_iam_role_policy_attachment" "config" {
  role       = aws_iam_role.config.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
}

# ------------------------------------------------------------
# AWS Config recorder
# ------------------------------------------------------------

resource "aws_config_configuration_recorder" "main" {
  name     = "${local.name_prefix}-configuration-recorder"
  role_arn = aws_iam_role.config.arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = true
  }

  depends_on = [
    aws_iam_role_policy_attachment.config
  ]
}

# No custom prefix: AWS Config writes to AWSLogs/account/Config.
resource "aws_config_delivery_channel" "main" {
  name           = "${local.name_prefix}-configuration-channel"
  s3_bucket_name = aws_s3_bucket.audit.id

  depends_on = [
    aws_s3_bucket_policy.audit,
    aws_config_configuration_recorder.main
  ]
}

resource "aws_config_configuration_recorder_status" "main" {
  name       = aws_config_configuration_recorder.main.name
  is_enabled = true

  depends_on = [
    aws_config_delivery_channel.main
  ]
}
