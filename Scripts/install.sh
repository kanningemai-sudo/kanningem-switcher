#!/bin/zsh
set -euo pipefail

script_dir=${0:A:h}
project_dir=${script_dir:h}
app_name=KanningemSwitcher.app
source_app="$project_dir/dist/$app_name"
installed_app="/Applications/$app_name"

"$script_dir/build-app.sh" release

running_pid=$(pgrep -x KanningemSwitcher | head -1 || true)
if [[ -n "$running_pid" ]]; then
  kill "$running_pid"
fi

ditto "$source_app" "$installed_app"
codesign --verify --deep --strict --verbose=2 "$installed_app"
open "$installed_app"

echo "$installed_app"
