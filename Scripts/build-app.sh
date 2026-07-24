#!/bin/zsh
set -euo pipefail

script_dir=${0:A:h}
project_dir=${script_dir:h}
configuration=${1:-release}

cd "$project_dir"
swift build -c "$configuration" --arch arm64
binary_dir=$(swift build -c "$configuration" --arch arm64 --show-bin-path)

app_dir="$project_dir/dist/KanningemSwitcher.app"
contents_dir="$app_dir/Contents"
executable_dir="$contents_dir/MacOS"
resources_dir="$contents_dir/Resources"

rm -rf "$app_dir"
mkdir -p "$executable_dir" "$resources_dir"
cp "$binary_dir/KanningemSwitcher" "$executable_dir/KanningemSwitcher"
cp "$project_dir/Resources/Info.plist" "$contents_dir/Info.plist"

core_resources=$(find "$binary_dir" -maxdepth 1 -type d -name 'KanningemSwitcher_SwitcherCore.bundle' -print -quit)
if [[ -n "$core_resources" ]]; then
  cp -R "$core_resources" "$resources_dir/"
else
  echo "Bundled dictionaries were not produced by SwiftPM." >&2
  exit 1
fi

signing_identity=${KANNINGEM_SIGNING_IDENTITY:-}
if [[ -z "$signing_identity" ]]; then
  signing_identity=$(
    security find-identity -v -p codesigning 2>/dev/null \
      | awk -F'"' '/Apple Development:/ { print $2; exit }'
  )
fi
if [[ -z "$signing_identity" ]]; then
  signing_identity=-
fi

codesign \
  --force \
  --deep \
  --sign "$signing_identity" \
  --identifier dev.kanningem.switcher \
  "$app_dir"
codesign --verify --deep --strict --verbose=2 "$app_dir"

echo "Signing identity: $signing_identity"
echo "$app_dir"
