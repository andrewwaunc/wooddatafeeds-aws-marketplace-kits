---
title: "How We Took Our CloudFront Site from 47 (F) to 96 (A+) Using a Response Headers Policy"
published: false
canonical_url: https://wooddatafeeds.com/guides/cloudfront-security-headers-47-to-96-a-plus.html
description: "A practical walkthrough of taking a static S3 + Amazon CloudFront website from 47/100 (F) to 96/100 (A+) with a single Response Headers Policy, security.txt, and zero origin servers."
tags: aws, cloudfront, security, devsecops
---

When we launched our serverless TLS/SSL & HTTP Security Headers Grader API, the very first domain we tested was our own website (`wooddatafeeds.com`).

Our S3 + Amazon CloudFront static site already terminated **TLS 1.3** and redirected HTTP port 80 to HTTPS (`301`), yet it scored **47 / 100 (`F`)**! Why? Because CloudFront does not emit HTTP security headers by default unless you attach a **Response Headers Policy**, and we hadn't published `/.well-known/security.txt`.

## The 5 Missing Controls Costing 53 Points

Our grader highlighted five straightforward gaps:

1. **Missing `Strict-Transport-Security`** (15 pts)
2. **Missing `Content-Security-Policy`** (12 pts)
3. **Missing `X-Content-Type-Options: nosniff` & `X-Frame-Options` / `frame-ancestors`** (12 pts)
4. **Missing `Referrer-Policy`, `Permissions-Policy`, and `Cross-Origin-Opener-Policy`** (11 pts total)
5. **Missing `/.well-known/security.txt`** (RFC 9116 disclosure file, 5 pts)

## Fix 1: Attach a Custom CloudFront Response Headers Policy (`boto3`)

Because static sites on S3 have no application middleware, CloudFront Response Headers Policies inject every security header at the edge with zero Lambda@Edge cost:

```python
policy_cfg = {
    "Name": "wooddatafeeds-security-headers",
    "SecurityHeadersConfig": {
        "FrameOptions": {"Override": True, "FrameOption": "DENY"},
        "ReferrerPolicy": {"Override": True, "ReferrerPolicy": "strict-origin-when-cross-origin"},
        "ContentSecurityPolicy": {
            "Override": True,
            "ContentSecurityPolicy": (
                "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; "
                "img-src 'self' data: https:; frame-ancestors 'none'; base-uri 'self'"
            ),
        },
        "ContentTypeOptions": {"Override": True},
        "StrictTransportSecurity": {
            "Override": True,
            "IncludeSubdomains": True,
            "Preload": True,
            "AccessControlMaxAgeSec": 31536000,
        },
    },
    "CustomHeadersConfig": {
        "Quantity": 2,
        "Items": [
            {"Header": "Permissions-Policy", "Value": "camera=(), microphone=(), geolocation=()", "Override": True},
            {"Header": "Cross-Origin-Opener-Policy", "Value": "same-origin", "Override": True},
        ],
    },
}
```

## Fix 2: Publish `/.well-known/security.txt`

Uploading a 5-line plain-text RFC 9116 file to `s3://<bucket>/.well-known/security.txt` with `--content-type "text/plain; charset=utf-8"` gives security researchers a verified contact point and recovers the final 5 points:

```text
Contact: mailto:contact@wooddatafeeds.com
Expires: 2027-12-31T23:59:59.000Z
Preferred-Languages: en
Canonical: https://wooddatafeeds.com/.well-known/security.txt
Policy: https://wooddatafeeds.com/
```

## Result: `96 / 100 (A+)` Live in Seconds

After invalidating CloudFront `/*`, re-running our live grader returned **`96 / 100 (A+)`** with zero warnings (`+15` HSTS, `+8` CSP, `+6` XCTO, `+6` XFO, `+5` Referrer-Policy, `+4` Permissions-Policy, `+2` COOP, `+5` `security.txt`).

You can test your own domain for free right now in your browser at **[wooddatafeeds.com/tls-security-api.html](https://wooddatafeeds.com/tls-security-api.html#live-tool)** or automate checks inside Claude, Cursor, or Antigravity via `uvx wooddatafeeds-mcp`.
