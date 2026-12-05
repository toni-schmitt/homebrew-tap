#!/usr/bin/env bash
# Fails unless each given file that exists downloads from <owner>/<repo>: one
# of its url lines has to start with
# https://github.com/<owner>/<repo>/releases/download/.
#
#   check-owner.sh <owner>/<repo> <file>...
#
# Given the published formula and cask of a name, it keeps a package with the
# repository that first published it, so one product cannot replace another's.
# Given a rendered file, it keeps a first release from publishing a file that
# its own next release would then fail on.
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "usage: check-owner.sh <owner>/<repo> <file>..." >&2
  exit 2
fi
source=$1
shift
prefix="https://github.com/$source/releases/download/"

for file in "$@"; do
  if [ ! -f "$file" ]; then
    continue
  fi
  # Only url lines count: a comment or the homepage proves nothing about where
  # the package comes from.
  found=false
  while IFS= read -r url; do
    case $url in
      "$prefix"*) found=true ;;
    esac
  done < <(sed -n 's/^[[:space:]]*url "\([^"]*\)".*/\1/p' "$file")
  if [ "$found" = false ]; then
    echo "check-owner: $file does not download from $source" >&2
    exit 1
  fi
done
