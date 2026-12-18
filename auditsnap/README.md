# AuditSnap Starter Kit

Deploy **AuditSnap** inside your own AWS VPC on Amazon ECS Fargate with strictly read-only IAM permissions to collect evidence across 10 SOC 2 and HIPAA AWS controls and export deterministic, signed auditor `.zip` bundles.

- **Product Page:** https://auditsnap.wooddatafeeds.com/
- **AWS Marketplace Container:** `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/auditsnap:1.0.0` (Product Code `pzpzv1eajdt9y6x8sar7ar5u`)

## Included Templates & Examples

- `cloudformation/ecs-fargate.yaml` - Ready-to-deploy ECS Fargate + ALB stack with strictly read-only IAM permissions.
- `terraform/` - Modular Terraform configuration (`main.tf`, `variables.tf`, `outputs.tf`).
- `examples/collect_and_verify_bundle.py` - Triggers `POST /api/collect`, downloads the evidence `.zip`, and verifies every SHA-256 entry in `MANIFEST.sha256.json`.
