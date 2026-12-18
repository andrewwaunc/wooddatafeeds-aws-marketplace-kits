---
title: "Auditing 7 High-Yield AWS Cost Waste Patterns Inside Your VPC (With Zero Cross-Account IAM Roles)"
published: false
canonical_url: https://wooddatafeeds.com/guides/read-only-aws-finops-waste-scanner.html
description: "Why granting external SaaS FinOps vendors cross-account IAM access isn't necessary to catch unattached EBS volumes, gp2 bloat, idle RDS, and stale snapshots."
tags: aws, finops, devops, terraform
---

Most cloud cost optimization platforms ask for the same thing on day one: deploy an external cross-account IAM role with broad account permissions so their SaaS control plane can continuously pull your AWS metadata.

For security-sensitive teams, handing external vendors persistent IAM trust policies just to spot idle EBS volumes is hard to justify—especially when AWS Fargate lets you run the scanner entirely inside your own VPC for pennies an hour.

**[CloudTrim FinOps](https://cloudtrim.wooddatafeeds.com/)** packages 7 targeted AWS waste evaluators, USD savings calculators, copyable AWS CLI / Terraform remediation snippets, Slack/SNS alerting, and Prometheus `/metrics` into a single **strictly read-only** AWS Marketplace container.

## The 7 Waste Evaluators

1. **Unattached EBS Volumes:** Detects `available` EBS volumes still accruing storage charges after EC2 termination.
2. **Legacy `gp2` to `gp3` Migrations:** Flags `gp2` volumes where `gp3` delivers baseline IOPS/throughput at lower per-GB cost.
3. **Unassociated Elastic IPs:** Surfaces allocated EIPs not bound to any running instance or ENI.
4. **Stale EBS Snapshots (>90 days):** Finds aging snapshots without active retention governance.
5. **Idle EC2 Instances (<5% avg CPU):** Cross-checks EC2 inventory against Amazon CloudWatch CPU utilization metrics.
6. **Idle Amazon RDS Databases (0 connections):** Uses CloudWatch `DatabaseConnections` metrics to spotlight forgotten dev/staging databases.
7. **S3 Buckets Missing Lifecycle Policies:** Identifies buckets lacking automated transition or expiration rules.

## Minimal Read-Only IAM Policy

Every CloudTrim FinOps ECS task uses a TaskRole limited strictly to read-only inspection APIs plus AWS Marketplace metering and optional SNS notifications:

- `ec2:DescribeVolumes`, `ec2:DescribeAddresses`, `ec2:DescribeSnapshots`, `ec2:DescribeInstances`
- `rds:DescribeDBInstances`
- `cloudwatch:GetMetricStatistics`
- `s3:ListAllMyBuckets`, `s3:GetLifecycleConfiguration`
- `aws-marketplace:RegisterUsage`, `aws-marketplace:MeterUsage`, `sns:Publish`

No write permissions (`DeleteVolume`, `TerminateInstances`, `ModifyDBInstance`) exist in the CloudFormation or Terraform IAM templates. Instead, CloudTrim outputs the exact AWS CLI command and Terraform change so your engineers review and apply fixes through normal GitOps workflows.

## Automate Weekly JSON/CSV Reports

Using the starter kit at https://github.com/andrewwaunc/wooddatafeeds-aws-marketplace-kits/tree/main/cloudtrim-finops:

1. Deploy `cloudtrim-finops/cloudformation/ecs-fargate.yaml` or `cloudtrim-finops/terraform/main.tf`.
2. Run `examples/export_findings.py` (or schedule scans via `CLOUDTRIM_SCAN_INTERVAL_MINUTES=360`) to emit ranked savings summaries, CSV/JSON exports, or Slack/SNS alerts whenever monthly waste crosses your threshold.

Learn more at https://cloudtrim.wooddatafeeds.com/ (`$0.20/hr` per ECS task via AWS Marketplace consolidated billing).
