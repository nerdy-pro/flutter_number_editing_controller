#!/usr/bin/env bash
set -euo pipefail

version=$(awk '$1 == "version:" {print $2}' pubspec.yaml)
stable='^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
if [[ ! $version =~ $stable || ${1:-} != "v$version" ]]; then
  echo "Expected a stable tag matching pubspec.yaml (v$version)" >&2
  exit 1
fi
