#!/usr/bin/env bash
set -euo pipefail

version=$(awk '$1 == "version:" {print $2}' pubspec.yaml)
stable='^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
if [[ ! $version =~ $stable || ${1:-} != "v$version" ]]; then
  echo "Expected a stable tag matching pubspec.yaml (v$version)" >&2
  exit 1
fi

heading=$(awk '/^## / {print; exit}' CHANGELOG.md)
if [[ $heading != "## $version" ]] ||
   ! grep -Fxq "flutter pub add \"number_editing_controller:^$version\"" README.md; then
  echo "Update the first changelog heading and README install command to $version" >&2
  exit 1
fi

awk -v version="$version" '
  /^  [^ ]/ { package = ($1 == "number_editing_controller:") }
  package && $1 == "source:" && $2 == "path" { local_source = 1 }
  package && $1 == "version:" && $2 == "\"" version "\"" { matches = 1 }
  END { exit !(local_source && matches) }
' example/pubspec.lock || {
  echo "Refresh the example lockfile for version $version" >&2
  exit 1
}
