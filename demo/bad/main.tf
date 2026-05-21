# =============================================================================
# topic8_presentation/demo/bad/main.tf
#
# A deliberately-misconfigured Terraform file for the IaC-Testing live demo.
# Kept intentionally small: exactly FIVE issues, one per resource, so each is
# a clean single-line (or single-block) fix you can make by hand on stage.
# Every block marked `# BAD #N` triggers a real Checkov check or a custom
# Conftest (Rego) policy when scanned.
#
# DO NOT DEPLOY.  DO NOT COPY-PASTE INTO PRODUCTION.
# =============================================================================

terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

# BAD #1 — region is NOT on the organization's allowlist (us-west-2 only).
#   Caught by:  policy/region.rego  (custom Conftest rule)
provider "aws" {
  region = "eu-west-3"
}

# -----------------------------------------------------------------------------
# S3 bucket — missing the organization's required tags
# -----------------------------------------------------------------------------

# BAD #2 — no `owner` / `env` tags.  (The only resource here without tags.)
#   Caught by:  policy/tagging.rego  (custom Conftest rule)
resource "aws_s3_bucket" "user_uploads" {
  bucket = "topic8-demo-user-uploads-bad"
}

# -----------------------------------------------------------------------------
# Security group — SSH open to the entire internet
# -----------------------------------------------------------------------------

# BAD #3 — port 22 ingress from 0.0.0.0/0 (the Internet).
#   Caught by:  CKV_AWS_24
resource "aws_security_group" "web" {
  name        = "web-sg"
  description = "Demo SG with intentional ingress misconfig"
  tags = {
    owner = "platform-team"
    env   = "demo"
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# -----------------------------------------------------------------------------
# RDS database — unencrypted at rest
# -----------------------------------------------------------------------------

variable "db_password" {
  type      = string
  sensitive = true
}

# BAD #4 — storage_encrypted = false.
#   Caught by:  CKV_AWS_16
resource "aws_db_instance" "main" {
  identifier          = "topic8-demo-bad"
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  storage_encrypted   = false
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
# IAM policy — the classic Capital-One-shaped wildcard
# -----------------------------------------------------------------------------

# BAD #5 — Action = "*" on Resource = "*". A single role with this can do
# anything to anything in the account.
#   Caught by:  CKV_AWS_62 (and the audience's gasp)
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
      Action   = "*"
      Resource = "*"
    }]
  })
}

# (demo) new infra change submitted for review
