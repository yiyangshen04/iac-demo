# =============================================================================
# demo/live/main.tf
#
# This is the ONE file the CI quality gate scans on every pull request.
# Baseline here is clean (passes Checkov + our org policies), so `main` is green.
#
# The live-demo helper (./demo-pr.sh at the repo root) overwrites this file with
#   - demo/bad/main.tf    -> the gate BLOCKS the PR (red checks)
#   - demo/fixed/main.tf  -> the gate PASSES the PR (green checks)
# =============================================================================

terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region = "us-west-2"
}
