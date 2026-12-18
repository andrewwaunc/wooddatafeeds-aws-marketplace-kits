"""Sample Python client posting a Markdown/text document to RAGPrep /v1/chunk."""

from __future__ import annotations

import json
import os
import urllib.request

RAGPREP_URL = os.environ.get("RAGPREP_URL", "http://localhost:8080").rstrip("/")
ADMIN_KEY = os.environ.get("RAGPREP_ADMIN_API_KEY", "ragprep-admin-change-me")

SAMPLE_DOC = """# Patient Intake Policy

Submit onboarding requests to compliance@example.com or call 415-555-0199.
Test SSN 123-45-6789 and AWS key AKIAIOSFODNN7EXAMPLE must be scrubbed before embedding.

## Vector Indexing Rules

Keep sections under 1,000 characters so semantic retrieval preserves heading context.
"""


def main() -> int:
    payload = {
        "filename": "intake-policy.md",
        "text": SAMPLE_DOC,
        "pii_mode": "redact",
        "chunk_size": 500,
        "chunk_overlap": 80,
    }
    req = urllib.request.Request(
        f"{RAGPREP_URL}/v1/chunk",
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "X-Admin-Key": ADMIN_KEY,
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=15) as resp:
        result = json.loads(resp.read().decode("utf-8"))

    print("Filename:", result.get("filename"), "| Chunks:", result.get("chunk_count"))
    print("PII Counts:", json.dumps(result.get("pii_counts", {})))
    for chunk in result.get("chunks", []):
        print(f"- [{chunk.get('sha256', '')[:12]}] ({chunk.get('heading', '')}): {chunk.get('text', '')[:90]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
