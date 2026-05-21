# Topic 8 — IaC Testing  ·  Live Demo

A reproducible, **offline** five-to-seven-minute demo that drives Checkov
and Conftest (OPA / Rego) against a deliberately-broken Terraform file.

This is the artifact that runs on stage during slide 16 of the deck.

```
demo/
├── bad/main.tf                 ← intentionally misconfigured Terraform
├── fixed/main.tf               ← red→green corrected version (pre-staged)
├── policy/
│   ├── tagging.rego            ← "every resource must carry owner+env tags"
│   ├── region.rego             ← "only deploy into us-west-2"
│   └── tests/*.rego            ← unit tests for the policies (rules are code)
├── .checkov.yaml               ← curated 7-check allowlist for clean output
├── .pre-commit-config.yaml     ← local-developer guardrail
├── .github/workflows/iac-scan.yml  ← PR-gating CI integration
├── Makefile                    ← `make scan-bad`, `make scan-fixed`, …
└── DEMO_SCRIPT.md              ← word-for-word stage walkthrough (5–7 min)
```

## One-time setup (~30 seconds)

```bash
# Scanner (Python)
pip install checkov

# Policy-as-code runner (Go, single binary)
brew install conftest          # or download from github.com/open-policy-agent/conftest/releases
```

> Already installed in this repo's `.venv`:
> `/Users/hanson/Desktop/sqa/.venv/bin/checkov` (Checkov 3.2.529)
> and the system `conftest` (OPA 1.15.2).

## Verify offline-ready (no network needed once installed)

```bash
checkov --version
conftest --version
cd demo
make all
```

`make all` runs every scan back-to-back. Expected:

| Step | Command | Expected outcome |
|---|---|---|
| 1 | `make scan-bad`        | **3 FAILED** Checkov findings (red) |
| 2 | `make scan-fixed`      | **3 PASSED**, 0 failed (green)      |
| 3 | `make conftest`        | **2 FAIL** Rego findings (region + 1 missing-tag) |
| 4 | `make verify-policy`   | **7 tests, 7 passed** — the policies are themselves tested |

## "Before you go on stage" checklist (60 seconds)

- [ ] Terminal pre-opened in this `demo/` folder.
- [ ] Editor (VS Code / your choice) showing `bad/main.tf` in a second window.
- [ ] Editor font bumped to ~16 pt so the back row can read it.
- [ ] `make all` ran cleanly in the last hour — no environment surprises.
- [ ] Wi-fi off, just to *prove* the demo is offline (good vibe with the audience).
- [ ] Backup video `backup_demo.mov` ready in case the projector hiccups.

## What each artifact teaches (mapped to the slides)

| Demo step | Slide it backs up | Concept |
|---|---|---|
| Show `bad/main.tf` | 6, 7   | "Code = bugs"; the categories of infra defects |
| `make scan-bad`    | 8, 9, 10 | Static scanners; Checkov reads the file, not the cloud |
| Triage finding     | 6, 11  | Blast radius; shift-left and the quality gate |
| `make scan-fixed`  | 11     | The "red → green" feeling that drives shift-left adoption |
| `make conftest`    | 9      | Scanner vs policy-as-code: "known bad" vs "your bad" |
| Show `iac-scan.yml`| 13     | Where it lives in CI/CD; pre-commit → PR → drift → runtime |

## Reset

The demo has nothing to reset — `bad/` and `fixed/` are immutable fixtures
that ship in the repo. After the talk you can delete `demo/` and re-clone.
