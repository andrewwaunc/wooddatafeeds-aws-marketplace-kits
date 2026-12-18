# RAGPrep Starter Kit

Deploy **RAGPrep** inside your own AWS VPC on Amazon ECS Fargate to parse PDF, DOCX, XLSX, CSV, HTML, and Markdown documents, scrub or reversibly tokenize 9 PII/secret types, and emit deterministic heading-aware RAG chunks without external SaaS egress.

- **Product Page:** https://ragprep.wooddatafeeds.com/
- **AWS Marketplace Container:** `709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/ragprep:1.0.0` (Product Code `wmqfwrfzn8unnxdk12gqyshj`)

## Included Templates & Examples

- `cloudformation/ecs-fargate.yaml` - Ready-to-deploy ECS Fargate + ALB stack with optional scoped S3 bucket policy.
- `terraform/` - Modular Terraform configuration (`main.tf`, `variables.tf`, `outputs.tf`).
- `examples/rag_ingest_example.py` - Python client calling `POST /v1/chunk` and printing SHA-256 chunk hashes and PII redaction counts.
