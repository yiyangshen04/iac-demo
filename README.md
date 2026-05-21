# IaC Scanning Demo — Checkov + Conftest, gated in GitHub Actions

A tiny, self-contained demo for the Topic 8 talk: a Terraform file with a few
deliberate misconfigurations, scanned by **Checkov** (known-bad patterns) and
**Conftest/OPA** (org-specific policy) — both locally and as a **pull-request
gate** in GitHub Actions.

## Layout

```
.github/workflows/iac-scan.yml   ← runs on every PR that touches demo/**
demo/
  bad/main.tf                    ← intentionally broken (CI is RED by design)
  fixed/main.tf                  ← corrected version (passes Checkov)
  policy/                        ← custom Rego policies + unit tests
  .checkov.yaml                  ← curated 3-check allowlist (readable on a projector)
  Makefile                       ← make scan-bad / scan-fixed / conftest / all
  DEMO_SCRIPT.md                 ← the on-stage walkthrough
```

## Run it locally (offline, ~5 sec)

```bash
cd demo
make all          # scan-bad (FAIL) → scan-fixed (PASS) → conftest (FAIL) → policy tests (PASS)
```

## How the GitHub PR gate works

The workflow triggers on any pull request that changes `demo/**/*.tf`,
`demo/policy/**`, or `demo/.checkov.yaml`. Two jobs run:

1. **Checkov** scans `demo/` against the curated rule set.
2. **Conftest** verifies the policy unit tests, then applies the org policies.

Because `demo/bad/main.tf` is an intentionally-broken fixture, **the checks are
expected to FAIL here** — that red ✗ on the PR *is* the "quality gate" being
demonstrated. (In a real repo you'd point the scanners at your actual infra and
gate on HIGH/CRITICAL severity instead of an allowlist.)

### Trigger it for the talk

```bash
git checkout -b show-the-gate
echo '# demo change' >> demo/bad/main.tf      # any edit to a .tf trips the path filter
git commit -am "Add infra change (expect IaC scan to fail)"
git push -u origin show-the-gate
gh pr create --fill                            # or open the PR on github.com
```

Within ~1 minute the PR's **Checks** tab shows the red ✗. Tip: open this PR
*before* the talk and keep the tab ready — don't rely on live push timing.
