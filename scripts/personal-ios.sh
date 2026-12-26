#!/usr/bin/env bash
# Personal iOS build: makes the Xcode project here, sends it to the Mac mini, which signs it and serves the install page.
#   scripts/personal-ios.sh            prepare and build
#   scripts/personal-ios.sh --resend   send again without preparing
set -euo pipefail
cd "$(dirname "$0")/.."
URL="${IOS_BUILD_URL:?set IOS_BUILD_URL to the build server}"
if [ "${1:-}" != --resend ]; then
  npm ci --no-audit --no-fund
  LANG=en_US.UTF-8 CI=1 npx expo prebuild --platform ios --clean
  git checkout -q package.json # prebuild rewrites its scripts
fi
# CocoaPods leaves absolute links to this folder; the build runs in another one
python3 -I - <<'PY'
import os
root = os.getcwd()
for top in ("ios", "node_modules"):
    for d, dirs, files in os.walk(top):
        for n in dirs + files:
            p = os.path.join(d, n)
            if os.path.islink(p) and os.readlink(p).startswith(root + "/"):
                t = os.path.relpath(os.readlink(p), os.path.join(root, d))
                os.remove(p)
                os.symlink(t, p)
PY
echo 'export NODE_BINARY=/opt/homebrew/bin/node' > ios/.xcode.env.local
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
COPYFILE_DISABLE=1 tar --exclude ./.git --exclude './node_modules/react-native-skia-android' \
  --exclude './node_modules/react-native-skia-apple-tvos' --exclude './node_modules/react-native-skia-apple-macos' \
  --exclude './node_modules/@shopify/react-native-skia/libs/tvos' --exclude './node_modules/@shopify/react-native-skia/libs/macos' \
  --exclude './ios/Pods/*-artifacts/*-debug.tar.gz' \
  -czf "$tmp/src.tgz" .
du -h "$tmp/src.tgz"
curl -fsS -H 'X-Ios-Build: 1' -H 'Content-Type: application/gzip' -X POST -T "$tmp/src.tgz" "$URL/api/upload/zyx"
