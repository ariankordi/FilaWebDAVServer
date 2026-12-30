#!/usr/bin/env bash
# Builds the Fila WebDAV app (FilaWebDAVServer) and packages it for TrollStore.

set -Eeuo pipefail

if [[ $# -ne 2 || ( "$1" != iOS && "$1" != tvOS ) ]]; then
    echo "usage: $0 <iOS|tvOS> <output.tipa>" >&2
    echo >&2
    echo "iOS covers iPhone and iPad. tvOS covers Apple TV." >&2
    echo "Set DERIVED_DATA to choose where build products go." >&2
    exit 64
fi
platform="$1"
mkdir -p "$(dirname "$2")"
output="$(cd "$(dirname "$2")" && pwd -P)/$(basename "$2")"
root="$(cd "$(dirname "$0")/.." && pwd -P)"
derived_data="${DERIVED_DATA:-/private/tmp/fila-deriveddata-webdav-server}"
if [[ "$platform" == iOS ]]; then sdk=iphoneos; else sdk=appletvos; fi

arguments=(
    -project "$root/Fila.xcodeproj"
    -scheme FilaWebDAVServer
    -configuration Release
    -destination "generic/platform=$platform"
    -derivedDataPath "$derived_data"
    -skipMacroValidation
    -skipPackagePluginValidation
    CODE_SIGNING_ALLOWED=NO
)
XCBUILD_LABEL="webdav-server-$platform" "$root/Scripts/run-xcodebuild.sh" "${arguments[@]}" build

staging="$(mktemp -d -t fila-webdav-server)"
trap 'rm -rf "$staging"' EXIT
mkdir "$staging/Payload"
cp -R "$derived_data/Build/Products/Release-$sdk/FilaWebDAVServer.app" "$staging/Payload/"
# TrollStore keeps the entitlements of an ad hoc signature when it signs the app again.
codesign --force --sign - --entitlements "$root/Packaging/FilaWebDAVServer.entitlements" "$staging/Payload/FilaWebDAVServer.app"
rm -f "$output"
(cd "$staging" && zip -qry "$output" Payload)
echo "$output"
