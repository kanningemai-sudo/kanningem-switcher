#!/bin/zsh
set -euo pipefail

script_dir=${0:A:h}
project_dir=${script_dir:h}
"$script_dir/build-app.sh" release
open "$project_dir/dist/KanningemSwitcher.app"
