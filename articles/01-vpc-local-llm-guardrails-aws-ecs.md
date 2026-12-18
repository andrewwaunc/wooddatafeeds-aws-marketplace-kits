---
title: "How to Deploy VPC-Local LLM Guardrails, PII Tokenization, and Spend Budgets on AWS ECS Fargate"
published: false
canonical_url: https://wooddatafeeds.com/guides/vpc-local-llm-guardrails-aws-ecs.html
description: "Stop sending raw customer PII to third-party AI gateways. Run an OpenAI-compatible guardrails and budget proxy inside your own AWS VPC in front of Amazon Bedrock or OpenAI."
tags: aws, ai, security, llm
---

Teams connecting internal apps, RAG pipelines, and coding assistants to foundation models quickly hit three blockers:

1. **Sensitive data leakage:** Support emails, SSNs, primary account numbers (PAN), API keys, and JWTs slip directly into user prompts.
2. **External SaaS gateway sprawl:** Routing confidential company prompts through a multi-tenant third-party AI gateway creates another compliance boundary and procurement cycle.
3. **Runaway token bills:** One recursive agent loop can exhaust a monthly LLM budget overnight unless per-tenant caps are enforced at the proxy layer.

We built **[AegisLLM Guard](https://aegis.wooddatafeeds.com/)** as a self-contained AWS Marketplace Container that runs inside **your own AWS VPC** on Amazon ECS Fargate with zero external telemetry.

## Architecture: One-Line Swap on Existing OpenAI Clients

```text
Your App / Agent (OpenAI SDK, LangChain, LiteLLM)
        |  base_url = "http://<internal-alb>/v1"
        v
+----------------------------------------------------+
|  Your AWS VPC (ECS Fargate - AegisLLM Guard)       |
|  1. Inspect for prompt injection / blocked models  |
|  2. Scrub & reversibly tokenize 9 PII types        |
|  3. Enforce per-tenant daily/monthly USD caps      |
|  4. Route via VPC -> Amazon Bedrock or OpenAI      |
|  5. Restore tokenized entities before returning    |
+----------------------------------------------------+
```

Because AegisLLM Guard exposes drop-in `/v1/chat/completions` and `/v1/models` endpoints, application code needs only a `base_url` change:

```python
from openai import OpenAI

client = OpenAI(
    base_url="http://<alb-dns-name>/v1",
    api_key="bedrock-iam-authenticated",
    default_headers={"X-Tenant-ID": "product-analytics"},
)
```

## Reversible Tokenization vs. Permanent Redaction

Permanent `[REDACTED_EMAIL]` placeholders often break downstream LLM reasoning when a model needs to reference two distinct entities in the same thread (for example, `"alice@example.com"` vs. `"bob@example.com"`).

With reversible tokenization enabled, AegisLLM Guard deterministically replaces each detected match inside the request context:

- `"alice@example.com"` -> `<PII_EMAIL_1>`
- `"bob@example.com"` -> `<PII_EMAIL_2>`
- `"AKIA..."` -> `<PII_AWS_ACCESS_KEY_1>`

Only the synthetic placeholders leave your VPC toward the upstream model. When the completion returns, AegisLLM Guard swaps the placeholders back before your caller receives the JSON response. Across 9 built-in detectors (emails, phone numbers, SSNs, Luhn-validated primary account numbers, IPv4 addresses, AWS access keys, bearer/API keys, JWTs, and IBANs), raw secrets stay inside your memory space.

## Deploy in Minutes with CloudFormation or Terraform

All deployment templates live in the open starter repository:

- **Starter Kit Repo:** https://github.com/andrewwaunc/wooddatafeeds-aws-marketplace-kits/tree/main/aegis-llm-guard
- **CloudFormation Template:** `aegis-llm-guard/cloudformation/ecs-fargate.yaml`
- **Terraform Module:** `aegis-llm-guard/terraform/main.tf`

Billing flows onto your existing AWS Marketplace invoice at `$0.25/hr` per ECS task (AWS Enterprise Discount Program eligible), with no separate SaaS contract.

## Try It Locally or Subscribe on AWS

- Product overview & `/ecs-fargate.yaml` download: https://aegis.wooddatafeeds.com/
- AWS Marketplace search: https://aws.amazon.com/marketplace/search/results?searchTerms=AegisLLM+Guard
