# Wood Data Feeds AWS Marketplace Starter Kits

Deployment templates (AWS CloudFormation + Terraform), client SDK integration scripts, CI workflows, and technical launch guides for the **Wood Data Feeds** VPC-local AWS Marketplace Container suite.

Every container runs strictly inside your own AWS account (Amazon ECS on AWS Fargate + Application Load Balancer) with **zero external SaaS data egress**, AWS Enterprise Discount Program (EDP) consolidated billing eligibility, and least-privilege IAM.

## AWS Marketplace Container Products

| Product | Purpose | Pricing (AWS Bill) | Product Code | ECR Image URI | Kit |
|---|---|---|---|---|---|
| **[AegisLLM Guard](https://aegis.wooddatafeeds.com/)** | OpenAI-compatible AI/LLM guardrails, 9 PII & secret detectors (tokenization/redaction), prompt-injection defense, and per-tenant USD budgets | `$0.25/hr` per ECS task | `9yy3dafvks5wzmkx871nnyb94` | `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/aegis-llm-guard:1.0.0` | [aegis-llm-guard/](./aegis-llm-guard/) |
| **[CloudTrim FinOps](https://cloudtrim.wooddatafeeds.com/)** | Read-only AWS idle resource & cost optimizer across 7 waste evaluators with USD savings, CLI/Terraform fixes, and Slack/SNS alerts | `$0.20/hr` per ECS task | `dqvzg4crnxxcwguffdm0qu29z` | `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/cloudtrim-finops:1.0.0` | [cloudtrim-finops/](./cloudtrim-finops/) |
| **[SentinelIAM Audit](https://sentineliam.wooddatafeeds.com/)** | Read-only CIS AWS Foundations security posture auditor (9 checks, 0-100 score, SARIF 2.1.0, CSV/JSON, Slack/SNS alerts) | `$0.25/hr` per ECS task | `ba7ezmxxtyea77rg3fvjpvflf` | `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/sentineliam-audit:1.0.0` | [sentineliam-audit/](./sentineliam-audit/) |

## Open-Source MCP Server (`wooddatafeeds-mcp`)

Give AI agents (Claude Desktop, Cursor, Antigravity, VS Code) live access to Wood Data Feeds AWS Marketplace intelligence APIs (`lookup_sec_form_d`, `lookup_federal_lobbying`, `lookup_clinical_trials`, `lookup_company_profile`, `check_email_domain_security`, `lookup_website_tech_stack`) with 50-100 free calls per month:

- **GitHub:** https://github.com/andrewwaunc/wooddatafeeds-mcp
- **PyPI:** `uvx wooddatafeeds-mcp` (https://pypi.org/project/wooddatafeeds-mcp/)
- **AWS Marketplace Seller Catalog:** https://aws.amazon.com/marketplace/search/results?searchTerms=Wood+Data+Feeds

## Technical Launch Guides (`articles/`)

1. [Deploying VPC-Local LLM Guardrails, PII Tokenization, and Per-Tenant Spend Budgets on AWS ECS Fargate](./articles/01-vpc-local-llm-guardrails-aws-ecs.md)
2. [Auditing 7 High-Yield AWS Cost Waste Patterns Inside Your VPC with Zero Cross-Account IAM Roles](./articles/02-read-only-aws-finops-waste-scanner.md)
3. [Streaming CIS AWS IAM & S3 Security Audits Directly into GitHub Code Scanning via SARIF 2.1.0](./articles/03-cis-aws-iam-auditing-sarif-github.md)
4. [Connecting AI Agents to Live SEC Form D, Lobbying, Clinical Trials, DMARC, and Tech-Stack APIs with `uvx wooddatafeeds-mcp`](./articles/04-mcp-server-aws-marketplace-apis.md)

## Quick Deployment Pattern

1. Subscribe to the product on [AWS Marketplace](https://aws.amazon.com/marketplace/search/results?searchTerms=Wood+Data+Feeds) using your AWS account.
2. Deploy either `cloudformation/ecs-fargate.yaml` or `terraform/main.tf` inside the target product directory.
3. Access `/health`, `/dashboard`, `/metrics`, and API endpoints from inside your VPC or allowed ALB CIDR.

## Support

Email: `contact@wooddatafeeds.com` | Web: https://wooddatafeeds.com
