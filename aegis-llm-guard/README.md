# AegisLLM Guard Starter Kit

Deploy **AegisLLM Guard** inside your own AWS VPC on Amazon ECS Fargate + Application Load Balancer, and switch any OpenAI SDK, LangChain, or LiteLLM client with a single `base_url` change.

- **Product Page & Architecture:** https://aegis.wooddatafeeds.com/
- **AWS Marketplace Listing:** https://aws.amazon.com/marketplace/pp/prodview-l42fidcnyuhkg
- **AWS Marketplace Product Code:** `9yy3dafvks5wzmkx871nnyb94`
- **ECR Image URI:** `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/aegis-llm-guard:1.0.0`
- **Pricing:** `$0.25/hr` per ECS task via AWS Marketplace consolidated billing (EDP eligible)

## Prerequisites

1. Subscribe to **AegisLLM Guard** on AWS Marketplace (https://aws.amazon.com/marketplace/pp/prodview-l42fidcnyuhkg).
2. Have an existing VPC ID (`vpc-...`) and at least two subnets (`subnet-...`) ready.

## Option A: Deploy with AWS CloudFormation

```bash
aws cloudformation create-stack \
  --stack-name aegis-llm-guard \
  --template-body file://cloudformation/ecs-fargate.yaml \
  --capabilities CAPABILITY_IAM \
  --parameters \
    ParameterKey=UpstreamProvider,ParameterValue=bedrock \
    ParameterKey=AdminApiKey,ParameterValue="CHANGE_ME_MIN_12_CHARS" \
    ParameterKey=VpcId,ParameterValue=vpc-xxxxxxxx \
    ParameterKey=SubnetIds,ParameterValue="subnet-xxxxxxxx\,subnet-yyyyyyyy"
```

Once created, retrieve your endpoint:

```bash
aws cloudformation describe-stacks \
  --stack-name aegis-llm-guard \
  --query "Stacks[0].Outputs[?OutputKey=='ProxyEndpoint'].OutputValue" \
  --output text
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

## Verify & Integrate

- **Health check:** `GET /health`
- **Dashboard UI:** `GET /dashboard` (use `X-Admin-Key`)
- **Admin stats & audit logs:** `GET /admin/stats`, `GET /admin/audit`
- **Prometheus metrics:** `GET /metrics`
- **OpenAI-compatible proxy:** `POST /v1/chat/completions`, `GET /v1/models`

Run the included Python example against your deployed endpoint:

```bash
export AEGIS_BASE_URL="http://<alb-dns-name>"
python3 examples/openai_sdk_example.py
```

## Production Deployment & AWS FTR Documentation

For Multi-AZ private VPC production deployments (internal ALB, TLS 1.3 via ACM, AWS Secrets Manager key generation/injection, CloudWatch Container Insights, operational alarms, and ECS deployment circuit breaker), use the hardened CloudFormation template and full operations guide:

- **Production Multi-AZ Private VPC Template:** [`cloudformation/ecs-fargate-production.yaml`](cloudformation/ecs-fargate-production.yaml)
- **Deployment, Security, Operations & Reliability Guide:** [`FTR_DEPLOYMENT_AND_OPERATIONS_GUIDE.md`](FTR_DEPLOYMENT_AND_OPERATIONS_GUIDE.md)
