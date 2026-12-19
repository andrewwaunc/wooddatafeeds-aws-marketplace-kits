# Wood Data Feeds AWS Marketplace Starter Kits

Deployment templates (AWS CloudFormation + Terraform), client SDK integration scripts, CI workflows, and technical launch guides for the **Wood Data Feeds** VPC-local AWS Marketplace Container suite.

Every container runs strictly inside your own AWS account (Amazon ECS on AWS Fargate + Application Load Balancer) with **zero external SaaS data egress**, AWS Enterprise Discount Program (EDP) consolidated billing eligibility, and least-privilege IAM.

## AWS Marketplace Container Products

| Product | Purpose | Pricing (AWS Bill) | Product Code | ECR Image URI | Kit |
|---|---|---|---|---|---|
| **[AegisLLM Guard](https://aegis.wooddatafeeds.com/)** ([AWS Marketplace](https://aws.amazon.com/marketplace/pp/prodview-l42fidcnyuhkg)) | OpenAI-compatible AI/LLM guardrails, 9 PII & secret detectors (tokenization/redaction), prompt-injection defense, and per-tenant USD budgets | `$0.25/hr` per ECS task | `9yy3dafvks5wzmkx871nnyb94` | `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/aegis-llm-guard:1.0.0` | [aegis-llm-guard/](./aegis-llm-guard/) |
| **[CloudTrim FinOps](https://cloudtrim.wooddatafeeds.com/)** ([AWS Marketplace](https://aws.amazon.com/marketplace/pp/prodview-qa23ndjewf7tu)) | Read-only AWS idle resource & cost optimizer across 7 waste evaluators with USD savings, CLI/Terraform fixes, and Slack/SNS alerts | `$0.20/hr` per ECS task | `dqvzg4crnxxcwguffdm0qu29z` | `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/cloudtrim-finops:1.0.0` | [cloudtrim-finops/](./cloudtrim-finops/) |
| **[SentinelIAM Audit](https://sentineliam.wooddatafeeds.com/)** ([AWS Marketplace](https://aws.amazon.com/marketplace/pp/prodview-vccyw6vgc6ctc)) | Read-only CIS AWS Foundations security posture auditor (9 checks, 0-100 score, SARIF 2.1.0, CSV/JSON, Slack/SNS alerts) | `$0.25/hr` per ECS task | `ba7ezmxxtyea77rg3fvjpvflf` | `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/sentineliam-audit:1.0.0` | [sentineliam-audit/](./sentineliam-audit/) |
| **[RAGPrep](https://ragprep.wooddatafeeds.com/)** | VPC-local PDF/DOCX/XLSX/HTML document-to-Markdown parser, 9 PII detectors (`redact` / HMAC `tokenize`), and heading-aware SHA-256 chunker | `$199/mo` or `$1,490/yr` VPC contract | `wmqfwrfzn8unnxdk12gqyshj` | `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/ragprep:1.0.0` | [ragprep/](./ragprep/) |
| **[AuditSnap](https://auditsnap.wooddatafeeds.com/)** | Strictly read-only SOC 2 & HIPAA AWS evidence collector exporting signed, SHA-256 verified auditor `.zip` bundles | `$249/mo` or `$1,790/yr` VPC contract | `pzpzv1eajdt9y6x8sar7ar5u` | `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/auditsnap:1.0.0` | [auditsnap/](./auditsnap/) |

## Open-Source MCP Server (`wooddatafeeds-mcp` v1.1.0)

Give AI agents (Claude Desktop, Cursor, Antigravity, VS Code) 11 live tools across 5 Wood Data Feeds APIs:

- **Zero-Key Free Preview Tools:** `check_tls_security_headers`, `lookup_federal_contracts` (`USAspending.gov`), `lookup_nonprofit_990` (IRS Form 990), `lookup_govcon_nonprofit_profile`, and `check_wooddatafeeds_status`.
- **AWS Marketplace API Key Tools (50-100 free calls/mo):** `lookup_sec_form_d`, `lookup_federal_lobbying`, `lookup_clinical_trials`, `lookup_company_profile`, `check_email_domain_security`, `lookup_website_tech_stack`.
- **GitHub:** https://github.com/andrewwaunc/wooddatafeeds-mcp
- **PyPI:** `uvx wooddatafeeds-mcp` (https://pypi.org/project/wooddatafeeds-mcp/)
- **Live Browser Previews:** https://wooddatafeeds.com/tls-security-api.html and https://wooddatafeeds.com/govcon-nonprofit-api.html

## Technical Launch Guides (`articles/`)

1. [Deploying VPC-Local LLM Guardrails, PII Tokenization, and Per-Tenant Spend Budgets on AWS ECS Fargate](./articles/01-vpc-local-llm-guardrails-aws-ecs.md)
2. [Auditing 7 High-Yield AWS Cost Waste Patterns Inside Your VPC with Zero Cross-Account IAM Roles](./articles/02-read-only-aws-finops-waste-scanner.md)
3. [Streaming CIS AWS IAM & S3 Security Audits Directly into GitHub Code Scanning via SARIF 2.1.0](./articles/03-cis-aws-iam-auditing-sarif-github.md)
4. [Connecting AI Agents to Live SEC Form D, Lobbying, Clinical Trials, DMARC, and Tech-Stack APIs with `uvx wooddatafeeds-mcp`](./articles/04-mcp-server-aws-marketplace-apis.md)
5. [VPC-Local PDF/DOCX Parsing & PII Tokenization for Amazon Bedrock RAG (With Zero SaaS Egress)](./articles/05-vpc-local-rag-pdf-pii-scrubbing-aws-ecs.md)
6. [Collecting 10 Read-Only SOC 2 & HIPAA AWS Evidence Controls Into a Signed ZIP Bundle](./articles/06-automated-soc2-hipaa-aws-evidence-bundles-vpc.md)
7. [How We Took Our CloudFront Site from 47 (F) to 96 (A+) Using a Response Headers Policy](./articles/07-cloudfront-security-headers-47-to-96-a-plus.md)
8. [Automating TLS & HTTP Security Header Gates in GitHub Actions with SARIF](./articles/08-tls-security-headers-github-action-sarif.md)

## Free Security Tools & GitHub Marketplace Action

- **GitHub Action (`v1`):** [TLS & Security Headers Grader](https://github.com/marketplace/actions/tls-security-headers-grader) (`andrewwaunc/tls-security-headers-check-action@v1`)
- **CloudFront Policy Generator:** https://wooddatafeeds.com/cloudfront-headers-generator.html
- **AWS SOC 2 & HIPAA Evidence Checklist:** https://wooddatafeeds.com/aws-soc2-hipaa-checklist.html

## Quick Deployment Pattern

1. Subscribe to the product on [Wood Data Feeds AWS Marketplace Seller Profile](https://aws.amazon.com/marketplace/seller-profile?id=seller-hqrgdkiteswec) using your AWS account (30-day free trials live on all 3 Pay-As-You-Go API listings).
2. Deploy either `cloudformation/ecs-fargate.yaml` or `terraform/main.tf` inside the target product directory.
3. Access `/health`, `/dashboard`, `/metrics`, and API endpoints from inside your VPC or allowed ALB CIDR.

## Support

Email: `contact@wooddatafeeds.com` | Web: https://wooddatafeeds.com
