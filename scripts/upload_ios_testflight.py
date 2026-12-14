#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = [
#   "pyjwt[crypto]>=2.8",
#   "requests>=2.31",
# ]
# ///
"""Upload the iOS IPA to App Store Connect and hand it to TestFlight testers.

Build first with ./scripts/build_ios_production.sh, then:

    ./scripts/upload_ios_testflight.py                         # upload, wait for processing
    ./scripts/upload_ios_testflight.py --notes "Bug fixes"     # en-US "What to Test"
    ./scripts/upload_ios_testflight.py --group "Team"          # also add to a TestFlight group
    ./scripts/upload_ios_testflight.py --dry-run               # validate the IPA, don't upload
    ./scripts/upload_ios_testflight.py --promote --group "Beta testers"
        # give the already-uploaded pubspec build to another group (no upload);
        # external groups submit the build for Beta App Review

Auth: an App Store Connect API key (Users and Access → Integrations → App Store
Connect API, role App Manager). Save the .p8 as AuthKey_<KEY_ID>.p8 in the repo
root (gitignored) and set ASC_ISSUER_ID in .env or the environment. Override the
key with ASC_KEY_PATH / --key and its ID with ASC_KEY_ID. See README
"Publishing to TestFlight".
"""

from __future__ import annotations

import argparse
import os
import plistlib
import re
import subprocess
import sys
import time
import zipfile
from pathlib import Path

import jwt
import requests

BUNDLE_ID = "parkour.spot"
REPO_ROOT = Path(__file__).resolve().parent.parent
IPA_DIR = REPO_ROOT / "build/ios/ipa"
API = "https://api.appstoreconnect.apple.com/v1"
# Apple accepts tokens that live at most 20 minutes; a new one is made per call.
TOKEN_LIFETIME_SECONDS = 15 * 60
POLL_SECONDS = 30
# Processing usually takes 5–30 minutes; Apple occasionally takes longer.
PROCESSING_TIMEOUT_SECONDS = 90 * 60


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
        response = self.session.request(
            method,
            f"{API}{path}",
            headers={"Authorization": f"Bearer {self._token()}"},
            timeout=60,
            **kwargs,
        )
        if response.status_code >= 400:
            raise ApiError(response)
        return response.json() if response.content else {}

    def get(self, path: str, **params) -> dict:
        return self.request("GET", path, params=params)

    def post(self, path: str, body: dict) -> dict:
        return self.request("POST", path, json=body)

    def patch(self, path: str, body: dict) -> dict:
        return self.request("PATCH", path, json=body)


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


def default_ipa() -> Path | None:
    ipas = sorted(IPA_DIR.glob("*.ipa"))
    return ipas[0] if len(ipas) == 1 else None


def default_key() -> Path | None:
    keys = sorted(REPO_ROOT.glob("AuthKey_*.p8"))
    return keys[0] if len(keys) == 1 else None


def ipa_version(ipa: Path) -> tuple[str, str, str]:
    """(bundle ID, CFBundleShortVersionString, CFBundleVersion) of the IPA."""
    with zipfile.ZipFile(ipa) as archive:
        name = next(
            (
                n
                for n in archive.namelist()
                if re.fullmatch(r"Payload/[^/]+\.app/Info\.plist", n)
            ),
            None,
        )
        if name is None:
            sys.exit(f"❌ {ipa} has no Payload/*.app/Info.plist")
        info = plistlib.loads(archive.read(name))
    return (
        info.get("CFBundleIdentifier", ""),
        info.get("CFBundleShortVersionString", ""),
        info.get("CFBundleVersion", ""),
    )


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument(
        "--ipa",
        type=Path,
        default=default_ipa(),
        help="IPA to upload (default: the one .ipa in build/ios/ipa)",
    )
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
    parser.add_argument("--notes", help='TestFlight "What to Test" (en-US)')
    parser.add_argument(
        "--group",
        action="append",
        default=[],
        metavar="NAME",
        help="TestFlight group to add the build to; repeat for several. "
        "External groups submit the build for Beta App Review.",
    )
    parser.add_argument(
        "--promote",
        action="store_true",
        help="Use the pubspec build that is already on App Store Connect "
        "instead of uploading the IPA",
    )
    parser.add_argument(
        "--no-wait",
        action="store_true",
        help="Return after the upload without waiting for processing "
        "(skips --notes and --group)",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Validate the IPA with App Store Connect, then stop",
    )
    return parser.parse_args()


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


def build_number_taken(asc: AppStoreConnect, app_id: str, build: str) -> bool:
    """App Store Connect wants build numbers unique per version; reusing one
    across versions also confuses testers, so refuse any earlier use."""
    builds = asc.get(
        "/builds",
        **{
            "filter[app]": app_id,
            "filter[version]": build,
            "filter[preReleaseVersion.platform]": "IOS",
            "fields[builds]": "version",
            "limit": 1,
        },
    )
    return bool(builds.get("data"))


def altool(
    action: str, ipa: Path, key_id: str, issuer: str, key: Path
) -> None:
    command = [
        "xcrun",
        "altool",
        action,
        str(ipa),
        "--api-key",
        key_id,
        "--api-issuer",
        issuer,
        "--p8-file-path",
        str(key),
        "--show-progress",
    ]
    result = subprocess.run(command, check=False)
    if result.returncode != 0:
        sys.exit(f"❌ altool {action} failed (exit {result.returncode}); see above.")


def wait_for_processing(
    asc: AppStoreConnect, app_id: str, version: str, build: str
) -> dict:
    print("⏳ Waiting for App Store Connect to process the build...", flush=True)
    deadline = time.monotonic() + PROCESSING_TIMEOUT_SECONDS
    last_state = None
    while time.monotonic() < deadline:
        found = find_build(asc, app_id, version, build)
        state = found["attributes"]["processingState"] if found else "NOT YET LISTED"
        if state != last_state:
            print(f"   {state}", flush=True)
            last_state = state
        if found and state == "VALID":
            return found
        if found and state in ("FAILED", "INVALID"):
            sys.exit(
                f"❌ Processing ended as {state}. Apple emails the reason; "
                "it also shows in App Store Connect → TestFlight."
            )
        time.sleep(POLL_SECONDS)
    sys.exit(
        "❌ Still processing after "
        f"{PROCESSING_TIMEOUT_SECONDS // 60} minutes. Finish with "
        "--promote once it shows in TestFlight."
    )


def set_notes(asc: AppStoreConnect, build_id: str, notes: str) -> None:
    existing = asc.get(f"/builds/{build_id}/betaBuildLocalizations")
    for localization in existing.get("data", []):
        if localization["attributes"].get("locale") == "en-US":
            asc.patch(
                f"/betaBuildLocalizations/{localization['id']}",
                {
                    "data": {
                        "type": "betaBuildLocalizations",
                        "id": localization["id"],
                        "attributes": {"whatsNew": notes},
                    }
                },
            )
            return
    asc.post(
        "/betaBuildLocalizations",
        {
            "data": {
                "type": "betaBuildLocalizations",
                "attributes": {"locale": "en-US", "whatsNew": notes},
                "relationships": {
                    "build": {"data": {"type": "builds", "id": build_id}}
                },
            }
        },
    )


def add_to_groups(
    asc: AppStoreConnect, app_id: str, build_id: str, names: list[str]
) -> bool:
    """Adds the build to each named group; returns whether any is external."""
    groups = asc.get(
        "/betaGroups",
        **{
            "filter[app]": app_id,
            "fields[betaGroups]": "name,isInternalGroup,hasAccessToAllBuilds",
            "limit": 200,
        },
    ).get("data", [])
    by_name = {g["attributes"]["name"]: g for g in groups}
    missing = [n for n in names if n not in by_name]
    if missing:
        known = ", ".join(sorted(by_name)) or "none"
        sys.exit(
            f"❌ No TestFlight group named {', '.join(missing)}. Groups: {known}"
        )
    any_external = False
    for name in names:
        group = by_name[name]
        internal = group["attributes"].get("isInternalGroup")
        if internal and group["attributes"].get("hasAccessToAllBuilds"):
            # Automatic distribution: the group already has every processed
            # build, and Apple answers 422 to adding one explicitly.
            print(f"   {name} gets every build automatically (internal)")
            continue
        try:
            asc.post(
                f"/betaGroups/{group['id']}/relationships/builds",
                {"data": [{"type": "builds", "id": build_id}]},
            )
        except ApiError as error:
            if not internal or error.status != 422:
                raise
            # The API doesn't let builds be added to internal groups.
            print(
                f"⚠️  Apple doesn't let the API add builds to internal group "
                f"{name}: add it in App Store Connect → TestFlight, or turn on "
                "automatic distribution for the group.",
                file=sys.stderr,
            )
            continue
        any_external |= not internal
        print(f"   Added to {name} ({'internal' if internal else 'external'})")
    return any_external


def submit_for_beta_review(asc: AppStoreConnect, build_id: str) -> None:
    try:
        asc.post(
            "/betaAppReviewSubmissions",
            {
                "data": {
                    "type": "betaAppReviewSubmissions",
                    "relationships": {
                        "build": {"data": {"type": "builds", "id": build_id}}
                    },
                }
            },
        )
        print("   Submitted for Beta App Review (external testers get it once approved).")
    except ApiError as error:
        # 409 when this build was submitted before (or the app's beta review
        # details are incomplete): say so, the group assignment still stands.
        print(f"⚠️  Beta App Review submission: {error}", file=sys.stderr)
        print(
            "   Check TestFlight → Test Information (beta review contact and "
            "sign-in details) in App Store Connect.",
            file=sys.stderr,
        )


def main() -> None:
    args = parse_args()

    if not args.promote and (args.ipa is None or not args.ipa.is_file()):
        sys.exit(
            "❌ No IPA found in build/ios/ipa (or several). Build it with "
            "./scripts/build_ios_production.sh, or pass --ipa"
        )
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

    version, build = pubspec_version()
    if not args.promote:
        bundle_id, ipa_short, ipa_build = ipa_version(args.ipa)
        if bundle_id != BUNDLE_ID:
            sys.exit(f"❌ {args.ipa.name} is for {bundle_id}, not {BUNDLE_ID}")
        if (ipa_short, ipa_build) != (version, build):
            sys.exit(
                f"❌ The IPA is {ipa_short} ({ipa_build}), pubspec.yaml says "
                f"{version} ({build}). Rebuild with ./scripts/build_ios_production.sh"
            )

    asc = AppStoreConnect(key_id, issuer, args.key)
    try:
        app_id = find_app(asc)
        existing = find_build(asc, app_id, version, build)

        print(
            f"🚀 {'Distributing' if args.promote else 'Uploading'} {BUNDLE_ID} "
            f"{version} ({build}) to TestFlight"
            f"{' [dry run]' if args.dry_run else ''}...",
            flush=True,
        )

        if args.promote:
            if existing is None:
                sys.exit(
                    f"❌ Build {version} ({build}) is not on App Store Connect "
                    "yet. Upload it first (without --promote)."
                )
            build_obj = (
                existing
                if existing["attributes"]["processingState"] == "VALID"
                else wait_for_processing(asc, app_id, version, build)
            )
        else:
            if existing is not None or build_number_taken(asc, app_id, build):
                sys.exit(
                    f"❌ Build number {build} was already uploaded. Bump "
                    "`version:` in pubspec.yaml and rebuild."
                )
            size_mb = args.ipa.stat().st_size / 1024 / 1024
            if args.dry_run:
                print(f"🔎 Validating {args.ipa.name} ({size_mb:.1f} MB)...", flush=True)
                altool("--validate-app", args.ipa, key_id, issuer, args.key)
                print("✅ The IPA passed validation. Dry run: nothing was uploaded.")
                return
            print(f"📦 Uploading {args.ipa.name} ({size_mb:.1f} MB)...", flush=True)
            altool("--upload-package", args.ipa, key_id, issuer, args.key)
            if args.no_wait:
                print(
                    "🎉 Uploaded. Apple emails when processing is done; then "
                    "add it to groups with --promote --group <name>."
                )
                return
            build_obj = wait_for_processing(asc, app_id, version, build)

        build_id = build_obj["id"]
        if args.dry_run:
            print("✅ The build is processed. Dry run: no notes or groups changed.")
            return
        if args.notes:
            set_notes(asc, build_id, args.notes)
            print("   Set What to Test (en-US)")
        if args.group and add_to_groups(asc, app_id, build_id, args.group):
            submit_for_beta_review(asc, build_id)
    except ApiError as error:
        print(f"❌ App Store Connect rejected the request: {error}", file=sys.stderr)
        if error.status in (401, 403):
            print(
                "   Check the key ID, issuer ID and .p8 file, and that the key "
                "has the App Manager role (Users and Access → Integrations).",
                file=sys.stderr,
            )
        sys.exit(1)

    print(f"🎉 {version} ({build}) is on TestFlight.")
    if not args.group:
        print(
            "   Internal groups with automatic distribution get it now; others "
            "need it added (--promote --group <name>, or in App Store Connect)."
        )


if __name__ == "__main__":
    main()
