"""Trigger an AuditSnap compliance collection and verify SHA-256 hashes in the ZIP bundle."""

from __future__ import annotations

import hashlib
import io
import json
import os
import urllib.request
import zipfile

AUDITSNAP_URL = os.environ.get("AUDITSNAP_URL", "http://localhost:8080").rstrip("/")
ADMIN_KEY = os.environ.get("AUDITSNAP_ADMIN_API_KEY", "auditsnap-admin-change-me")


def main() -> int:
    req = urllib.request.Request(
        f"{AUDITSNAP_URL}/api/collect",
        data=json.dumps({}).encode("utf-8"),
        headers={"Content-Type": "application/json", "X-Admin-Key": ADMIN_KEY},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        bundle = json.loads(resp.read().decode("utf-8"))

    bundle_id = bundle["bundle_id"]
    print(f"Bundle {bundle_id} | Score: {bundle.get('compliance_score')} / 100")

    zip_req = urllib.request.Request(
        f"{AUDITSNAP_URL}/api/bundles/{bundle_id}/zip",
        headers={"X-Admin-Key": ADMIN_KEY},
    )
    with urllib.request.urlopen(zip_req, timeout=30) as zresp:
        raw_zip = zresp.read()

    with zipfile.ZipFile(io.BytesIO(raw_zip), "r") as zf:
        manifest = json.loads(zf.read("MANIFEST.sha256.json").decode("utf-8"))
        files = manifest.get("files", {})
        for arcname, expected_sha in files.items():
            actual_sha = hashlib.sha256(zf.read(arcname)).hexdigest()
            assert actual_sha == expected_sha, f"Checksum mismatch for {arcname}"
        print(f"Verified {len(files)} files in signed auditor ZIP bundle.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
