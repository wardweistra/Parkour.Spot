#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = [
#   "pyjwt[crypto]>=2.8",
#   "requests>=2.31",
# ]
# ///
"""Prepare, submit and release the iOS app on the App Store.

Upload the build to TestFlight first (scripts/upload_ios_testflight.py) and
the listing (scripts/upload_app_store_listing.py), then:

    ./scripts/release_ios_app_store.py --dry-run          # show what would be set
    ./scripts/release_ios_app_store.py --notes "Fixes"    # prepare the pubspec version
    ./scripts/release_ios_app_store.py --submit           # ...and submit it for App Review
    ./scripts/release_ios_app_store.py --release phased --submit
        # roll out over 7 days once approved (updates only)
    ./scripts/release_ios_app_store.py --release-now      # release an approved manual version
    ./scripts/release_ios_app_store.py --status           # versions and review state

Preparing creates the App Store version for the pubspec version (or renames
the version being prepared), attaches the pubspec build, sets What's New
(en-US; Apple doesn't take it on the first release) and the App Review
details. --release manual (default) waits for --release-now after approval;
after-approval releases as soon as Apple approves.

App Review contact and demo account come from .env (never committed):
ASC_REVIEW_FIRST_NAME, ASC_REVIEW_LAST_NAME, ASC_REVIEW_PHONE,
ASC_REVIEW_EMAIL, ASC_REVIEW_DEMO_USER, ASC_REVIEW_DEMO_PASSWORD. The notes
for the reviewer come from store/app-store/review-notes.md.
"""

from __future__ import annotations

import argparse
import sys

from app_store_connect import (
    EDITABLE_VERSION_STATES,
    REPO_ROOT,
    ApiError,
    AppStoreConnect,
    add_auth_args,
    app_store_versions,
    client_from_args,
    dotenv_value,
    explain_auth_error,
    find_app,
    find_build,
    pubspec_version,
    version_state,
)

REVIEW_NOTES = REPO_ROOT / "store/app-store/review-notes.md"
RELEASED_STATES = {"READY_FOR_DISTRIBUTION", "READY_FOR_SALE", "REPLACED_WITH_NEW_VERSION"}
RELEASE_TYPES = {"manual": "MANUAL", "after-approval": "AFTER_APPROVAL", "phased": "AFTER_APPROVAL"}
REVIEW_ENV = {
    "contactFirstName": "ASC_REVIEW_FIRST_NAME",
    "contactLastName": "ASC_REVIEW_LAST_NAME",
    "contactPhone": "ASC_REVIEW_PHONE",
    "contactEmail": "ASC_REVIEW_EMAIL",
    "demoAccountName": "ASC_REVIEW_DEMO_USER",
    "demoAccountPassword": "ASC_REVIEW_DEMO_PASSWORD",
}
SECRET_REVIEW_FIELDS = {"contactPhone", "contactEmail", "demoAccountPassword"}
OPEN_SUBMISSION_STATES = ("READY_FOR_REVIEW", "UNRESOLVED_ISSUES")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--notes", help="What's New in this version (en-US)")
    parser.add_argument(
        "--release",
        choices=RELEASE_TYPES,
        default="manual",
        help="After approval: wait for --release-now (manual, default), go live "
        "(after-approval), or go live over 7 days (phased, updates only)",
    )
    parser.add_argument(
        "--submit", action="store_true", help="Submit the version for App Review"
    )
    add_auth_args(parser)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--dry-run", action="store_true", help="Change nothing")
    mode.add_argument(
        "--status", action="store_true", help="Print versions and review state"
    )
    mode.add_argument(
        "--release-now",
        action="store_true",
        help="Release the approved version that waits for a manual release",
    )
    return parser.parse_args()


def print_status(asc: AppStoreConnect, app_id: str) -> None:
    for version in app_store_versions(asc, app_id):
        attributes = version["attributes"]
        build = asc.get(f"/appStoreVersions/{version['id']}/build").get("data")
        build_label = (build or {}).get("attributes", {}).get("version", "none")
        print(
            f"{attributes['versionString']}: {version_state(version)}, "
            f"build {build_label}, release {attributes.get('releaseType')}"
        )
    for submission in asc.get_all(
        "/reviewSubmissions", **{"filter[app]": app_id, "filter[platform]": "IOS"}
    ):
        attributes = submission["attributes"]
        print(f"review submission {attributes.get('state')} ({attributes.get('submittedDate') or 'not submitted'})")


def target_version(asc: AppStoreConnect, app_id: str, version_string: str,
                   release_type: str, dry_run: bool) -> dict:
    versions = app_store_versions(asc, app_id)
    for version in versions:
        if version["attributes"]["versionString"] == version_string:
            state = version_state(version)
            if state not in EDITABLE_VERSION_STATES:
                sys.exit(
                    f"❌ App Store version {version_string} is {state} and can't "
                    "be changed. Bump `version:` in pubspec.yaml for a new release."
                )
            print(f"   version {version_string}: exists ({state})")
            return version
    for version in versions:
        if version_state(version) in EDITABLE_VERSION_STATES:
            old = version["attributes"]["versionString"]
            print(f"   version: rename {old} → {version_string}")
            if dry_run:
                return version
            return asc.patch(
                f"/appStoreVersions/{version['id']}",
                {
                    "data": {
                        "type": "appStoreVersions",
                        "id": version["id"],
                        "attributes": {"versionString": version_string},
                    }
                },
            )["data"]
    print(f"   version {version_string}: create")
    if dry_run:
        return {"id": None, "attributes": {"versionString": version_string}}
    return asc.post(
        "/appStoreVersions",
        {
            "data": {
                "type": "appStoreVersions",
                "attributes": {
                    "platform": "IOS",
                    "versionString": version_string,
                    "releaseType": release_type,
                },
                "relationships": {"app": {"data": {"type": "apps", "id": app_id}}},
            }
        },
    )["data"]


def attach_build(asc: AppStoreConnect, version: dict, build: dict, dry_run: bool) -> None:
    current = None
    if version["id"]:
        current = asc.get(f"/appStoreVersions/{version['id']}/build").get("data")
    if current and current["id"] == build["id"]:
        print(f"   build {build['attributes']['version']}: attached")
        return
    print(f"   build {build['attributes']['version']}: attach")
    if not dry_run:
        asc.patch(
            f"/appStoreVersions/{version['id']}/relationships/build",
            {"data": {"type": "builds", "id": build["id"]}},
        )


def set_release_type(asc: AppStoreConnect, version: dict, choice: str,
                     first_release: bool, dry_run: bool) -> None:
    release_type = RELEASE_TYPES[choice]
    if version["attributes"].get("releaseType") != release_type:
        print(f"   release type: {release_type}")
        if not dry_run:
            asc.patch(
                f"/appStoreVersions/{version['id']}",
                {
                    "data": {
                        "type": "appStoreVersions",
                        "id": version["id"],
                        "attributes": {"releaseType": release_type},
                    }
                },
            )
    phased = None
    if version["id"]:
        phased = asc.get(
            f"/appStoreVersions/{version['id']}/appStoreVersionPhasedRelease"
        ).get("data")
    if choice == "phased" and first_release:
        print("   phased release: skipped, Apple only phases updates")
    elif choice == "phased" and phased is None:
        print("   phased release: on (7 days)")
        if not dry_run:
            asc.post(
                "/appStoreVersionPhasedReleases",
                {
                    "data": {
                        "type": "appStoreVersionPhasedReleases",
                        "attributes": {"phasedReleaseState": "INACTIVE"},
                        "relationships": {
                            "appStoreVersion": {
                                "data": {"type": "appStoreVersions", "id": version["id"]}
                            }
                        },
                    }
                },
            )
    elif choice != "phased" and phased is not None:
        print("   phased release: off")
        if not dry_run:
            asc.delete(f"/appStoreVersionPhasedReleases/{phased['id']}")


def set_whats_new(asc: AppStoreConnect, version: dict, notes: str,
                  first_release: bool, dry_run: bool) -> None:
    if first_release:
        print("   What's New: skipped, Apple doesn't show it on the first release")
        return
    localization = None
    if version["id"]:
        for item in asc.get_all(
            f"/appStoreVersions/{version['id']}/appStoreVersionLocalizations"
        ):
            if item["attributes"]["locale"] == "en-US":
                localization = item
    if localization is None:
        sys.exit("❌ No en-US listing on this version: run scripts/upload_app_store_listing.py first")
    if localization["attributes"].get("whatsNew") == notes:
        print("   What's New (en-US): up to date")
        return
    print("   What's New (en-US): set")
    if not dry_run:
        asc.patch(
            f"/appStoreVersionLocalizations/{localization['id']}",
            {
                "data": {
                    "type": "appStoreVersionLocalizations",
                    "id": localization["id"],
                    "attributes": {"whatsNew": notes},
                }
            },
        )


def review_details_wanted() -> dict:
    wanted = {}
    for attribute, env in REVIEW_ENV.items():
        value = dotenv_value(env)
        if value:
            wanted[attribute] = value
    wanted["demoAccountRequired"] = bool(wanted.get("demoAccountName"))
    if REVIEW_NOTES.is_file():
        text = REVIEW_NOTES.read_text(encoding="utf-8")
        # The file starts with a heading and a comment for maintainers.
        body = text.split("\n---\n", 1)[-1].strip()
        if len(body) > 4000:
            sys.exit(f"❌ {REVIEW_NOTES.name} is {len(body)} characters, max 4000")
        wanted["notes"] = body
    return wanted


def set_review_details(asc: AppStoreConnect, version: dict, dry_run: bool) -> None:
    wanted = review_details_wanted()
    missing = [env for attr, env in REVIEW_ENV.items()
               if attr.startswith("contact") and attr not in wanted]
    if missing:
        print(f"⚠️  App Review contact not set in .env: {', '.join(missing)}", file=sys.stderr)
    missing_demo = [env for attr, env in REVIEW_ENV.items()
                    if attr.startswith("demoAccount") and attr not in wanted]
    if missing_demo:
        print(
            f"⚠️  App Review demo account not set in .env: {', '.join(missing_demo)}\n"
            "   Without it Apple can't sign in to try the account features "
            "(and the review notes point to it).",
            file=sys.stderr,
        )
    current = None
    if version["id"]:
        current = asc.get(f"/appStoreVersions/{version['id']}/appStoreReviewDetail").get("data")
    attributes = (current or {}).get("attributes", {})
    diff = {k: v for k, v in wanted.items() if attributes.get(k) != v}
    if not diff:
        print("   App Review details: up to date")
        return
    shown = ", ".join(f"{k}=…" if k in SECRET_REVIEW_FIELDS else k for k in diff)
    print(f"   App Review details: {shown}")
    if dry_run:
        return
    if current is None:
        asc.post(
            "/appStoreReviewDetails",
            {
                "data": {
                    "type": "appStoreReviewDetails",
                    "attributes": wanted,
                    "relationships": {
                        "appStoreVersion": {
                            "data": {"type": "appStoreVersions", "id": version["id"]}
                        }
                    },
                }
            },
        )
    else:
        asc.patch(
            f"/appStoreReviewDetails/{current['id']}",
            {"data": {"type": "appStoreReviewDetails", "id": current["id"], "attributes": diff}},
        )


def submit(asc: AppStoreConnect, app_id: str, version: dict) -> None:
    open_submissions = asc.get_all(
        "/reviewSubmissions",
        **{
            "filter[app]": app_id,
            "filter[platform]": "IOS",
            "filter[state]": ",".join(OPEN_SUBMISSION_STATES),
        },
    )
    if open_submissions:
        submission = open_submissions[0]
    else:
        submission = asc.post(
            "/reviewSubmissions",
            {
                "data": {
                    "type": "reviewSubmissions",
                    "attributes": {"platform": "IOS"},
                    "relationships": {"app": {"data": {"type": "apps", "id": app_id}}},
                }
            },
        )["data"]
    try:
        asc.post(
            "/reviewSubmissionItems",
            {
                "data": {
                    "type": "reviewSubmissionItems",
                    "relationships": {
                        "reviewSubmission": {
                            "data": {"type": "reviewSubmissions", "id": submission["id"]}
                        },
                        "appStoreVersion": {
                            "data": {"type": "appStoreVersions", "id": version["id"]}
                        },
                    },
                }
            },
        )
    except ApiError as error:
        if error.status != 409:
            raise
        # Already part of this submission.
    asc.patch(
        f"/reviewSubmissions/{submission['id']}",
        {
            "data": {
                "type": "reviewSubmissions",
                "id": submission["id"],
                "attributes": {"submitted": True},
            }
        },
    )


def release_now(asc: AppStoreConnect, app_id: str) -> None:
    for version in app_store_versions(asc, app_id):
        if version_state(version) == "PENDING_DEVELOPER_RELEASE":
            asc.post(
                "/appStoreVersionReleaseRequests",
                {
                    "data": {
                        "type": "appStoreVersionReleaseRequests",
                        "relationships": {
                            "appStoreVersion": {
                                "data": {"type": "appStoreVersions", "id": version["id"]}
                            }
                        },
                    }
                },
            )
            print(f"🎉 Releasing {version['attributes']['versionString']} on the App Store.")
            return
    sys.exit("❌ No approved version is waiting for a manual release (see --status).")


def main() -> None:
    args = parse_args()
    asc = client_from_args(args)
    try:
        app_id = find_app(asc)
        if args.status:
            print_status(asc, app_id)
            return
        if args.release_now:
            release_now(asc, app_id)
            return

        version_string, build_number = pubspec_version()
        build = find_build(asc, app_id, version_string, build_number)
        if build is None or build["attributes"]["processingState"] != "VALID":
            sys.exit(
                f"❌ Build {version_string} ({build_number}) isn't processed on App "
                "Store Connect. Upload it first: ./scripts/upload_ios_testflight.py"
            )
        first_release = not any(
            version_state(v) in RELEASED_STATES for v in app_store_versions(asc, app_id)
        )
        print(
            f"🚀 Preparing {version_string} ({build_number}) for the App Store"
            f"{' [dry run]' if args.dry_run else ''}...",
            flush=True,
        )
        version = target_version(
            asc, app_id, version_string, RELEASE_TYPES[args.release], args.dry_run
        )
        attach_build(asc, version, build, args.dry_run)
        set_release_type(asc, version, args.release, first_release, args.dry_run)
        if args.notes:
            set_whats_new(asc, version, args.notes, first_release, args.dry_run)
        set_review_details(asc, version, args.dry_run)

        if args.dry_run:
            print("✅ Dry run: nothing was changed.")
            return
        if not args.submit:
            print(
                f"🎉 {version_string} is ready to submit. Check it in App Store "
                "Connect, then run again with --submit."
            )
            return
        submit(asc, app_id, version)
    except ApiError as error:
        print(f"❌ App Store Connect rejected the request: {error}", file=sys.stderr)
        explain_auth_error(error)
        if error.status == 409:
            print(
                "   Apple lists what is still missing above: often App Privacy, "
                "the age rating, content rights or screenshots.",
                file=sys.stderr,
            )
        sys.exit(1)

    when = {
        "manual": "Once approved, release it with --release-now.",
        "after-approval": "It goes live as soon as Apple approves it.",
        "phased": "Once approved it rolls out over 7 days.",
    }[args.release]
    print(f"🎉 Submitted {version_string} ({build_number}) for App Review. {when}")


if __name__ == "__main__":
    main()
