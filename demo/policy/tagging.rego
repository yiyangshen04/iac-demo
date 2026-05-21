# =============================================================================
# policy/tagging.rego
#
# Custom organization policy: every taggable AWS resource MUST carry the
# `owner` and `env` tags. Generic IaC scanners (Checkov, tfsec, KICS) DO NOT
# know this rule — it is specific to *our* org. This is precisely the gap
# that policy-as-code (OPA / Rego, executed by Conftest) is meant to fill.
#
# Run:  conftest test --policy policy bad/main.tf
# =============================================================================

package main

import rego.v1

# The tag keys our org requires on every taggable AWS resource.
required_tags := {"owner", "env"}

# The (demo) subset of aws_* resource types we treat as taggable. In a real
# org this list comes from a maintained source-of-truth — here we keep it
# short so the rule is easy to read on the projector.
taggable_resources := {
	"aws_s3_bucket",
	"aws_db_instance",
	"aws_security_group",
	"aws_iam_policy",
}

# Deny: a taggable resource is missing the `tags` attribute entirely.
deny contains msg if {
	some kind
	taggable_resources[kind]
	some name
	blocks := input.resource[kind][name]
	some i
	resource := blocks[i]
	not resource.tags
	msg := sprintf(
		"[tagging] %s.%s has no tags block; required tags: %v",
		[kind, name, required_tags],
	)
}

# Deny: a taggable resource has a `tags` block, but one or more required keys
# are missing.
deny contains msg if {
	some kind
	taggable_resources[kind]
	some name
	blocks := input.resource[kind][name]
	some i
	resource := blocks[i]
	resource.tags
	provided := {k | some k; _ := resource.tags[k]}
	missing := required_tags - provided
	count(missing) > 0
	msg := sprintf(
		"[tagging] %s.%s is missing required tags: %v",
		[kind, name, missing],
	)
}
