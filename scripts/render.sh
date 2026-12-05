#!/usr/bin/env bash
# Fills in a formula or cask template from a release and prints the result.
#
#   render.sh <template> <version> <assets-dir>
#
# Placeholders:
#   @@VERSION@@          the version, without the leading "v"
#   @@SHA256:<file>@@    the SHA-256 of <file> in <assets-dir>; "{version}" in
#                        the file name is replaced by the version first
#
# Homebrew's own interpolations ({{appdir}}, #{version}) are left alone, which
# is why the placeholders use @@ rather than {{ }}.
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "usage: render.sh <template> <version> <assets-dir>" >&2
  exit 2
fi
template=$1
version=$2
assets=$3

# The version lands inside URLs and Ruby strings, so its shape is constrained
# rather than trusted.
case "$version" in
  '' | *[!0-9A-Za-z.+-]* | [!0-9]*)
    echo "render: refusing version '$version'" >&2
    exit 1
    ;;
esac

# Without both, the template would publish the same file for every release and
# a stale copy would pass as the requested version.
if ! grep -qF '@@VERSION@@' "$template"; then
  echo "render: the template has no @@VERSION@@" >&2
  exit 1
fi
if ! grep -qE '@@SHA256:[^@]+@@' "$template"; then
  echo "render: the template has no @@SHA256:<file>@@" >&2
  exit 1
fi

content=$(cat "$template")
content=${content//@@VERSION@@/$version}

while IFS= read -r token; do
  pattern=${token#@@SHA256:}
  pattern=${pattern%@@}
  file=${pattern//\{version\}/$version}
  case "$file" in
    '' | */* | .*)
      echo "render: '$token' must name a plain file in the release" >&2
      exit 1
      ;;
  esac
  if [ ! -f "$assets/$file" ]; then
    echo "render: the release has no file '$file' (from $token)" >&2
    exit 1
  fi
  # Assigned on its own line: `set -e` ignores a failure inside a substitution
  # that is used as an argument, which would turn a missing tool into an empty
  # checksum.
  sha=$(shasum -a 256 "$assets/$file")
  sha=${sha%% *}
  content=${content//"$token"/$sha}
done < <(grep -oE '@@SHA256:[^@]+@@' "$template" | sort -u)

if printf '%s\n' "$content" | grep -n '@@' >&2; then
  echo "render: the lines above still contain @@ placeholders" >&2
  exit 1
fi

# Every version the file states, in version stanzas and in release URLs, has
# to be this one: a version hard-coded for one platform would install another
# release under this one's name. Ruby's #{version} refers to the stanza.
stated=$(printf '%s\n' "$content" \
  | sed -n -e 's/^[[:space:]]*version "\([^"]*\)".*/\1/p' \
    -e 's|^[[:space:]]*url "[^"]*/releases/download/v\([^/"]*\)/.*|\1|p' \
  | grep -vxF '#{version}' | sort -u || true)
if [ "$stated" != "$version" ]; then
  echo "render: the file states version(s) '$(printf '%s' "$stated" | tr '\n' ' ')', not $version" >&2
  exit 1
fi

printf '%s\n' "$content"
