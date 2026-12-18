---
title: "VPC-Local PDF/DOCX Parsing & PII Tokenization for Amazon Bedrock RAG (With Zero SaaS Egress)"
published: false
canonical_url: https://wooddatafeeds.com/guides/vpc-local-rag-pdf-pii-scrubbing-aws-ecs.html
description: "Parse PDF, DOCX, XLSX, HTML, and Markdown inside your AWS VPC with RAGPrep, scrub 9 PII/secret types, and generate heading-aware SHA-256 chunks before indexing."
tags: aws, rag, ai, security
---

Every RAG pipeline starts with the same messy problem: contracts arrive as PDFs, SOPs live in DOCX and HTML, financial models sit in XLSX sheets, and raw documents routinely contain customer emails, SSNs, phone numbers, primary account numbers (PAN), and stray API keys.

Routing those files through third-party SaaS document-parsing APIs expands your security boundary and compliance scope before a single vector ever hits Amazon Bedrock or OpenSearch. **[RAGPrep](https://ragprep.wooddatafeeds.com/)** solves ingestion completely inside your own AWS VPC on ECS Fargate.

## Architecture: Document Ingestion Without Data Leaving Your VPC

1. Send files directly (`multipart/form-data` or JSON) to `POST /v1/chunk`, or trigger S3 batch ingestion via `POST /v1/s3/process`.
2. RAGPrep extracts structured Markdown across PDF (`pypdf`), DOCX (`python-docx`), XLSX (`openpyxl`), CSV, HTML, JSON, Markdown, and plain text.
3. Nine built-in regex/checksum detectors identify emails, phones, SSNs, IPv4 addresses, primary account numbers (PAN), AWS access keys, bearer/sk tokens, and dates of birth, operating in `redact`, reversible HMAC-SHA256 `tokenize`, or `off` modes.
4. Heading-aware chunking splits documents on section boundaries while assigning deterministic `SHA-256` chunk IDs for clean incremental vector updates.

## Example Client Request (`POST /v1/chunk`)

Using `ragprep/examples/rag_ingest_example.py` from [wooddatafeeds-aws-marketplace-kits](https://github.com/andrewwaunc/wooddatafeeds-aws-marketplace-kits):

```python
payload = {
    "filename": "intake-policy.md",
    "text": sample_doc,
    "pii_mode": "redact",
    "chunk_size": 500,
    "chunk_overlap": 80,
}
req = urllib.request.Request(
    f"{RAGPREP_URL}/v1/chunk",
    data=json.dumps(payload).encode("utf-8"),
    headers={"Content-Type": "application/json", "X-Admin-Key": ADMIN_KEY},
    method="POST",
)
```

Every job writes metadata-only audit statistics (byte sizes, chunk counts, PII counts — never raw document text) to local SQLite and exports Prometheus counters at `GET /metrics`.

## Deploy Inside Your VPC

Both CloudFormation (`ragprep/cloudformation/ecs-fargate.yaml`) and Terraform (`ragprep/terraform/main.tf`) templates are open source under MIT in [wooddatafeeds-aws-marketplace-kits](https://github.com/andrewwaunc/wooddatafeeds-aws-marketplace-kits/tree/main/ragprep). Check [ragprep.wooddatafeeds.com](https://ragprep.wooddatafeeds.com/) for full environment options and AWS Marketplace contract details.
