---
title: "Collecting 10 Read-Only SOC 2 & HIPAA AWS Evidence Controls Into a Signed ZIP Bundle"
published: false
canonical_url: https://wooddatafeeds.com/guides/automated-soc2-hipaa-aws-evidence-bundles-vpc.html
description: "Automate SOC 2 (CC6/CC7/CC8/A1) and HIPAA AWS compliance evidence collection inside your VPC using strictly read-only IAM and SHA-256 signed ZIP bundles."
tags: aws, soc2, compliance, security
---

Preparing for a SOC 2 Type II or HIPAA audit usually means someone on the engineering team spends hours taking AWS Console screenshots: IAM password policy, CloudTrail multi-region status, S3 public access blocks, EBS default encryption, KMS key rotation, GuardDuty detectors, and VPC flow logs.

**[AuditSnap](https://auditsnap.wooddatafeeds.com/)** packages all 10 read-only checks into a repeatable ECS Fargate task inside your own AWS account, outputting deterministic, auditor-ready `.zip` archives with zero third-party cross-account SaaS IAM roles.

## What Lands in Every Evidence Bundle

Triggering `POST /api/collect` runs 10 strictly read-only AWS API checks (`iam`, `cloudtrail`, `kms`, `s3`, `rds`, `ec2`, `guardduty`, `ecr`) mapped to SOC 2 (`CC6`, `CC7`, `CC8`, `A1`) and HIPAA (`164.308`, `164.312`) controls and exports:

- `executive-summary.html` - Human-readable posture summary and overall 0-100 compliance score.
- `control-matrix.csv` - Spreadsheet mapping every control ID, status, and resource count.
- `evidence/*.json` - Raw sanitized JSON snapshots per AWS control.
- `MANIFEST.sha256.json` - Per-file SHA-256 digests with optional `HMAC-SHA256` integrity signature.

## Verifying Bundle Integrity in Python

Using `auditsnap/examples/collect_and_verify_bundle.py`:

```python
with zipfile.ZipFile(io.BytesIO(raw_zip), "r") as zf:
    manifest = json.loads(zf.read("MANIFEST.sha256.json").decode("utf-8"))
    for arcname, expected_sha in manifest["files"].items():
        actual_sha = hashlib.sha256(zf.read(arcname)).hexdigest()
        assert actual_sha == expected_sha
```

Auditors receive an offline ZIP archive whose contents can be cryptographically verified against the manifest at any time.

## Read-Only IAM & Deployment Kits

Inspect the exact CloudFormation stack (`auditsnap/cloudformation/ecs-fargate.yaml`) and Terraform module (`auditsnap/terraform/main.tf`) in [wooddatafeeds-aws-marketplace-kits](https://github.com/andrewwaunc/wooddatafeeds-aws-marketplace-kits/tree/main/auditsnap), or review full control mappings at [auditsnap.wooddatafeeds.com](https://auditsnap.wooddatafeeds.com/).
