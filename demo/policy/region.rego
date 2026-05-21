# =============================================================================
# policy/region.rego
#
# Custom organization policy: AWS providers in our infra repo MUST deploy
# into an organization-approved region. We keep all production traffic in
# us-west-2 (single region simplifies our compliance scope).
#
# Like tagging.rego, this is a rule a generic scanner cannot know — every
# org has different approved regions. That is the whole point of OPA/Rego.
# =============================================================================

package main

import rego.v1

approved_regions := {"us-west-2"}

# Deny: an `aws` provider block declares a region outside the allowlist.
#
# In HCL2-parsed input, provider blocks live under input.provider[<name>]
# as a list of attribute objects, e.g.
#   input.provider.aws[0].region == "eu-west-3"
deny contains msg if {
	some i
	provider := input.provider.aws[i]
	region := provider.region
	not approved_regions[region]
	msg := sprintf(
		"[region] provider.aws[%d].region = %q is not on the approved list %v",
		[i, region, approved_regions],
	)
}
