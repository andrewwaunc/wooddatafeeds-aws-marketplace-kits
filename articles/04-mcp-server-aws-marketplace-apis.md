---
title: "wooddatafeeds-mcp: Give AI Agents Live SEC Form D, Lobbying, Clinical Trials, DMARC & Wappalyzer Lookups"
published: false
canonical_url: https://wooddatafeeds.com/guides/mcp-server-aws-marketplace-apis.html
description: "An open-source MCP server (`uvx wooddatafeeds-mcp`) connecting Claude Desktop, Cursor, Antigravity, and VS Code to AWS Marketplace data APIs with 50-100 free calls/month."
tags: mcp, ai, python, aws
---

AI coding and research agents are great at reasoning over context you give them, yet they stall whenever a workflow needs structured live intelligence:

- Has this private startup filed an SEC EDGAR Form D fundraise recently?
- Which companies or trade groups filed federal lobbying disclosures (`lda.gov`) on this policy?
- What clinical trials is a biotech sponsoring on ClinicalTrials.gov?
- Does a vendor domain actually enforce SPF, DKIM, DMARC (`p=reject`), MTA-STS, and DNSSEC?
- What CMS, analytics, CDN, and frontend frameworks run on a target domain?

We packaged our three live AWS Marketplace intelligence APIs into one MIT-licensed Model Context Protocol server: **[wooddatafeeds-mcp](https://github.com/andrewwaunc/wooddatafeeds-mcp)** (`io.github.andrewwaunc/wooddatafeeds-mcp` on the Official MCP Registry and `wooddatafeeds-mcp` on PyPI).

## 60-Second Install (`uvx`)

Add this block to your MCP client configuration (Claude Desktop, Cursor, Antigravity, or VS Code):

```json
{
  "mcpServers": {
    "wooddatafeeds": {
      "command": "uvx",
      "args": ["wooddatafeeds-mcp"],
      "env": {
        "WOODDATAFEEDS_PUBLIC_RECORDS_API_KEY": "your-key-from-aws-marketplace",
        "WOODDATAFEEDS_EMAIL_SECURITY_API_KEY": "your-key-from-aws-marketplace",
        "WOODDATAFEEDS_TECHSTACK_API_KEY": "your-key-from-aws-marketplace"
      }
    }
  }
}
```

Want to verify connectivity before subscribing to any API? `check_wooddatafeeds_status` runs completely free with zero API keys configured.

## 7 Included MCP Tools & Built-In Free Tiers

| Tool | What It Queries | AWS Marketplace Free Tier |
|---|---|---|
| `lookup_sec_form_d` | Live SEC EDGAR Form D private offerings (`limit` 1-10) | 50/mo free, then `$0.02` |
| `lookup_federal_lobbying` | Federal Lobbying Disclosure Act filings (`lda.gov`) | 50/mo free, then `$0.02` |
| `lookup_clinical_trials` | ClinicalTrials.gov sponsored/collaborative studies (`limit` 1-25) | 50/mo free, then `$0.02` |
| `lookup_company_profile` | Unified SEC Form D + lobbying + clinical trials snapshot | 50/mo free, then `$0.05` |
| `check_email_domain_security` | Passive 0-100 (A-F) SPF/DKIM/DMARC/MTA-STS/TLS-RPT/BIMI/DNSSEC grader | 100/mo free, then `$0.01` |
| `lookup_website_tech_stack` | 7,700+ web technologies with version & confidence (`robots.txt` compliant) | 100/mo free, then `$0.01` |
| `check_wooddatafeeds_status` | Live `/health` check across all 3 APIs + key configuration status | Always free |

Failed 4xx/5xx queries are never billed, and usage flows straight onto your existing AWS account invoice with zero separate SaaS contracts.

## Links

- **GitHub:** https://github.com/andrewwaunc/wooddatafeeds-mcp
- **PyPI:** https://pypi.org/project/wooddatafeeds-mcp/
- **AWS Marketplace APIs & Containers:** https://aws.amazon.com/marketplace/search/results?searchTerms=Wood+Data+Feeds
- **Starter Infrastructure Kits (CloudFormation & Terraform):** https://github.com/andrewwaunc/wooddatafeeds-aws-marketplace-kits
