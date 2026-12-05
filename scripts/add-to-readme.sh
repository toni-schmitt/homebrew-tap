#!/usr/bin/env bash
# Lists a formula or cask in the README the first time it is published.
#
#   add-to-readme.sh <readme> <formula|cask> <name> <repo> <published-file>
#
# Adds the install command to the "## Install" block and a row to the
# "## Formulae" or "## Casks" table, using the file's `desc`. Does nothing when
# the README already has the install command, so the hand-written text around
# it is never rewritten.
set -euo pipefail

if [ "$#" -ne 5 ]; then
  echo "usage: add-to-readme.sh <readme> <formula|cask> <name> <repo> <published-file>" >&2
  exit 2
fi
readme=$1
kind=$2
name=$3
repo=$4
file=$5

owner=toni-schmitt

case "$kind" in
  formula) install="brew install $owner/tap/$name" section="## Formulae" ;;
  cask) install="brew install --cask $owner/tap/$name" section="## Casks" ;;
  *)
    echo "add-to-readme: kind must be formula or cask, not '$kind'" >&2
    exit 2
    ;;
esac

if grep -qxF "$install" "$readme"; then
  exit 0
fi

desc=$(sed -n 's/^[[:space:]]*desc "\(.*\)"$/\1/p' "$file" | head -n 1)
if [ -z "$desc" ]; then
  echo "add-to-readme: $file has no desc" >&2
  exit 1
fi

# Passed through the environment: awk -v would interpret the backslash that
# escapes a | inside the table cell.
INSTALL=$install \
  ROW="| [\`$name\`]($file) | ${desc//|/\\|}. Source: [$owner/$repo](https://github.com/$owner/$repo) |" \
  SECTION=$section \
  KIND=$kind \
  awk '
    { lines[NR] = $0 }
    /^brew install / {
      any_install = NR
      if (($0 ~ / --cask /) == (ENVIRON["KIND"] == "cask")) same_kind = NR
    }
    /^## / { in_section = ($0 == ENVIRON["SECTION"]) }
    in_section && /^\|/ { last_row = NR }
    END {
      install_after = same_kind ? same_kind : any_install
      if (!install_after || !last_row) {
        print "add-to-readme: no install block or no " ENVIRON["SECTION"] " table" > "/dev/stderr"
        exit 1
      }
      for (i = 1; i <= NR; i++) {
        print lines[i]
        if (i == install_after) print ENVIRON["INSTALL"]
        if (i == last_row) print ENVIRON["ROW"]
      }
    }
  ' "$readme" > "$readme.new"
mv "$readme.new" "$readme"
