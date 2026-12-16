#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = [
#   "pyjwt[crypto]>=2.8",
#   "requests>=2.31",
# ]
# ///
"""Upload the App Store listing text and screenshots.

Reads store/app-store/listing-<locale>.md (name, subtitle, promotional text,
description, keywords, URLs; categories from en-US) and the graphics in
store/app-store/graphics: the {iphone,ipad,duo}/<N>.png screenshots and
header.png, the product page header. Then updates the App Store version that
is still being prepared (Distribution → "Prepare for Submission"):

    ./scripts/upload_app_store_listing.py --show      # print what App Store Connect has now
    ./scripts/upload_app_store_listing.py --dry-run   # check the files, list what would change
    ./scripts/upload_app_store_listing.py             # publish to the version being prepared

Screenshot sets are replaced as a whole, and skipped when App Store Connect
already has the same files in the same order. iPhone and iPad screenshots use
the screenshot sets API, which has no iPhone Duo type; the iPhone Duo
screenshots and the header go through the asset library, as placements on the
version. Library images are never deleted (a live version may still show
them): an image already in the library is reused. Regenerate the graphics with
store/app-store/source/render.sh. Nothing goes live until that version is
submitted and released (scripts/release_ios_app_store.py).

Auth is the App Store Connect API key of scripts/upload_ios_testflight.py.
"""

from __future__ import annotations

import argparse
import hashlib
import re
import struct
import sys
import time
from pathlib import Path

from app_store_connect import (
    REPO_ROOT,
    ApiError,
    AppStoreConnect,
    add_auth_args,
    client_from_args,
    editable_version,
    explain_auth_error,
    find_app,
    version_state,
)

STORE_DIR = REPO_ROOT / "store/app-store"
GRAPHICS_DIR = STORE_DIR / "graphics"

# Section heading → (object, attribute, max length or None).
SECTIONS = {
    "App name": ("info", "name", 30),
    "Subtitle": ("info", "subtitle", 30),
    "Privacy policy URL": ("info", "privacyPolicyUrl", None),
    "Promotional text": ("version", "promotionalText", 170),
    "Description": ("version", "description", 4000),
    "Keywords": ("version", "keywords", 100),
    "Support URL": ("version", "supportUrl", None),
    "Marketing URL": ("version", "marketingUrl", None),
}
REQUIRED = {"App name", "Description", "Keywords", "Support URL", "Privacy policy URL"}
CONTENT_RIGHTS = {
    "yes": "USES_THIRD_PARTY_CONTENT",
    "no": "DOES_NOT_USE_THIRD_PARTY_CONTENT",
}
CATEGORY_SECTIONS = {
    "Primary category": "primaryCategory",
    "Secondary category": "secondaryCategory",
}

# Folder → (App Store Connect display type, accepted portrait sizes). Apple
# scales the largest iPhone and iPad sets down to the smaller devices.
SCREENSHOT_SETS = {
    "iphone": ("APP_IPHONE_67", {(1320, 2868), (1290, 2796), (1260, 2736)}),
    "ipad": ("APP_IPAD_PRO_3GEN_129", {(2064, 2752), (2048, 2732)}),
}
MAX_SCREENSHOTS = 10
ASSET_TIMEOUT_SECONDS = 10 * 60

# Graphics that go through the asset library, as placements on the version:
# name → (files, placement type, placement group, accepted sizes, max count).
# The group IDs come from GET /v1/appAssetLibraryRefData. Search results keep
# their default (screenshots), so header.png is only the product page header.
LIBRARY_PLACEMENTS = {
    "iPhone Duo": (
        lambda: numbered_pngs(GRAPHICS_DIR / "duo"),
        "APP_SCREENSHOT",
        "IPHONE_DUO_PROFILE",
        {(2007, 2853), (2853, 2007), (1398, 2034), (2034, 1398)},
        MAX_SCREENSHOTS,
    ),
    "header": (
        lambda: [GRAPHICS_DIR / "header.png"],
        "PRODUCT_PAGE_HEADER_ASSET",
        "DEFAULT_PROFILE",
        {(5244, 2950)},
        1,
    ),
}
# Marks the library images this script uploads; the rest is the file's MD5.
REFERENCE_PREFIX = "listing-upload "


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--locale", default="en-US")
    parser.add_argument(
        "--no-screenshots", action="store_true", help="Only update the text"
    )
    add_auth_args(parser)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--show", action="store_true", help="Print the current listing and exit"
    )
    mode.add_argument(
        "--dry-run",
        action="store_true",
        help="Check the files and list what would change, without changing anything",
    )
    return parser.parse_args()


def read_listing(locale: str) -> tuple[dict[str, dict], dict[str, str], str | None]:
    path = STORE_DIR / f"listing-{locale}.md"
    if not path.is_file():
        sys.exit(f"❌ {path} not found")
    fields: dict[str, dict] = {"info": {}, "version": {}}
    categories: dict[str, str] = {}
    content_rights = None
    found = set()
    for block in re.split(r"^## ", path.read_text(encoding="utf-8"), flags=re.MULTILINE)[1:]:
        heading, _, body = block.partition("\n")
        name = re.sub(r"\s*\(.*\)\s*$", "", heading).strip()
        body = body.strip()
        if name in SECTIONS:
            target, attribute, limit = SECTIONS[name]
            if limit and len(body) > limit:
                sys.exit(f"❌ {name} is {len(body)} characters, max {limit}")
            if name == "Keywords" and re.search(r",\s", body):
                sys.exit("❌ Keywords: no spaces after the commas (they count)")
            fields[target][attribute] = body or None
            found.add(name)
        elif name in CATEGORY_SECTIONS and locale == "en-US" and body:
            categories[CATEGORY_SECTIONS[name]] = body
        elif name == "Uses third-party content" and locale == "en-US" and body:
            if body.lower() not in CONTENT_RIGHTS:
                sys.exit("❌ Uses third-party content: answer yes or no")
            content_rights = CONTENT_RIGHTS[body.lower()]
    missing = REQUIRED - found
    if missing:
        sys.exit(f"❌ {path.name} is missing sections: {', '.join(sorted(missing))}")
    return fields, categories, content_rights


def png_size(path: Path) -> tuple[int, int]:
    header = path.read_bytes()[:24]
    if header[:8] != b"\x89PNG\r\n\x1a\n":
        sys.exit(f"❌ {path} is not a PNG")
    return struct.unpack(">II", header[16:24])


def png_has_alpha(path: Path) -> bool:
    # IHDR's colour type: 4 is grey + alpha, 6 is RGBA. A tRNS chunk (before
    # the image data) also makes a colour transparent.
    data = path.read_bytes()
    return data[25] in (4, 6) or b"tRNS" in data[: data.find(b"IDAT")]


def numbered_pngs(folder: Path) -> list[Path]:
    return sorted(
        folder.glob("*.png"), key=lambda p: int(re.search(r"(\d+)", p.stem).group(1))
    )


def local_library_graphics() -> dict[str, list[Path]]:
    graphics: dict[str, list[Path]] = {}
    for name, (find_files, _, _, sizes, most) in LIBRARY_PLACEMENTS.items():
        files = [f for f in find_files() if f.is_file()]
        if not files:
            print(f"   {name}: no files, left as it is")
            continue
        if len(files) > most:
            sys.exit(f"❌ {name}: App Store Connect takes up to {most}, found {len(files)}")
        for file in files:
            size = png_size(file)
            if size not in sizes:
                accepted = ", ".join(f"{w}x{h}" for w, h in sorted(sizes))
                sys.exit(f"❌ {file.name} is {'x'.join(map(str, size))}; {name} accepts {accepted}")
            if png_has_alpha(file):
                sys.exit(f"❌ {file}: App Store images can't have an alpha channel")
        graphics[name] = files
    return graphics


def local_screenshots() -> dict[str, list[Path]]:
    sets: dict[str, list[Path]] = {}
    for folder, (display_type, sizes) in SCREENSHOT_SETS.items():
        files = numbered_pngs(GRAPHICS_DIR / folder)
        if not 1 <= len(files) <= MAX_SCREENSHOTS:
            sys.exit(
                f"❌ {GRAPHICS_DIR / folder}: App Store Connect needs 1 to "
                f"{MAX_SCREENSHOTS} screenshots, found {len(files)}"
            )
        for file in files:
            if png_size(file) not in sizes:
                accepted = ", ".join(f"{w}x{h}" for w, h in sorted(sizes))
                sys.exit(f"❌ {file.name} is {'x'.join(map(str, png_size(file)))}; {folder} accepts {accepted}")
        sets[display_type] = files
    return sets


def editable_app_info(asc: AppStoreConnect, app_id: str) -> dict:
    infos = asc.get_all(f"/apps/{app_id}/appInfos")
    for info in infos:
        state = info["attributes"].get("state") or info["attributes"].get("appStoreState")
        if state not in ("READY_FOR_DISTRIBUTION", "REPLACED_WITH_NEW_INFO"):
            return info
    sys.exit(
        "❌ No editable app info. Create a new App Store version in App Store "
        "Connect (or with scripts/release_ios_app_store.py) first."
    )


def find_localization(asc: AppStoreConnect, path: str, locale: str) -> dict | None:
    for item in asc.get_all(path):
        if item["attributes"].get("locale") == locale:
            return item
    return None


def changes(current: dict | None, wanted: dict) -> dict:
    attributes = (current or {}).get("attributes", {})
    return {k: v for k, v in wanted.items() if attributes.get(k) != v}


def show_text(label: str, attributes: dict) -> None:
    for key, value in attributes.items():
        if key == "locale":
            continue
        if isinstance(value, str) and len(value) > 70:
            value = f"{value[:67]}... ({len(value)} characters)"
        print(f"  {label}.{key}: {value}")


def apply_text(asc: AppStoreConnect, kind: str, parent_rel: str, parent_type: str,
               parent_id: str, current: dict | None, locale: str, wanted: dict,
               dry_run: bool) -> None:
    diff = changes(current, wanted)
    if not diff:
        print(f"   {kind}: up to date")
        return
    print(f"   {kind}: {', '.join(diff)}")
    if dry_run:
        return
    if current is None:
        asc.post(
            f"/{kind}s",
            {
                "data": {
                    "type": f"{kind}s",
                    "attributes": {"locale": locale, **wanted},
                    "relationships": {
                        parent_rel: {"data": {"type": parent_type, "id": parent_id}}
                    },
                }
            },
        )
    else:
        asc.patch(
            f"/{kind}s/{current['id']}",
            {"data": {"type": f"{kind}s", "id": current["id"], "attributes": diff}},
        )


def apply_categories(asc: AppStoreConnect, info: dict, wanted: dict[str, str],
                     dry_run: bool) -> None:
    diff = {}
    for rel, category in wanted.items():
        current = asc.get(f"/appInfos/{info['id']}/{rel}").get("data")
        if (current or {}).get("id") != category:
            diff[rel] = category
    if not diff:
        print("   categories: up to date")
        return
    print("   categories: " + ", ".join(f"{k} → {v}" for k, v in diff.items()))
    if dry_run:
        return
    asc.patch(
        f"/appInfos/{info['id']}",
        {
            "data": {
                "type": "appInfos",
                "id": info["id"],
                "relationships": {
                    rel: {"data": {"type": "appCategories", "id": category}}
                    for rel, category in diff.items()
                },
            }
        },
    )


def apply_content_rights(asc: AppStoreConnect, app_id: str, wanted: str,
                         dry_run: bool) -> None:
    current = asc.get(f"/apps/{app_id}", **{"fields[apps]": "contentRightsDeclaration"})
    if current["data"]["attributes"].get("contentRightsDeclaration") == wanted:
        print("   content rights: up to date")
        return
    print(f"   content rights: {wanted}")
    if not dry_run:
        asc.patch(
            f"/apps/{app_id}",
            {
                "data": {
                    "type": "apps",
                    "id": app_id,
                    "attributes": {"contentRightsDeclaration": wanted},
                }
            },
        )


def wait_for_assets(asc: AppStoreConnect, ids: list[str]) -> None:
    deadline = time.monotonic() + ASSET_TIMEOUT_SECONDS
    pending = set(ids)
    while pending and time.monotonic() < deadline:
        for asset_id in list(pending):
            attributes = asc.get(f"/appScreenshots/{asset_id}")["data"]["attributes"]
            delivery = attributes.get("assetDeliveryState") or {}
            state = delivery.get("state")
            if state == "COMPLETE":
                pending.discard(asset_id)
            elif state == "FAILED":
                errors = "; ".join(e.get("description", "") for e in delivery.get("errors", []))
                sys.exit(f"❌ Apple rejected {attributes.get('fileName')}: {errors}")
        if pending:
            time.sleep(5)
    if pending:
        sys.exit("❌ Screenshots still processing after 10 minutes; run again later.")


def apply_screenshots(asc: AppStoreConnect, localization_id: str,
                      wanted: dict[str, list[Path]], dry_run: bool) -> None:
    sets = {
        s["attributes"]["screenshotDisplayType"]: s
        for s in asc.get_all(f"/appStoreVersionLocalizations/{localization_id}/appScreenshotSets")
    }
    for display_type, files in wanted.items():
        current = []
        if display_type in sets:
            current = asc.get_all(
                f"/appScreenshotSets/{sets[display_type]['id']}/appScreenshots"
            )
        local_sums = [hashlib.md5(f.read_bytes()).hexdigest() for f in files]
        current_sums = [s["attributes"].get("sourceFileChecksum") for s in current]
        if local_sums == current_sums:
            print(f"   {display_type}: {len(files)} screenshots, up to date")
            continue
        print(f"   {display_type}: replace {len(current)} with {len(files)} screenshots")
        if dry_run:
            continue
        if display_type in sets:
            set_id = sets[display_type]["id"]
        else:
            set_id = asc.post(
                "/appScreenshotSets",
                {
                    "data": {
                        "type": "appScreenshotSets",
                        "attributes": {"screenshotDisplayType": display_type},
                        "relationships": {
                            "appStoreVersionLocalization": {
                                "data": {
                                    "type": "appStoreVersionLocalizations",
                                    "id": localization_id,
                                }
                            }
                        },
                    }
                },
            )["data"]["id"]
        for shot in current:
            asc.delete(f"/appScreenshots/{shot['id']}")
        uploaded = []
        for file in files:
            print(f"🖼  {display_type}: {file.parent.name}/{file.name}", flush=True)
            uploaded.append(
                asc.upload_asset(
                    "/appScreenshots",
                    "appScreenshotSet",
                    "appScreenshotSets",
                    set_id,
                    "appScreenshots",
                    file,
                )["id"]
            )
        wait_for_assets(asc, uploaded)
        asc.patch(
            f"/appScreenshotSets/{set_id}/relationships/appScreenshots",
            {"data": [{"type": "appScreenshots", "id": i} for i in uploaded]},
        )


def check_library_groups(asc: AppStoreConnect, names: list[str]) -> None:
    """Stop early if Apple renamed a placement type or group we rely on."""
    allowed: dict[str, set[str]] = {}
    for datum in asc.get("/appAssetLibraryRefData", **{"filter[features]": "APP_STORE_VERSIONS"})["data"]:
        for feature in datum["attributes"].get("features", []):
            if feature.get("featureId") != "APP_STORE_VERSIONS":
                continue
            for policy in feature.get("placementPolicies", []):
                groups = allowed.setdefault(policy["placementType"], set())
                for limit in policy.get("groupLimits", []):
                    groups.update(limit.get("groupIds", []))
    for name in names:
        _, placement_type, group, _, _ = LIBRARY_PLACEMENTS[name]
        if group not in allowed.get(placement_type, set()):
            sys.exit(
                f"❌ {name}: App Store Connect no longer offers {placement_type} in "
                f"{group}. Check GET /v1/appAssetLibraryRefData and update "
                "LIBRARY_PLACEMENTS."
            )


def version_placements(asc: AppStoreConnect, localization_id: str,
                       placement_type: str, group: str) -> list[dict]:
    """The localization's placements of one type and group, in order, each
    with its image's attributes under "image"."""
    response = asc.get(
        f"/appStoreVersionLocalizations/{localization_id}/placements",
        **{
            "filter[placementType]": placement_type,
            "filter[placementGroup]": group,
            "include": "image",
            "fields[appAssetLibraryImages]": "fileName,referenceName,state",
            "limit": 50,
        },
    )
    images = {i["id"]: i for i in response.get("included", []) if i["type"] == "appAssetLibraryImages"}
    placements = []
    for placement in response["data"]:
        image_ref = ((placement.get("relationships") or {}).get("image") or {}).get("data") or {}
        placement["image"] = images.get(image_ref.get("id"), {}).get("attributes", {})
        placements.append(placement)
    return placements


def reference_name(file: Path) -> str:
    return REFERENCE_PREFIX + hashlib.md5(file.read_bytes()).hexdigest()


def wait_for_library_images(asc: AppStoreConnect, ids: dict[str, Path]) -> None:
    deadline = time.monotonic() + ASSET_TIMEOUT_SECONDS
    pending = dict(ids)
    while pending and time.monotonic() < deadline:
        for image_id, file in list(pending.items()):
            attributes = asc.get(f"/appAssetLibraryImages/{image_id}")["data"]["attributes"]
            state = attributes.get("state")
            if state == "FAILED":
                details = "; ".join(
                    d.get("description") or d.get("code", "") for d in attributes.get("stateDetails") or []
                )
                sys.exit(f"❌ Apple rejected {file.name}: {details or 'no reason given'}")
            if state not in ("AWAITING_UPLOAD", "UPLOAD_COMPLETE"):
                pending.pop(image_id)
        if pending:
            time.sleep(5)
    if pending:
        sys.exit("❌ Library images still processing after 10 minutes; run again later.")


def library_image(asc: AppStoreConnect, library_id: str, file: Path) -> tuple[str, bool]:
    """The library image for this file: one already there with the same
    contents, or a new upload. Returns (id, whether it was uploaded now)."""
    name = reference_name(file)
    for image in asc.get(
        f"/appAssetLibraries/{library_id}/images",
        **{"filter[referenceName]": name, "fields[appAssetLibraryImages]": "state", "limit": 10},
    )["data"]:
        if image["attributes"].get("state") not in ("FAILED", "ARCHIVED", "AWAITING_UPLOAD"):
            return image["id"], False
    data = file.read_bytes()
    reservation = asc.post(
        "/appAssetLibraryImages",
        {
            "data": {
                "type": "appAssetLibraryImages",
                "attributes": {
                    "category": "CREATIVE_ASSETS"
                    if file.name == "header.png"
                    else "APP_SCREENSHOTS_AND_PREVIEWS",
                    "fileName": file.name,
                    "fileSize": len(data),
                    "referenceName": name,
                },
                "relationships": {
                    "assetLibrary": {"data": {"type": "appAssetLibraries", "id": library_id}}
                },
            }
        },
    )["data"]
    asc.upload_parts(reservation["attributes"]["uploadOperations"], data)
    asc.patch(
        f"/appAssetLibraryImages/{reservation['id']}",
        {"data": {"type": "appAssetLibraryImages", "id": reservation["id"], "attributes": {"uploaded": True}}},
    )
    return reservation["id"], True


def apply_library(asc: AppStoreConnect, app_id: str, localization_id: str,
                  wanted: dict[str, list[Path]], dry_run: bool) -> None:
    check_library_groups(asc, list(wanted))
    library_id = None
    for name, files in wanted.items():
        _, placement_type, group, _, _ = LIBRARY_PLACEMENTS[name]
        current = version_placements(asc, localization_id, placement_type, group)
        if [p["image"].get("referenceName") for p in current] == [reference_name(f) for f in files]:
            print(f"   {name}: {len(files)} up to date")
            continue
        print(f"   {name}: replace {len(current)} with {len(files)}")
        if dry_run:
            continue
        library_id = library_id or asc.get(f"/apps/{app_id}/assetLibrary")["data"]["id"]
        images, uploaded = [], {}
        for file in files:
            image_id, is_new = library_image(asc, library_id, file)
            print(f"🖼  {name}: {file.parent.name}/{file.name}" + ("" if is_new else " (already in the library)"), flush=True)
            images.append(image_id)
            if is_new:
                uploaded[image_id] = file
        wait_for_library_images(asc, uploaded)
        for placement in current:
            asc.delete(f"/appAssetLibraryPlacements/{placement['id']}")
        localization = {"data": {"type": "appStoreVersionLocalizations", "id": localization_id}}
        placements = [
            asc.post(
                "/appAssetLibraryPlacements",
                {
                    "data": {
                        "type": "appAssetLibraryPlacements",
                        "attributes": {"placementType": placement_type, "placementGroup": group},
                        "relationships": {
                            "image": {"data": {"type": "appAssetLibraryImages", "id": image_id}},
                            "appStoreVersionLocalization": localization,
                        },
                    }
                },
            )["data"]["id"]
            for image_id in images
        ]
        if len(placements) > 1:
            asc.post(
                "/appAssetLibraryPlacementOrderingRequests",
                {
                    "data": {
                        "type": "appAssetLibraryPlacementOrderingRequests",
                        "attributes": {"placementGroup": group},
                        "relationships": {
                            "orderedPlacements": {
                                "data": [{"type": "appAssetLibraryPlacements", "id": i} for i in placements]
                            },
                            "appStoreVersionLocalization": localization,
                        },
                    }
                },
            )


def show_library(asc: AppStoreConnect, localization_id: str) -> None:
    for name, (_, placement_type, group, _, _) in LIBRARY_PLACEMENTS.items():
        current = version_placements(asc, localization_id, placement_type, group)
        files = ", ".join(p["image"].get("fileName") or "?" for p in current) or "none"
        print(f"  {name} ({placement_type}, {group}): {len(current)}: {files}")


def main() -> None:
    args = parse_args()
    fields, categories, content_rights = read_listing(args.locale)
    screenshots = {} if args.no_screenshots or args.show else local_screenshots()
    library = {} if args.no_screenshots or args.show else local_library_graphics()

    asc = client_from_args(args)
    try:
        app_id = find_app(asc)
        version = editable_version(asc, app_id)
        if version is None:
            sys.exit(
                "❌ No App Store version is being prepared. Create one first: "
                "./scripts/release_ios_app_store.py"
            )
        info = editable_app_info(asc, app_id)
        print(
            f"App Store version {version['attributes']['versionString']} "
            f"({version_state(version)}), locale {args.locale}"
        )
        version_loc = find_localization(
            asc, f"/appStoreVersions/{version['id']}/appStoreVersionLocalizations", args.locale
        )
        info_loc = find_localization(
            asc, f"/appInfos/{info['id']}/appInfoLocalizations", args.locale
        )

        if args.show:
            show_text("info", (info_loc or {}).get("attributes", {}))
            show_text("version", (version_loc or {}).get("attributes", {}))
            for rel in CATEGORY_SECTIONS.values():
                data = asc.get(f"/appInfos/{info['id']}/{rel}").get("data")
                print(f"  {rel}: {(data or {}).get('id')}")
            app = asc.get(f"/apps/{app_id}", **{"fields[apps]": "contentRightsDeclaration"})
            print(f"  contentRightsDeclaration: {app['data']['attributes'].get('contentRightsDeclaration')}")
            if version_loc:
                for s in asc.get_all(
                    f"/appStoreVersionLocalizations/{version_loc['id']}/appScreenshotSets"
                ):
                    count = len(asc.get_all(f"/appScreenshotSets/{s['id']}/appScreenshots"))
                    print(f"  screenshots {s['attributes']['screenshotDisplayType']}: {count}")
                show_library(asc, version_loc["id"])
            return

        print("📝 " + ("Would change:" if args.dry_run else "Updating:"))
        apply_text(asc, "appInfoLocalization", "appInfo", "appInfos", info["id"],
                   info_loc, args.locale, fields["info"], args.dry_run)
        apply_text(asc, "appStoreVersionLocalization", "appStoreVersion",
                   "appStoreVersions", version["id"], version_loc, args.locale,
                   fields["version"], args.dry_run)
        if categories:
            apply_categories(asc, info, categories, args.dry_run)
        if content_rights:
            apply_content_rights(asc, app_id, content_rights, args.dry_run)
        if screenshots or library:
            if version_loc is None and not args.dry_run:
                version_loc = find_localization(
                    asc,
                    f"/appStoreVersions/{version['id']}/appStoreVersionLocalizations",
                    args.locale,
                )
            if version_loc is None:
                print("   screenshots: after the text is created")
            else:
                apply_screenshots(asc, version_loc["id"], screenshots, args.dry_run)
                apply_library(asc, app_id, version_loc["id"], library, args.dry_run)
    except ApiError as error:
        print(f"❌ App Store Connect rejected the request: {error}", file=sys.stderr)
        explain_auth_error(error)
        sys.exit(1)

    if args.dry_run:
        print("✅ Files are valid. Dry run: nothing was changed.")
    else:
        print(f"🎉 Updated the {args.locale} App Store listing.")


if __name__ == "__main__":
    main()
