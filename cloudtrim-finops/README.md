# CloudTrim FinOps Starter Kit

Deploy **CloudTrim FinOps** inside your AWS VPC on Amazon ECS Fargate + Application Load Balancer to run read-only AWS cost waste audits with zero cross-account SaaS IAM roles.

- **Product Page & Architecture:** https://cloudtrim.wooddatafeeds.com/
- **AWS Marketplace Listing:** https://aws.amazon.com/marketplace/pp/prodview-qa23ndjewf7tu
- **AWS Marketplace Product Code:** `dqvzg4crnxxcwguffdm0qu29z`
- **ECR Image URI:** `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/cloudtrim-finops:1.0.0`
- **Pricing:** `$0.20/hr` per ECS task via AWS Marketplace consolidated billing (EDP eligible)

## What It Audits (Strictly Read-Only IAM)

1. Unattached EBS volumes
2. Legacy `gp2` EBS volumes eligible for `gp3` migration
3. Unassociated Elastic IP addresses
4. Stale EBS snapshots (>90 days)
5. Idle EC2 instances (<5% average CPU)
6. Idle Amazon RDS instances (0 connections)
7. Amazon S3 buckets missing lifecycle policies

## Option A: Deploy with AWS CloudFormation

```bash
aws cloudformation create-stack \
  --stack-name cloudtrim-finops \
  --template-body file://cloudformation/ecs-fargate.yaml \
  --capabilities CAPABILITY_IAM \
  --parameters \
    ParameterKey=ScanMode,ParameterValue=aws \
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

## Trigger Scans & Export Findings

- **Dashboard UI:** `GET /dashboard` (`X-Admin-Key`)
- **Trigger scan:** `POST /api/scans/run`
- **Latest results / history:** `GET /api/scans/latest`, `GET /api/scans/history`
- **Exports:** `GET /api/export/json`, `GET /api/export/csv`
- **Prometheus metrics:** `GET /metrics`

Run the included exporter script:

```bash
export CLOUDTRIM_BASE_URL="http://<alb-dns-name>"
export CLOUDTRIM_ADMIN_KEY="CHANGE_ME_MIN_12_CHARS"
python3 examples/export_findings.py
```
