# Topic 8 — Live Demo Script  ·  5 to 7 minutes

A word-for-word stage walkthrough. Read it once before the talk; on stage,
glance at this file or trust your muscle memory.

**Notation:** lines in **bold** are what to *say* aloud; lines in `code font`
are what to *type*; `[audience]` marks an interaction beat.

> **Before you start (Step 0, prep — does not count toward the 7 min):**
>
> - Terminal already in `topic8_presentation/demo/`.
> - Editor showing `bad/main.tf` in a second window.
> - Browser tab on `https://github.com/<your-fork>/actions` ready as a backup.
> - Slide deck on slide **16 (DEMO)** so you can return to slide 17 cleanly.
> - Wi-fi can be off — the demo is fully offline.

---

## Step 1 — "Spot the bug" — *~45 s*

Switch to the editor. Scroll `bad/main.tf` slowly from top to bottom so
the audience can see about a hundred lines of Terraform fly past.
**There are exactly five bugs, one per resource** — clean to fix, easy to follow.

> **"This is a real Terraform file. About a hundred lines: one S3 bucket for
> user uploads, a security group, a database, an IAM policy. Take thirty
> seconds. Who can spot at least one misconfiguration?"**

`[audience]` Wait. Don't fill the silence. People will shout *"port 22!"*,
*"wildcard IAM!"*, *"unencrypted database!"*. Acknowledge each one with a
nod or "good catch".

> **"Nice. There are five in total. Now imagine doing this on every
> pull request, by eye, forever. Let's let a computer do it."**

---

## Step 2 — Checkov on `bad/` — *~60 s*

Switch to terminal.

```bash
make scan-bad
```

The screen fills with red. Checkov reports **3 FAILED** checks against the
curated rule set, in about two seconds.

> **"Three failures, two seconds. Each line is a check ID, a file and line
> number, and a one-line description of the rule. These all map to real
> AWS security findings: SSH open to the world, RDS unencrypted, and an
> IAM policy with full wildcards."**

Scroll to **CKV_AWS_62** at the top.

> **"This one — `Action = "*"` on `Resource = "*"` — is essentially the
> shape of the policy that cost Capital One a hundred million leaked
> records in 2019. A scanner that takes two seconds would have caught it
> before it ever hit a real account."**

---

## Step 3 — Triage by blast radius — *~45 s*

> **"Now in a real team you don't fix everything at once. You triage by
> blast radius — what is the worst that happens if this finding goes
> live?"**

Point at the IAM finding, then the SSH finding, then the unencrypted-RDS finding.

> **"The IAM wildcard and the wide-open SSH port are the headline-makers.
> Fix those first. The RDS encryption, the region, and the tags still
> matter — but they're lower priority for the first PR."**

---

## Step 4 — `make scan-fixed` — the red→green moment — *~60 s*

```bash
make scan-fixed
```

Output now reads `Passed checks: 3, Failed checks: 0`. The screen turns green.

> **"Same scanner, same rule set — the corrected version is fully green.
> Two seconds again. This is the loop that shift-left is built on: write,
> commit, scan, fix, scan, push — and the bad configuration never even
> reaches a code review."**

To show *what* changed, open `bad/main.tf` and `fixed/main.tf` side by side
(or run `diff bad/main.tf fixed/main.tf`):

> **"The two files differ by just five lines — exactly one per resource:
> fix the region, add the tags, narrow the SSH range, turn on encryption,
> and scope the IAM policy down from a wildcard to a single action. The fix
> is tiny; the hard part is *remembering to check* — and we just handed
> that to the scanner."**

---

## Step 5 — Conftest catches what Checkov *can't* — *~60 s*

> **"But here's the thing — Checkov only knows generic bad patterns. It
> doesn't know **my org's** rules. For that we use policy-as-code: OPA and
> Rego, run by Conftest."**

```bash
make conftest
```

Two `FAIL` lines: one region violation (eu-west-3 not approved) plus one
missing-tags violation (the S3 bucket).

> **"Two custom policies — written in a language called Rego — caught
> things a generic scanner misses. The provider is deploying into Paris;
> our org only ships to us-west-2. And our S3 bucket doesn't carry the
> `owner` and `env` tags we require for cost allocation and incident
> response."**

> **"Policy-as-code is how 'every team uses the same rules' becomes
> mechanically enforced, not a wiki page nobody reads."**

If time permits (skip if running long):

```bash
make verify-policy
```

> **"Policies are code, so they have unit tests. Seven tests, seven pass.
> The rule that gates every PR in the org is itself covered."**

---

## Step 6 — CI integration — *~30 s* (optional, drop first if running long)

Open `.github/workflows/iac-scan.yml` in the editor (or just `cat` it).

```bash
cat .github/workflows/iac-scan.yml
```

> **"This is what it looks like wired into GitHub Actions. Twenty lines
> of YAML, runs on every pull request, fails the PR if any check fails.
> No human in the loop — every misconfiguration shows up as a red X on
> the PR within a minute of pushing."**

---

## Step 7 — Close — *~15 s*

Switch back to the slide deck. Advance to slide 17.

> **"Two seconds to scan a file. Twenty lines of YAML to enforce it on
> every PR. Five lines of Rego to encode an org-specific rule. The whole
> stack is open-source and runs without a cloud account. That's the
> pitch."**

---

## Backup plan

If `make scan-bad` fails to produce output (corporate-Wi-fi
TLS-interception breaks `pip` or `brew`), play `demo/backup_demo.mov`
instead — it is a screencast of the entire `make all` run. Same beats,
same talking points.
