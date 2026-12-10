data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

locals {
  name             = "${var.project_name}-${var.environment}"
  data_bucket_name = "${local.name}-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.region}-data"
}

# PostgreSQL security group

resource "aws_security_group" "postgres" {
  name        = "${local.name}-postgres-sg"
  description = "PostgreSQL access only from the application security group"
  vpc_id      = var.vpc_id

  ingress {
    description     = "PostgreSQL from application tier"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.application_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name}-postgres-sg"
  }
}

# PostgreSQL subnet group and parameter group

resource "aws_db_subnet_group" "postgres" {
  name        = "${local.name}-postgres-subnets"
  description = "Private subnets for FinSecure PostgreSQL"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name = "${local.name}-postgres-subnets"
  }
}

resource "aws_db_parameter_group" "postgres" {
  name        = "${local.name}-postgres15"
  family      = "postgres15"
  description = "FinSecure PostgreSQL 15 security parameters"

  parameter {
    name         = "rds.force_ssl"
    value        = "1"
    apply_method = "pending-reboot"
  }

  parameter {
    name         = "log_connections"
    value        = "1"
    apply_method = "immediate"
  }

  parameter {
    name         = "log_disconnections"
    value        = "1"
    apply_method = "immediate"
  }

  tags = {
    Name = "${local.name}-postgres15"
  }
}

# Private PostgreSQL database.
# Single-AZ is a documented limitation of the current account plan.

resource "aws_db_instance" "postgres" {
  identifier = "${local.name}-postgres"

  engine         = "postgres"
  engine_version = "15.20"
  instance_class = "db.t4g.micro"

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = var.kms_key_arn

  db_name  = "finsecure"
  username = "finsecureadmin"

  manage_master_user_password   = true
  master_user_secret_kms_key_id = var.kms_key_arn
  iam_database_authentication_enabled = true

  multi_az               = false
  publicly_accessible    = false
  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.postgres.id]
  parameter_group_name   = aws_db_parameter_group.postgres.name

  backup_retention_period = 1
  backup_window           = "18:00-19:00"
  maintenance_window      = "sun:19:00-sun:20:00"

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  deletion_protection        = true
  skip_final_snapshot        = false
  final_snapshot_identifier  = "${local.name}-postgres-final"

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  tags = {
    Name = "${local.name}-postgres"
    Tier = "database"
  }
}

# DynamoDB table

resource "aws_dynamodb_table" "records" {
  name         = "${local.name}-records"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "record_id"

  attribute {
    name = "record_id"
    type = "S"
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = var.kms_key_arn
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Name = "${local.name}-records"
    Tier = "data"
  }
}

# Encrypted application data S3 bucket

resource "aws_s3_bucket" "data" {
  bucket        = local.data_bucket_name
  force_destroy = false

  tags = {
    Name = "${local.name}-data"
    Tier = "data"
  }
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket = aws_s3_bucket.data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "data" {
  bucket = aws_s3_bucket.data.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }

    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_policy" "data" {
  bucket = aws_s3_bucket.data.id

  depends_on = [
    aws_s3_bucket_public_access_block.data
  ]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.data.arn,
          "${aws_s3_bucket.data.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}

# Redis security group retained for the managed Redis requirement.
# Access is restricted to the application security group.

resource "aws_security_group" "redis" {
  name        = "${local.name}-redis-sg"
  description = "Redis access only from the application security group"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Redis from application tier"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [var.application_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name}-redis-sg"
  }
}

resource "aws_elasticache_subnet_group" "redis" {
  name        = "${local.name}-redis-subnets"
  description = "Private subnets for FinSecure Redis"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name = "${local.name}-redis-subnets"
  }
}

# Managed ElastiCache replication group is intentionally not declared
# because its creation failed with InvalidCredentialsException.
# The managed Redis requirement remains a documented project deviation.
# A local Docker Redis lab was used for functional Redis testing.