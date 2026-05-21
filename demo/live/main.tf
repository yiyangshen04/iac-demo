# =============================================================================
# topic8_presentation/demo/fixed/main.tf
#
# The "red -> green" version of bad/main.tf. Every BAD #N from the original
# has been corrected — five changes, one per resource. Diff it line-by-line
# against bad/main.tf to see exactly what moved.
# =============================================================================

terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

# FIXED #1 — region is on the organization's allowlist.
provider "aws" {
  region = "us-west-2"
}

# -----------------------------------------------------------------------------
# S3 bucket — now carries the required owner + env tags
# -----------------------------------------------------------------------------

# FIXED #2 — tagged with owner + env (satisfies tagging.rego).
resource "aws_s3_bucket" "user_uploads" {
  bucket = "topic8-demo-user-uploads-fixed"
  tags = {
    owner = "platform-team"
    env   = "demo"
  }
}

# -----------------------------------------------------------------------------
# Security group — SSH restricted to the corporate /8
# -----------------------------------------------------------------------------

# FIXED #3 — ingress is now limited to an internal CIDR range.
resource "aws_security_group" "web" {
  name        = "web-sg"
  description = "Demo SG with corrected ingress"
  tags = {
    owner = "platform-team"
    env   = "demo"
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }
}

# -----------------------------------------------------------------------------
# RDS database — encrypted at rest
# -----------------------------------------------------------------------------

variable "db_password" {
  type      = string
  sensitive = true
}

# FIXED #4 — storage_encrypted = true.
resource "aws_db_instance" "main" {
  identifier          = "topic8-demo-fixed"
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  storage_encrypted   = true
  publicly_accessible = false
  username            = "admin"
  password            = var.db_password
  skip_final_snapshot = true
  tags = {
    owner = "platform-team"
    env   = "demo"
  }
}

# -----------------------------------------------------------------------------
# IAM policy — scoped to a single bucket, a single action
# -----------------------------------------------------------------------------

# FIXED #5 — narrow Action AND narrow Resource. The exact opposite of the
# pattern that bit Capital One.
resource "aws_iam_policy" "admin_everything" {
  name = "admin-everything-bad"
  tags = {
    owner = "platform-team"
    env   = "demo"
  }
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject"]
      Resource = ["${aws_s3_bucket.user_uploads.arn}/uploads/*"]
    }]
  })
}
