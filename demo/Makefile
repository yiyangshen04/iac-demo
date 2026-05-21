# =============================================================================
# topic8_presentation/demo/Makefile
#
# One-line stage commands so you do not typo under audience pressure.
# All targets are offline-only — no cloud credentials, no Terraform apply.
# =============================================================================

# Resolve checkov from the project virtualenv if present, otherwise from PATH.
CHECKOV ?= /Users/hanson/Desktop/sqa/.venv/bin/checkov

.PHONY: help scan-bad scan-fixed conftest verify-policy all clean

help:  ## Show this help (default target).
	@echo "Topic 8 — IaC Testing live demo"
	@echo ""
	@echo "Targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "} {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

scan-bad:  ## Step 2 — Checkov scan of bad/main.tf (expect 3 FAILED, red screen).
	$(CHECKOV) -d bad --config-file .checkov.yaml

scan-fixed:  ## Step 4 — Checkov scan of fixed/main.tf (expect 3 PASSED, green screen).
	$(CHECKOV) -d fixed --config-file .checkov.yaml

conftest:  ## Step 5 — Conftest scan of bad/main.tf with custom org policies (expect 2 FAIL).
	conftest test --parser hcl2 --policy policy bad/main.tf

conftest-fixed:  ## Sanity check — Conftest on fixed/main.tf (expect all pass).
	conftest test --parser hcl2 --policy policy fixed/main.tf

verify-policy:  ## Run the unit tests for our Rego policies themselves.
	conftest verify --policy policy

all:  ## Run the entire scan suite end-to-end (rehearsal mode).
	@echo "=== Step 2: Checkov on bad/ (expect FAIL) ==="
	@$(MAKE) scan-bad || true
	@echo ""
	@echo "=== Step 4: Checkov on fixed/ (expect PASS) ==="
	@$(MAKE) scan-fixed
	@echo ""
	@echo "=== Step 5: Conftest on bad/ (expect FAIL) ==="
	@$(MAKE) conftest || true
	@echo ""
	@echo "=== Policy unit tests (expect 7/7 PASS) ==="
	@$(MAKE) verify-policy

clean:  ## Nothing to clean — bad/ and fixed/ are immutable demo fixtures.
	@echo "Nothing to clean — bad/ and fixed/ are immutable demo fixtures."
