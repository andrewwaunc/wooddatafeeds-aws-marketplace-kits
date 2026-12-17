"""Minimal stdlib example calling a deployed AegisLLM Guard proxy.

Standard OpenAI Python SDK drop-in pattern (requires `pip install openai`):
    from openai import OpenAI

    client = OpenAI(
        base_url="http://<alb-dns-name>/v1",
        api_key="not-needed-with-bedrock",
        default_headers={"X-Tenant-ID": "engineering"},
    )
    resp = client.chat.completions.create(
        model="anthropic.claude-3-5-sonnet-20241022-v2:0",
        messages=[{"role": "user", "content": "Email alice@example.com about ticket 42"}],
    )
"""

from __future__ import annotations

import json
import os
import urllib.request


BASE_URL = os.environ.get("AEGIS_BASE_URL", "http://localhost:8080").rstrip("/")
TENANT_ID = os.environ.get("AEGIS_TENANT_ID", "demo-team")
MODEL = os.environ.get("AEGIS_MODEL", "mock-gpt-4o-mini")


def main() -> None:
    with urllib.request.urlopen(f"{BASE_URL}/health", timeout=10) as resp:
        print("Health:", resp.read().decode("utf-8"))

    payload = {
        "model": MODEL,
        "messages": [
            {
                "role": "user",
                "content": "Summarize the onboarding note for alice@example.com (SSN 123-45-6789).",
            }
        ],
    }
    req = urllib.request.Request(
        f"{BASE_URL}/v1/chat/completions",
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "X-Tenant-ID": TENANT_ID,
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        body = json.loads(resp.read().decode("utf-8"))
        print(json.dumps(body, indent=2))


if __name__ == "__main__":
    main()
