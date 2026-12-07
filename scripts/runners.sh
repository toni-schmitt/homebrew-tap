#!/usr/bin/env bash
# Prints, as a JSON array, the GitHub runners to install a rendered file on:
# macOS on Apple silicon and on Intel, and for a formula that mentions
# on_linux, Linux on x64 and on ARM.
#
#   runners.sh <formula|cask> <file>
#
# Each platform gets its own install because a template can point each one at
# a different file, and a broken file for one of them still renders and hashes.
# The file is read as text, not evaluated, so every guess errs towards a runner
# too many: an install that cannot work fails the update, while a runner left
# out would let an untested file be published.
# shortcut: a package with depends_on arch: gets a runner it cannot install on,
# so it never publishes; ask Homebrew for the platforms once a package needs that.
set -euo pipefail

kind=$1
file=$2

runners='"macos-26","macos-26-intel"'
# Outside an if, so that grep's status 2, a file it cannot read, stops the script.
linux=$(grep -cE '^([^#]*[^[:alnum:]_#])?on_linux([^[:alnum:]_]|$)' "$file") || [ $? = 1 ]
if [ "$kind" = formula ] && [ "$linux" != 0 ]; then
  runners+=',"ubuntu-latest","ubuntu-24.04-arm"'
fi
echo "[$runners]"
