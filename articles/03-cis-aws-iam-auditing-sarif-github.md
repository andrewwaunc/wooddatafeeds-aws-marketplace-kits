---
title: "Streaming CIS AWS IAM & S3 Security Posture Checks Into GitHub Code Scanning via SARIF 2.1.0"
published: false
canonical_url: https://wooddatafeeds.com/guides/cis-aws-iam-auditing-sarif-github.html
description: "Run 9 read-only CIS AWS Foundations posture checks inside your VPC with SentinelIAM Audit and surface cloud security findings directly in GitHub's Security tab."
tags: aws, security, devsecops, github
---

AppSec teams love GitHub Code Scanning because application SAST findings land right in the **Security -> Code scanning** tab. Cloud infrastructure posture findings, meanwhile, often sit stranded in an external CSPM dashboard nobody opens before merging a pull request.

**[SentinelIAM Audit](https://sentineliam.wooddatafeeds.com/)** bridges that gap by running 9 read-only CIS AWS Foundations posture checks inside your own AWS VPC and exporting standards-compliant **SARIF 2.1.0** from `GET /api/export/sarif`.

## What SentinelIAM Audit Checks (Strictly Read-Only)

- **CIS 1.4:** Root account MFA enabled
- **CIS 1.5:** Root access keys absent
- **CIS 1.10:** Console IAM user MFA enforcement
- **CIS 1.14:** Stale IAM access keys flagged for rotation
- **CIS 1.16:** Direct or overly broad `AdministratorAccess` policy attachments
- **CIS 2.1.5:** S3 Block Public Access configuration across buckets
- **CIS 5.2:** Unrestricted ingress rules (`0.0.0.0/0` / `::/0`) on Security Groups
- **CIS 2.2.1:** Unencrypted Amazon EBS volumes
- **CIS 2.3.1 / 2.3.2:** Public or unencrypted Amazon RDS instances

Each run computes a severity-weighted **0-100 posture score**, tracks accepted-risk suppressions with audit context, and publishes metrics to Prometheus `/metrics`, Slack, or Amazon SNS.

## Streaming Findings into GitHub Code Scanning

Drop the workflow from `sentineliam-audit/examples/github_sarif_upload.yml` into `.github/workflows/`:

```yaml
name: SentinelIAM AWS Security Posture Scan

on:
  schedule:
    - cron: "0 13 * * *"
  workflow_dispatch:

jobs:
  sarif-scan:
    runs-on: ubuntu-latest
    permissions:
      security-events: write
      contents: read
    steps:
      - name: Trigger SentinelIAM audit and export SARIF 2.1.0
        env:
          SENTINELIAM_URL: ${{ secrets.SENTINELIAM_URL }}
          SENTINELIAM_ADMIN_KEY: ${{ secrets.SENTINELIAM_ADMIN_KEY }}
        run: |
          curl -fsSL -X POST \
            -H "X-Admin-Key: ${SENTINELIAM_ADMIN_KEY}" \
            "${SENTINELIAM_URL}/api/audits/run" > /dev/null

          curl -fsSL \
            -H "X-Admin-Key: ${SENTINELIAM_ADMIN_KEY}" \
            "${SENTINELIAM_URL}/api/export/sarif" \
            -o sentineliam.sarif

      - name: Upload SARIF to GitHub Code Scanning
        uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: sentineliam.sarif
          category: sentineliam-aws-posture
```

## Zero External SaaS Access Required

Because the ECS Fargate task runs inside your VPC (`$0.25/hr` via AWS Marketplace, EDP eligible), only `iam:Get*`/`iam:List*`, `s3:ListAllMyBuckets`/`GetBucketPublicAccessBlock`, `ec2:Describe*`, and `rds:DescribeDBInstances` are granted to the TaskRole.

Grab the CloudFormation and Terraform deployment templates at:

- https://github.com/andrewwaunc/wooddatafeeds-aws-marketplace-kits/tree/main/sentineliam-audit
- https://sentineliam.wooddatafeeds.com/
