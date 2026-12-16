"""Shared App Store Connect API client for the iOS release scripts.

Imported by upload_ios_testflight.py, release_ios_app_store.py and
upload_app_store_listing.py (uv runs each script with its own directory on
sys.path). Auth: an App Store Connect API key, see README "Publishing to
TestFlight".
"""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import sys
import time
from pathlib import Path

import jwt
import requests

BUNDLE_ID = "parkour.spot"
REPO_ROOT = Path(__file__).resolve().parent.parent
API = "https://api.appstoreconnect.apple.com/v1"
# Apple accepts tokens that live at most 20 minutes; a new one is made per call.
TOKEN_LIFETIME_SECONDS = 15 * 60


class ApiError(Exception):
    def __init__(self, response: requests.Response) -> None:
        self.status = response.status_code
        try:
            errors = response.json().get("errors", [])
            detail = "; ".join(
                e.get("detail") or e.get("title") or e.get("code", "") for e in errors
            )
        except ValueError:
            detail = response.text[:300]
        super().__init__(f"HTTP {self.status}: {detail or response.reason}")


class AppStoreConnect:
    def __init__(self, key_id: str, issuer_id: str, key_path: Path) -> None:
        self.key_id = key_id
        self.issuer_id = issuer_id
        self.private_key = key_path.read_text(encoding="utf-8")
        self.session = requests.Session()

    def _token(self) -> str:
        now = int(time.time())
        return jwt.encode(
            {
                "iss": self.issuer_id,
                "iat": now,
                "exp": now + TOKEN_LIFETIME_SECONDS,
                "aud": "appstoreconnect-v1",
            },
            self.private_key,
            algorithm="ES256",
            headers={"kid": self.key_id, "typ": "JWT"},
        )

    def request(self, method: str, path: str, **kwargs) -> dict:
        url = path if path.startswith("https://") else f"{API}{path}"
        response = self.session.request(
            method,
            url,
            headers={"Authorization": f"Bearer {self._token()}"},
            timeout=60,
            **kwargs,
        )
        if response.status_code >= 400:
            raise ApiError(response)
        return response.json() if response.content else {}

    def get(self, path: str, **params) -> dict:
        return self.request("GET", path, params=params)

    def get_all(self, path: str, **params) -> list[dict]:
        """Every item of a list endpoint, following `links.next`."""
        params.setdefault("limit", 200)
        page = self.get(path, **params)
        items = list(page.get("data", []))
        while page.get("links", {}).get("next"):
            page = self.request("GET", page["links"]["next"])
            items.extend(page.get("data", []))
        return items

    def post(self, path: str, body: dict) -> dict:
        return self.request("POST", path, json=body)

    def patch(self, path: str, body: dict) -> dict:
        return self.request("PATCH", path, json=body)

    def delete(self, path: str) -> dict:
        return self.request("DELETE", path)

    @staticmethod
    def upload_parts(operations: list[dict], data: bytes) -> None:
        """Send a file to the upload operations Apple handed out for it."""
        for op in operations:
            chunk = data[op["offset"] : op["offset"] + op["length"]]
            headers = {h["name"]: h["value"] for h in op.get("requestHeaders", [])}
            response = requests.request(
                op["method"], op["url"], data=chunk, headers=headers, timeout=120
            )
            if response.status_code >= 400:
                raise ApiError(response)

    def upload_asset(self, create_path: str, rel_name: str, rel_type: str,
                     rel_id: str, asset_type: str, file: Path) -> dict:
        """Reserve, upload and commit a screenshot-like asset (Apple's
        three-step upload). Returns the committed asset."""
        data = file.read_bytes()
        reservation = self.post(
            create_path,
            {
                "data": {
                    "type": asset_type,
                    "attributes": {"fileName": file.name, "fileSize": len(data)},
                    "relationships": {
                        rel_name: {"data": {"type": rel_type, "id": rel_id}}
                    },
                }
            },
        )["data"]
        self.upload_parts(reservation["attributes"]["uploadOperations"], data)
        return self.patch(
            f"{create_path}/{reservation['id']}",
            {
                "data": {
                    "type": asset_type,
                    "id": reservation["id"],
                    "attributes": {
                        "uploaded": True,
                        "sourceFileChecksum": hashlib.md5(data).hexdigest(),
                    },
                }
            },
        )["data"]


def pubspec_version() -> tuple[str, str]:
    text = (REPO_ROOT / "pubspec.yaml").read_text(encoding="utf-8")
    match = re.search(r"^version:\s*([^\s+]+)\+(\d+)\s*$", text, re.MULTILINE)
    if not match:
        sys.exit("❌ Could not read `version: x.y.z+N` from pubspec.yaml")
    return match.group(1), match.group(2)


def dotenv_value(name: str) -> str | None:
    """Value from the environment, else from .env (the build script reads it too)."""
    if os.environ.get(name):
        return os.environ[name]
    env_file = REPO_ROOT / ".env"
    if not env_file.is_file():
        return None
    for line in env_file.read_text(encoding="utf-8").splitlines():
        match = re.match(rf"^\s*{re.escape(name)}\s*=\s*(.*?)\s*$", line)
        if match:
            return match.group(1).strip("'\"") or None
    return None


def default_key() -> Path | None:
    keys = sorted(REPO_ROOT.glob("AuthKey_*.p8"))
    return keys[0] if len(keys) == 1 else None


def add_auth_args(parser: argparse.ArgumentParser) -> None:
    parser.add_argument(
        "--key",
        type=Path,
        default=Path(os.environ["ASC_KEY_PATH"])
        if os.environ.get("ASC_KEY_PATH")
        else default_key(),
        help="App Store Connect API key (default: $ASC_KEY_PATH or the one "
        "AuthKey_*.p8 in the repo root)",
    )
    parser.add_argument(
        "--key-id",
        help="API key ID (default: $ASC_KEY_ID or taken from AuthKey_<KEY_ID>.p8)",
    )
    parser.add_argument(
        "--issuer",
        help="Issuer ID (default: ASC_ISSUER_ID from the environment or .env)",
    )


def client_from_args(args: argparse.Namespace) -> AppStoreConnect:
    if args.key is None or not args.key.is_file():
        sys.exit(
            "❌ App Store Connect API key not found. Save it as "
            "AuthKey_<KEY_ID>.p8 in the repo root, or set ASC_KEY_PATH / --key "
            '(see README "Publishing to TestFlight").'
        )
    key_id = args.key_id or os.environ.get("ASC_KEY_ID")
    if not key_id:
        match = re.fullmatch(r"AuthKey_(\w+)\.p8", args.key.name)
        key_id = match.group(1) if match else None
    if not key_id:
        sys.exit("❌ Unknown API key ID: set ASC_KEY_ID or pass --key-id")
    issuer = args.issuer or dotenv_value("ASC_ISSUER_ID")
    if not issuer:
        sys.exit(
            "❌ Unknown issuer ID: set ASC_ISSUER_ID in .env or the environment, "
            "or pass --issuer (App Store Connect → Users and Access → "
            "Integrations, above the key list)"
        )
    args.key_id, args.issuer = key_id, issuer
    return AppStoreConnect(key_id, issuer, args.key)


def explain_auth_error(error: ApiError) -> None:
    if error.status in (401, 403):
        print(
            "   Check the key ID, issuer ID and .p8 file, and that the key "
            "has the App Manager role (Users and Access → Integrations).",
            file=sys.stderr,
        )


def find_app(asc: AppStoreConnect) -> str:
    apps = asc.get("/apps", **{"filter[bundleId]": BUNDLE_ID, "fields[apps]": "name"})
    if not apps.get("data"):
        sys.exit(
            f"❌ No app with bundle ID {BUNDLE_ID} in App Store Connect, or the "
            "API key has no access to it. Create the app first (Apps → +)."
        )
    return apps["data"][0]["id"]


def find_build(asc: AppStoreConnect, app_id: str, version: str, build: str) -> dict | None:
    builds = asc.get(
        "/builds",
        **{
            "filter[app]": app_id,
            "filter[version]": build,
            "filter[preReleaseVersion.version]": version,
            "filter[preReleaseVersion.platform]": "IOS",
            "fields[builds]": "version,processingState,expired",
        },
    )
    data = builds.get("data", [])
    return data[0] if data else None


# App Store versions whose metadata and build can still change.
EDITABLE_VERSION_STATES = {
    "PREPARE_FOR_SUBMISSION",
    "DEVELOPER_REJECTED",
    "REJECTED",
    "METADATA_REJECTED",
    "INVALID_BINARY",
}


def version_state(version: dict) -> str:
    attributes = version["attributes"]
    return attributes.get("appVersionState") or attributes.get("appStoreState") or ""


def app_store_versions(asc: AppStoreConnect, app_id: str) -> list[dict]:
    return asc.get_all(
        f"/apps/{app_id}/appStoreVersions",
        **{
            "filter[platform]": "IOS",
            "fields[appStoreVersions]": "versionString,appStoreState,appVersionState,releaseType",
        },
    )


def editable_version(asc: AppStoreConnect, app_id: str) -> dict | None:
    for version in app_store_versions(asc, app_id):
        if version_state(version) in EDITABLE_VERSION_STATES:
            return version
    return None
