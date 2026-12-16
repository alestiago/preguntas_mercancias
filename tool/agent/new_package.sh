#!/usr/bin/env bash
#
# Creates a package in the workspace, with the repository's conventions: pubspec
# (workspace resolution, pinned SDK), analysis options, README, CLAUDE.md, a
# library and a test. Then adds it to the workspace and resolves.
#
#   ./tool/agent/new_package.sh <name>             # pure Dart package in packages/
#   ./tool/agent/new_package.sh <name> --flutter   # Flutter package in packages/
#   ./tool/agent/new_package.sh <name> --in <group>  # in packages/<group>/
#   ./tool/agent/new_package.sh example_client --flutter --in clients
#
# Names: quiz_* for shared packages, pm_* or scs_* for one product's, and
# *_test_kit for generic test helpers (see ADR 0005). Question banks go in
# packages/questions_bank/ by hand; add one without a product prefix to
# pm_product_of in tool/packages.sh. Fill in the README and
# CLAUDE.md before you commit.

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly repository_root

usage() {
  sed -n '3,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

name=""
group=""
flutter=false
while [[ $# -gt 0 ]]; do
  case "$1" in
    --flutter) flutter=true; shift ;;
    --in)
      [[ $# -ge 2 ]] || { echo "--in needs a group, such as clients or repositories." >&2; exit 2; }
      group="$2"
      shift 2 ;;
    -h | --help) usage; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *)
      [[ -z "$name" ]] || { echo "Only one name, please." >&2; exit 2; }
      name="$1"
      shift ;;
  esac
done

if [[ ! "$name" =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "Expected a package name in snake_case, got '$name'." >&2
  usage >&2
  exit 2
fi
if [[ -n "$group" && ! "$group" =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "Expected a group folder in snake_case, got '$group'." >&2
  exit 2
fi
package="packages/${group:+$group/}$name"
directory="$repository_root/$package"
# The way back to the repository root from the package.
if [[ -n "$group" ]]; then root_path="../../.."; else root_path="../.."; fi
if [[ -e "$directory" ]]; then
  echo "$package already exists." >&2
  exit 1
fi

sdk="$(sed -n 's/^  sdk: //p' "$repository_root/pubspec.yaml")"
mkdir -p "$directory/lib" "$directory/test"

if [[ "$flutter" == true ]]; then
  cat > "$directory/pubspec.yaml" <<YAML
name: $name
description: TODO one sentence about what this package is for.
version: 0.1.0
publish_to: none

resolution: workspace

environment:
  sdk: $sdk

dependencies:
  flutter:
    sdk: flutter

dev_dependencies:
  flutter_lints: ^6.0.0
  flutter_test:
    sdk: flutter
YAML
  test_import="package:flutter_test/flutter_test.dart"
  check="flutter analyze --no-pub, flutter test --no-pub"
else
  cat > "$directory/pubspec.yaml" <<YAML
name: $name
description: TODO one sentence about what this package is for.
version: 0.1.0
publish_to: none

resolution: workspace

environment:
  sdk: $sdk

dev_dependencies:
  flutter_lints: ^6.0.0
  test: ^1.31.1
YAML
  test_import="package:test/test.dart"
  check="dart analyze, dart test"
fi

cat > "$directory/analysis_options.yaml" <<YAML
include: $root_path/analysis_options.yaml

analyzer:
  exclude:
    - build/**
YAML

cat > "$directory/lib/$name.dart" <<DART
/// TODO: what this library offers.
library;
DART

cat > "$directory/test/${name}_test.dart" <<DART
import '$test_import';

void main() {
  test('TODO: replace with a real test', () {
    expect(true, isTrue);
  });
}
DART

cat > "$directory/README.md" <<MARKDOWN
# $name

TODO: what this package is for, and who uses it.
MARKDOWN

cat > "$directory/CLAUDE.md" <<MARKDOWN
# $name: agent notes

TODO: the rules an agent would get wrong in this package.

Check: \`fvm exec $root_path/tool/verify.sh --only $name\` ($check).
MARKDOWN

# Add it to the workspace after the last package and before the apps, so that
# dependencies still come before their dependents.
awk -v entry="  - $package" '
  /^workspace:/ { in_list = 1 }
  in_list && !added && /^  - (apps\/|widgetbook)/ { print entry; added = 1 }
  { print }
  END { if (!added) print entry }
' "$repository_root/pubspec.yaml" > "$repository_root/pubspec.yaml.new"
mv "$repository_root/pubspec.yaml.new" "$repository_root/pubspec.yaml"

(cd "$repository_root" && flutter pub get >/dev/null)

cat <<NEXT
Created $package and added it to the workspace (root pubspec.yaml).
Next:
  - replace the TODOs in pubspec.yaml, README.md, CLAUDE.md, lib/ and test/
  - list it in README.md (repository map) and .github/ISSUE_TEMPLATE/task.yml
  - move it in the workspace list if it depends on a package listed after it
NEXT
