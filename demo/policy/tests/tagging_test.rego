# =============================================================================
# policy/tests/tagging_test.rego
#
# Policy is code, so policy gets tests. These are the OPA-native unit tests
# for tagging.rego — runnable with `conftest verify --policy policy`.
#
# Concrete demonstration of an idea slide #9 makes ("policy-as-code"):
# if you write rules that gate every PR in your org, you'd better have
# tests on the rules themselves.
# =============================================================================

package main

import rego.v1

# A resource with no `tags` attribute at all is denied.
test_missing_tags_block_is_denied if {
	deny["[tagging] aws_s3_bucket.bare has no tags block; required tags: {\"env\", \"owner\"}"] with input as {
		"resource": {"aws_s3_bucket": {"bare": [{"bucket": "anything"}]}},
	}
}

# A resource that has tags, but is missing one required key, is denied.
test_partial_tags_are_denied if {
	deny["[tagging] aws_db_instance.partial is missing required tags: {\"env\"}"] with input as {
		"resource": {"aws_db_instance": {"partial": [{"tags": {"owner": "platform"}}]}},
	}
}

# A resource carrying both required tags is allowed (no deny messages).
test_complete_tags_are_allowed if {
	count(deny) == 0 with input as {
		"resource": {"aws_s3_bucket": {"ok": [{"tags": {"owner": "platform", "env": "prod"}}]}},
	}
}

# A resource type outside the taggable allowlist is ignored.
test_non_taggable_kind_is_ignored if {
	count(deny) == 0 with input as {
		"resource": {"aws_cloudwatch_log_group": {"lg": [{"name": "anything"}]}},
	}
}
