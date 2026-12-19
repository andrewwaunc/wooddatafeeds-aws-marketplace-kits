# SentinelIAM Audit Starter Kit

Deploy **SentinelIAM Audit** inside your AWS VPC on Amazon ECS Fargate + Application Load Balancer to run continuous read-only CIS AWS Foundations security posture checks and stream SARIF 2.1.0 findings into GitHub Code Scanning.

- **Product Page & Architecture:** https://sentineliam.wooddatafeeds.com/
- **AWS Marketplace Listing:** https://aws.amazon.com/marketplace/pp/prodview-vccyw6vgc6ctc
- **AWS Marketplace Product Code:** `ba7ezmxxtyea77rg3fvjpvflf`
- **ECR Image URI:** `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/sentineliam-audit:1.0.0`
- **Pricing:** `$0.25/hr` per ECS task via AWS Marketplace consolidated billing (EDP eligible)

## 9 Read-Only Security Posture Checks

1. Root account MFA (`CIS 1.4`)
2. Root access keys (`CIS 1.5`)
3. IAM console user MFA (`CIS 1.10`)
4. Stale IAM access keys (`CIS 1.14`)
5. Full `AdministratorAccess` policies (`CIS 1.16`)
6. S3 Block Public Access (`CIS 2.1.5`)
7. Unrestricted Security Groups (`CIS 5.2`)
8. Unencrypted EBS volumes (`CIS 2.2.1`)
9. Public or unencrypted Amazon RDS instances (`CIS 2.3.1 / 2.3.2`)

## Option A: Deploy with AWS CloudFormation

```bash
aws cloudformation create-stack \
  --stack-name sentineliam-audit \
  --template-body file://cloudformation/ecs-fargate.yaml \
  --capabilities CAPABILITY_IAM \
  --parameters \
    ParameterKey=AuditMode,ParameterValue=aws \
    ParameterKey=AwsRegions,ParameterValue="us-east-1,us-west-2" \
    ParameterKey=AdminApiKey,ParameterValue="CHANGE_ME_MIN_12_CHARS" \
    ParameterKey=VpcId,ParameterValue=vpc-xxxxxxxx \
    ParameterKey=SubnetIds,ParameterValue="subnet-xxxxxxxx\,subnet-yyyyyyyy"
```

## Option B: Deploy with Terraform

```bash
cd terraform
terraform init
terraform apply \
  -var="vpc_id=vpc-xxxxxxxx" \
  -var='subnet_ids=["subnet-xxxxxxxx","subnet-yyyyyyyy"]' \
  -var="admin_api_key=CHANGE_ME_MIN_12_CHARS"
```

## GitHub Code Scanning SARIF Integration

Copy `examples/github_sarif_upload.yml` into your repository's `.github/workflows/` folder and configure two repository secrets:

- `SENTINELIAM_URL` (for example, `https://sentineliam-internal.example.com`)
- `SENTINELIAM_ADMIN_KEY` (your `X-Admin-Key`)

Supported endpoints: `/health`, `/dashboard`, `/api/audits/run`, `/api/audits/latest`, `/api/audits/history`, `/api/export/sarif`, `/api/export/json`, `/api/export/csv`, and `/metrics`.
