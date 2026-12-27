#!/bin/zsh
# Archives the Release build and uploads it to App Store Connect. It does not submit it for review.
# Needs ASC_KEY_ID and ASC_ISSUER_ID, and the key at ~/.appstoreconnect/private_keys/AuthKey_<id>.p8
set -euo pipefail
cd "${0:A:h}/.."
: "${ASC_KEY_ID:?Set ASC_KEY_ID}" "${ASC_ISSUER_ID:?Set ASC_ISSUER_ID}"
key=~/.appstoreconnect/private_keys/AuthKey_$ASC_KEY_ID.p8
[[ -r $key ]] || { echo "No key at $key"; exit 1; }
auth=(-allowProvisioningUpdates -authenticationKeyPath "$key" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID")

python3 tools/check_listing.py
xcodebuild archive -quiet -scheme "chopit iOS" -destination "generic/platform=iOS" -archivePath build/chopit.xcarchive "${auth[@]}"
xcodebuild -exportArchive -archivePath build/chopit.xcarchive -exportOptionsPlist store/ExportOptions.plist -exportPath build/export "${auth[@]}"
