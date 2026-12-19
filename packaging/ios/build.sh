#!/usr/bin/env bash
set -euo pipefail

case "${1:-device}" in
    device) target=aarch64-apple-ios; sdk=iphoneos; platform=iPhoneOS ;;
    simulator) target=aarch64-apple-ios-sim; sdk=iphonesimulator; platform=iPhoneSimulator ;;
    *) echo "Usage: bash packaging/ios/build.sh [device|simulator]" >&2; exit 2 ;;
esac

if [[ $# -gt 1 ]]; then
    echo "Usage: bash packaging/ios/build.sh [device|simulator]" >&2
    exit 2
fi

cd "$(dirname "$0")/../.."
if ! command -v xcrun >/dev/null || ! xcrun --sdk "$sdk" --show-sdk-path >/dev/null; then
    echo "Building Starling for iOS requires Xcode with the $sdk SDK." >&2
    exit 1
fi

export IPHONEOS_DEPLOYMENT_TARGET=16.0
output="$PWD/target/ios/$sdk"
cargo build --locked --profile fast --target-dir "$PWD/target/ios/cargo" --target "$target" \
    -p sunrise-game --bin sunrise-client --no-default-features --features client,system-allocator

mkdir -p "$output"
staging=$(mktemp -d "$output/.package.XXXXXX")
trap 'rm -rf -- "$staging"' EXIT
app="$staging/Payload/Starling.app"
mkdir -p "$app"
cp "target/ios/cargo/$target/fast/sunrise-client" "$app/Starling"
cp packaging/ios/Info.plist "$app/Info.plist"
cp LICENSE "$app/LICENSE.txt"
/usr/libexec/PlistBuddy -c "Add :MinimumOSVersion string $IPHONEOS_DEPLOYMENT_TARGET" "$app/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleSupportedPlatforms array" \
    -c "Add :CFBundleSupportedPlatforms:0 string $platform" "$app/Info.plist"
plutil -lint "$app/Info.plist"

if [[ $sdk == iphoneos ]]; then
    # Remove any linker-generated ad hoc signature before creating the unsigned archive.
    if codesign --display "$app/Starling" >/dev/null 2>&1; then
        codesign --remove-signature "$app/Starling"
    fi
    ditto -c -k --keepParent "$staging/Payload" "$staging/Starling-unsigned.ipa"
    mv -f "$staging/Starling-unsigned.ipa" "$output/Starling-unsigned.ipa"
    echo "$output/Starling-unsigned.ipa"
else
    codesign --force --sign - "$app"
    # ditto merges directories; keep older bundle contents out of subsequent builds.
    if [[ -e "$output/Starling.app" ]]; then
        mv "$output/Starling.app" "$staging/previous.app"
    fi
    mv "$app" "$output/Starling.app"
    echo "$output/Starling.app"
fi
