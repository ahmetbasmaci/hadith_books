#!/usr/bin/env python3
"""Ensure an IOS_APP_STORE provisioning profile exists for BUNDLE_ID via App Store Connect API."""

import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

try:
    import jwt  # PyJWT
except ImportError:
    print("PyJWT is required. Install with: pip3 install pyjwt cryptography", file=sys.stderr)
    sys.exit(1)

ASC_BASE = "https://api.appstoreconnect.apple.com/v1"


def load_private_key(raw: str) -> str:
    raw = raw.strip()
    if raw.startswith("@file:"):
        path = raw[len("@file:") :].strip()
        with open(path, "r", encoding="utf-8") as f:
            return f.read()
    return raw.replace("\\n", "\n")


def make_token(issuer_id: str, key_id: str, private_key: str) -> str:
    now = int(time.time())
    payload = {
        "iss": issuer_id,
        "iat": now,
        "exp": now + 1200,
        "aud": "appstoreconnect-v1",
    }
    return jwt.encode(payload, private_key, algorithm="ES256", headers={"kid": key_id})


def asc_request(method: str, path: str, token: str, body: dict | None = None) -> dict:
    url = f"{ASC_BASE}{path}"
    data = json.dumps(body).encode("utf-8") if body is not None else None
    req = urllib.request.Request(
        url,
        data=data,
        method=method,
        headers={
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(req) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        err_body = e.read().decode("utf-8", errors="replace")
        print(f"ASC API error {e.code} on {method} {path}: {err_body}", file=sys.stderr)
        sys.exit(1)


def main() -> None:
    issuer_id = os.environ["APP_STORE_CONNECT_ISSUER_ID"]
    key_id = os.environ["APP_STORE_CONNECT_KEY_IDENTIFIER"]
    private_key = load_private_key(os.environ["APP_STORE_CONNECT_PRIVATE_KEY"])
    bundle_id = os.environ["BUNDLE_ID"]

    token = make_token(issuer_id, key_id, private_key)

    # 1. Find Bundle ID resource
    qs = urllib.parse.urlencode({"filter[identifier]": bundle_id})
    bundle_resp = asc_request("GET", f"/bundleIds?{qs}", token)
    bundles = [b for b in bundle_resp.get("data", []) if b["attributes"]["identifier"] == bundle_id]
    if not bundles:
        print(f"Bundle ID '{bundle_id}' not found in Apple Developer Portal.", file=sys.stderr)
        sys.exit(1)
    bundle_res_id = bundles[0]["id"]
    print(f"Found Bundle ID resource: {bundle_res_id} ({bundle_id})")

    # 2. Check for existing active IOS_APP_STORE profile for this bundle ID
    profiles_resp = asc_request("GET", "/profiles?include=bundleId&limit=200", token)
    for prof in profiles_resp.get("data", []):
        attrs = prof.get("attributes", {})
        if attrs.get("profileType") != "IOS_APP_STORE" or attrs.get("profileState") != "ACTIVE":
            continue
        rel = prof.get("relationships", {}).get("bundleId", {}).get("data") or {}
        if rel.get("id") == bundle_res_id:
            print(f"Active IOS_APP_STORE profile already exists: {attrs.get('name')} ({prof['id']})")
            return

    # 3. Find an active Apple Distribution certificate
    certs_resp = asc_request("GET", "/certificates?filter[certificateType]=DISTRIBUTION&limit=50", token)
    certs = certs_resp.get("data", [])
    if not certs:
        print("No Apple Distribution certificate found on this team.", file=sys.stderr)
        sys.exit(1)
    cert_id = certs[0]["id"]
    print(f"Using Apple Distribution certificate: {cert_id}")

    # 4. Create the IOS_APP_STORE provisioning profile
    profile_name = f"{bundle_id.replace('.', '_')}_AppStore"
    payload = {
        "data": {
            "type": "profiles",
            "attributes": {
                "name": profile_name,
                "profileType": "IOS_APP_STORE",
            },
            "relationships": {
                "bundleId": {"data": {"type": "bundleIds", "id": bundle_res_id}},
                "certificates": {"data": [{"type": "certificates", "id": cert_id}]},
            },
        }
    }
    created = asc_request("POST", "/profiles", token, payload)
    print(f"Created IOS_APP_STORE profile: {created['data']['attributes']['name']} ({created['data']['id']})")


if __name__ == "__main__":
    main()
