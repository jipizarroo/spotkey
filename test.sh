#!/bin/bash
# Runs the tests. Without full Xcode, SwiftPM needs to be told where Swift Testing lives.
set -euo pipefail
cd "$(dirname "$0")"

dev=$(xcode-select -p)
flags=()
if [[ $dev == */CommandLineTools ]]; then
  fw=$dev/Library/Developer/Frameworks
  flags=(-Xswiftc -F -Xswiftc "$fw" -Xlinker -F -Xlinker "$fw"
         -Xlinker -rpath -Xlinker "$fw" -Xlinker -rpath -Xlinker "$dev/Library/Developer/usr/lib")
fi
swift test ${flags[@]+"${flags[@]}"} "$@"
