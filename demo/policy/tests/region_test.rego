# =============================================================================
# policy/tests/region_test.rego
#
# Unit tests for region.rego — runnable with `conftest verify --policy policy`.
# =============================================================================

package main

import rego.v1

# A provider in an off-list region is denied.
test_off_list_region_is_denied if {
	some msg in deny with input as {
		"provider": {"aws": [{"region": "eu-west-3"}]},
	}
	contains(msg, "eu-west-3")
}

# A provider in the approved region is allowed.
test_approved_region_is_allowed if {
	count(deny) == 0 with input as {
		"provider": {"aws": [{"region": "us-west-2"}]},
	}
}

# Multiple providers: one good, one bad — only the bad one trips.
test_multiple_providers_only_bad_trips if {
	denials := deny with input as {
		"provider": {"aws": [{"region": "us-west-2"}, {"region": "ap-northeast-1"}]},
	}
	count(denials) == 1
}
