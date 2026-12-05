#!/usr/bin/env bash
# Decides whether a rendered formula or cask may replace the published one.
#
#   publish-check.sh <rendered> <published>
#
# Prints "write" when <rendered> is new or a newer version, "same" when it is
# identical to <published>, and fails when it would move users to an older
# version or change the files of a version already published. A re-run of an
# old release must not undo a newer one, and a published version must stay
# reproducible, so a changed release ships as a new version instead.
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "usage: publish-check.sh <rendered> <published>" >&2
  exit 2
fi
rendered=$1
published=$2

# Casks state the version; formulae usually leave Homebrew to read it from the
# release URL (url ".../releases/download/v<version>/...").
version_of() {
  local version
  version=$(sed -n 's/^[[:space:]]*version "\([^"]*\)".*/\1/p' "$1" | head -n 1)
  if [ -z "$version" ]; then
    version=$(sed -n 's|^[[:space:]]*url "[^"]*/releases/download/v\([^/"]*\)/.*|\1|p' "$1" | head -n 1)
  fi
  if [ -z "$version" ]; then
    echo "publish-check: cannot tell the version of $1" >&2
    return 1
  fi
  printf '%s\n' "$version"
}

if [ ! -f "$published" ]; then
  echo write
  exit 0
fi

new=$(version_of "$rendered")
old=$(version_of "$published")

if [ "$new" = "$old" ]; then
  if cmp -s "$rendered" "$published"; then
    echo same
    exit 0
  fi
  echo "publish-check: $old is already published with different contents; release a new version instead" >&2
  exit 1
fi

highest=$(printf '%s\n%s\n' "$old" "$new" | sort -V | tail -n 1)
if [ "$highest" != "$new" ]; then
  echo "publish-check: refusing to replace $old with the older $new" >&2
  exit 1
fi
echo write
