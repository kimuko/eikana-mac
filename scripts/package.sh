#!/bin/zsh
# dist/英かな.app を作り直し、リリース用のzipにする
set -euo pipefail
cd "${0:A:h}/.."
export VERSION=${VERSION:-1.0.0}
./scripts/build.sh
ZIP="dist/eikana-mac-$VERSION.zip"
ditto -c -k --norsrc --noextattr --keepParent "dist/英かな.app" "$ZIP"
shasum -a 256 "$ZIP"
