#!/usr/bin/env bash
# Prints, as a JSON array, the GitHub runners to install a rendered file on:
# every platform Homebrew offers it on. That is macOS on Apple silicon and on
# Intel, and for a formula with an on_linux block, Linux on x64 and on ARM. A
# top-level depends_on arch: leaves out the other architecture.
#
#   runners.sh <formula|cask> <file>
#
# Each platform gets its own install because a template can point each one at
# a different file, and a broken file for one of them still renders and hashes.
# shortcut: a depends_on arch: inside an on_macos or on_linux block is not read
# and adds a runner the install fails on; read the nesting once a package needs it.
set -euo pipefail

kind=$1
file=$2

arch=$(sed -n 's/^  depends_on arch: :\([a-z0-9_]*\).*/\1/p' "$file")
case $arch in
  '') arm=yes intel=yes ;;
  arm64 | arm) arm=yes intel=no ;;
  x86_64 | intel) arm=no intel=yes ;;
  *)
    echo "runners.sh: unknown depends_on arch: :$arch in $file" >&2
    exit 1
    ;;
esac

runners=()
[ "$arm" = no ] || runners+=(macos-26)
[ "$intel" = no ] || runners+=(macos-26-intel)
if [ "$kind" = formula ] && grep -qE '^[[:space:]]*on_linux do' "$file"; then
  [ "$intel" = no ] || runners+=(ubuntu-latest)
  [ "$arm" = no ] || runners+=(ubuntu-24.04-arm)
fi
printf '%s\n' "${runners[@]}" | jq -Rnc '[inputs]'
