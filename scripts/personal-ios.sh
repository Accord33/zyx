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
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
# CocoaPods writes this folder's path into the project. A copy of ios/ is changed to the path the build server uses
cp -cR ios "$tmp/ios"
python3 -I - "$tmp" "${IOS_BUILD_SRC:-$HOME/ios-builds/src/zyx-local}" <<'PY'
import os, sys
stage, dest = sys.argv[1:]
root = os.getcwd()
old, new = root.encode(), dest.encode()
links = files = 0
for d, dirs, names in os.walk(stage + "/ios"):
    here = os.path.join(root, os.path.relpath(d, stage))  # where this folder sits in the repo
    for n in dirs + names:
        p = os.path.join(d, n)
        if os.path.islink(p):
            t = os.readlink(p)
            if t.startswith(root + "/"):
                os.remove(p)
                os.symlink(os.path.relpath(t, here), p)
                links += 1
            elif t.startswith("/"):
                sys.exit(f"link leaves the project: {p} -> {t}")
        elif os.path.isfile(p) and os.path.getsize(p) < 32 << 20:
            b = open(p, "rb").read()
            if old in b and b"\0" not in b:
                open(p, "wb").write(b.replace(old, new))
                files += 1
print(f"paths rewritten: {files} files, {links} links")
PY
echo 'export NODE_BINARY=/opt/homebrew/bin/node' > "$tmp/ios/.xcode.env.local"
COPYFILE_DISABLE=1 tar --exclude ./.git --exclude ./ios --exclude .DerivedData \
  --exclude './node_modules/react-native-skia-android' --exclude './node_modules/react-native-skia-apple-tvos' \
  --exclude './node_modules/react-native-skia-apple-macos' \
  --exclude './node_modules/@shopify/react-native-skia/libs/tvos' --exclude './node_modules/@shopify/react-native-skia/libs/macos' \
  --exclude 'ios/Pods/*-artifacts/*-debug.tar.gz' \
  -czf "$tmp/src.tgz" . -C "$tmp" ios
du -h "$tmp/src.tgz"
curl -fsS -H 'X-Ios-Build: 1' -H 'Content-Type: application/gzip' -X POST -T "$tmp/src.tgz" "$URL/api/upload/zyx"
