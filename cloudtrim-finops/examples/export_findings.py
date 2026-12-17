"""Trigger an on-demand CloudTrim FinOps scan and export JSON/CSV findings."""

from __future__ import annotations

import json
import os
import pathlib
import urllib.request


BASE_URL = os.environ.get("CLOUDTRIM_BASE_URL", "http://localhost:8080").rstrip("/")
ADMIN_KEY = os.environ.get("CLOUDTRIM_ADMIN_KEY", "cloudtrim-admin-change-me")
EXPORT_CSV_PATH = os.environ.get("CLOUDTRIM_CSV_OUT", "")


def _request(path: str, method: str = "GET") -> bytes:
    req = urllib.request.Request(
        f"{BASE_URL}{path}",
        headers={"X-Admin-Key": ADMIN_KEY},
        method=method,
    )
    with urllib.request.urlopen(req, timeout=60) as resp:
        return resp.read()


def main() -> None:
    _request("/api/scans/run", method="POST")
    report = json.loads(_request("/api/export/json").decode("utf-8"))
    summary = report.get("summary", {})
    findings = report.get("findings", [])

    print("# CloudTrim FinOps Audit Summary")
    print(f"- Open findings: {summary.get('open_findings', len(findings))}")
    print(f"- Estimated monthly waste: ${summary.get('monthly_waste_usd', 0):.2f}")
    print(f"- Estimated annual savings: ${summary.get('annual_savings_usd', 0):.2f}")
    print()

    for item in findings[:10]:
        print(
            f"- [{item.get('severity', 'info')}] {item.get('resource_type', '')} "
            f"`{item.get('resource_id', '')}` (${item.get('monthly_savings_usd', 0):.2f}/mo): "
            f"{item.get('title', '')}"
        )

    if EXPORT_CSV_PATH:
        csv_bytes = _request("/api/export/csv")
        pathlib.Path(EXPORT_CSV_PATH).write_bytes(csv_bytes)
        print(f"\nSaved CSV export to {EXPORT_CSV_PATH}")


if __name__ == "__main__":
    main()
