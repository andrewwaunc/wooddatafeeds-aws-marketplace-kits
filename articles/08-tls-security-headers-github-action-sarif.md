# Automating TLS & HTTP Security Header Gates in GitHub Actions with SARIF

Fixing HTTP security headers once is easy. Keeping them intact across CloudFront policy updates, Terraform refactors, and ACM certificate renewals is what prevents regressions in production.

We built and published [**TLS & Security Headers Grader**](https://github.com/marketplace/actions/tls-security-headers-grader) (`andrewwaunc/tls-security-headers-check-action@v1`) — a zero-dependency GitHub Marketplace Action powered by pure Python 3 standard library that grades public domains `0-100` (`A+` to `F`), posts a Markdown table to the GitHub Step Summary, blocks merges/schedules on failing thresholds, and exports standard **SARIF 2.1.0** findings for GitHub Code Scanning.

## What It Checks

- **TLS Protocol & Cipher Suites (20 pts):** TLS 1.3 vs 1.2 and AEAD cipher suites.
- **Certificate Validity & Expiry (15 pts):** Trusted chain verification, issuer, SAN count, and `days_remaining`.
- **HTTP-to-HTTPS Redirect (10 pts):** Port 80 redirect check.
- **Security Headers & Browser Isolation (50 pts):** HSTS (`max-age`, `includeSubDomains`, `preload`), Content-Security-Policy, `X-Content-Type-Options`, `X-Frame-Options` / `frame-ancestors`, `Referrer-Policy`, `Permissions-Policy`, and `Cross-Origin-Opener-Policy`.
- **RFC 9116 Disclosure (5 pts):** Verified `/.well-known/security.txt` with a `Contact` directive.

## Drop-In Workflow (Zero API Key Required to Start)

Out of the box, the action uses the rate-limited Wood Data Feeds free preview (`20 checks/hour` per source IP). Add an optional AWS Marketplace `api-key` secret when you scale to larger domain inventories.

```yaml
name: TLS & Security Headers Gate

on:
  push:
    branches: [main]
  schedule:
    - cron: "0 12 * * 1"

jobs:
  tls-audit:
    runs-on: ubuntu-latest
    permissions:
      security-events: write
    steps:
      - name: Grade production domains
        uses: andrewwaunc/tls-security-headers-check-action@v1
        with:
          domains: |
            example.com
            api.example.com
          min-score: "85"
          min-grade: "A"
          min-cert-days: "21"
          sarif-file: tls-security.sarif

      - name: Upload SARIF to GitHub Code Scanning
        if: always()
        uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: tls-security.sarif
```

## Generate a CloudFront A+ Policy in 60 Seconds

If a domain fails HSTS, CSP, `Permissions-Policy`, or `COOP`, build a ready-to-apply `ResponseHeadersPolicy` in AWS CLI JSON, Terraform HCL, or CloudFormation YAML using our free browser tool:

- **CloudFront Security Headers Policy Generator:** https://wooddatafeeds.com/cloudfront-headers-generator.html
- **Live Browser TLS & Header Grader:** https://wooddatafeeds.com/tls-security-api.html#live-tool
- **Full 47 (F) to 96 (A+) Case Study:** https://wooddatafeeds.com/guides/cloudfront-security-headers-47-to-96-a-plus.html

## Related AWS Security & Compliance Tools

- **Interactive AWS SOC 2 & HIPAA Evidence Checklist (10 controls + read-only CLI exports):** https://wooddatafeeds.com/aws-soc2-hipaa-checklist.html
- **30-Day AWS Marketplace Free Trials:**
  - [Email Domain Security Check API (SPF, DKIM, DMARC)](https://aws.amazon.com/marketplace/pp/prodview-2nbjfnmlcl6ze)
  - [Company Public Records API (Form D, Lobbying, Clinical Trials)](https://aws.amazon.com/marketplace/pp/prodview-4pfu3azevkfli)
  - [Website Tech Stack Lookup API](https://aws.amazon.com/marketplace/pp/prodview-nh2zqakqc5o3u)
- **All Live AWS Marketplace Listings:** https://aws.amazon.com/marketplace/seller-profile?id=seller-hqrgdkiteswec
