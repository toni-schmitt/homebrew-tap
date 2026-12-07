#!/usr/bin/env bash
# Tests for render.sh, publish-check.sh, check-owner.sh and add-to-readme.sh.
# Run from anywhere.
set -euo pipefail

scripts=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

pass() { echo "ok   $1"; }
fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}
# expect_ok <label> <command...>: the command succeeds.
expect_ok() {
  local label=$1
  shift
  if "$@" >"$work/out" 2>"$work/err"; then pass "$label"; else fail "$label: $(cat "$work/err")"; fi
}
# expect_fail <label> <command...>: the command fails.
expect_fail() {
  local label=$1
  shift
  if "$@" >"$work/out" 2>"$work/err"; then fail "$label: succeeded"; else pass "$label"; fi
}

# --- render.sh

mkdir -p "$work/assets"
printf 'app' >"$work/assets/App-1.2.3.zip"
printf 'arm' >"$work/assets/tool-arm64.tar.gz"
sha_app=$(shasum -a 256 "$work/assets/App-1.2.3.zip" | cut -d' ' -f1)
sha_arm=$(shasum -a 256 "$work/assets/tool-arm64.tar.gz" | cut -d' ' -f1)

cat >"$work/cask.tmpl" <<'EOF'
cask "app" do
  version "@@VERSION@@"
  sha256 "@@SHA256:App-{version}.zip@@"
  url "https://example.com/v#{version}/App-#{version}.zip"
  postflight do
    system_command "xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/App.app"]
  end
end
EOF
expect_ok "render fills a cask" "$scripts/render.sh" "$work/cask.tmpl" 1.2.3 "$work/assets"
grep -qxF '  version "1.2.3"' "$work/out" && pass "render sets the version" || fail "render sets the version"
grep -qxF "  sha256 \"$sha_app\"" "$work/out" && pass "render expands {version} in file names" || fail "render expands {version} in file names"
grep -qF '{{appdir}}/App.app' "$work/out" && pass "render keeps Homebrew's {{appdir}}" || fail "render keeps Homebrew's {{appdir}}"
grep -qF '#{version}' "$work/out" && pass "render keeps Ruby's #{version}" || fail "render keeps Ruby's #{version}"

cat >"$work/formula.tmpl" <<'EOF'
class Tool < Formula
  url "https://example.com/releases/download/v@@VERSION@@/tool-arm64.tar.gz"
  sha256 "@@SHA256:tool-arm64.tar.gz@@"
  on_linux do
    sha256 "@@SHA256:tool-arm64.tar.gz@@"
  end
end
EOF
expect_ok "render fills a formula" "$scripts/render.sh" "$work/formula.tmpl" 1.2.3 "$work/assets"
[ "$(grep -cF "sha256 \"$sha_arm\"" "$work/out")" = 2 ] && pass "render replaces every occurrence" || fail "render replaces every occurrence"

printf 'version "@@VERSION@@"\nsha256 "@@SHA256:missing.zip@@"\n' >"$work/missing.tmpl"
expect_fail "render fails on a file missing from the release" "$scripts/render.sh" "$work/missing.tmpl" 1.2.3 "$work/assets"
printf 'version "1.0.0"\nsha256 "@@SHA256:App-1.2.3.zip@@"\n' >"$work/noversion.tmpl"
expect_fail "render refuses a template without @@VERSION@@" "$scripts/render.sh" "$work/noversion.tmpl" 1.2.3 "$work/assets"
printf 'version "@@VERSION@@"\nsha256 "%s"\n' "$sha_app" >"$work/nosha.tmpl"
expect_fail "render refuses a template without @@SHA256:<file>@@" "$scripts/render.sh" "$work/nosha.tmpl" 1.2.3 "$work/assets"
printf 'version "@@VERSION@@"\nsha256 "@@SHA256:../assets/App-1.2.3.zip@@"\n' >"$work/escape.tmpl"
expect_fail "render refuses paths outside the release" "$scripts/render.sh" "$work/escape.tmpl" 1.2.3 "$work/assets"
printf 'version "@@VERSION@@"\nsha256 "@@SHA256:App-1.2.3.zip@@"\nsha256 "@@SHA_APP@@"\n' >"$work/old.tmpl"
expect_fail "render fails on unknown placeholders" "$scripts/render.sh" "$work/old.tmpl" 1.2.3 "$work/assets"
grep -qF 'still contain @@ placeholders' "$work/err" && pass "render names the unknown placeholders" || fail "render names the unknown placeholders"
cat >"$work/twoversions.tmpl" <<'EOF'
cask "app" do
  on_arm do
    version "@@VERSION@@"
    sha256 "@@SHA256:App-{version}.zip@@"
  end
  on_intel do
    version "1.0.0"
    sha256 "@@SHA256:App-{version}.zip@@"
  end
end
EOF
expect_fail "render refuses a version hard-coded for one platform" "$scripts/render.sh" "$work/twoversions.tmpl" 1.2.3 "$work/assets"
printf 'class Tool < Formula\n  desc "@@VERSION@@"\n  sha256 "@@SHA256:App-1.2.3.zip@@"\nend\n' >"$work/noversionline.tmpl"
expect_fail "render refuses a file that states no version" "$scripts/render.sh" "$work/noversionline.tmpl" 1.2.3 "$work/assets"
{ echo '# see https://example.com/releases/download/v9.9.9/x'; cat "$work/formula.tmpl"; } >"$work/commented.tmpl"
expect_ok "render reads versions from version and url lines only" "$scripts/render.sh" "$work/commented.tmpl" 1.2.3 "$work/assets"
printf '%s\n' 'class Tool < Formula' \
  '  url "https://example.com/releases/download/v1.0.0/tool-arm64.tar.gz" # https://example.com/releases/download/v@@VERSION@@/x' \
  '  sha256 "@@SHA256:tool-arm64.tar.gz@@"' 'end' >"$work/inline.tmpl"
expect_fail "render reads the url, not a comment after it" "$scripts/render.sh" "$work/inline.tmpl" 1.2.3 "$work/assets"
expect_fail "render refuses a version with a quote" "$scripts/render.sh" "$work/cask.tmpl" '1.2.3"' "$work/assets"
expect_fail "render refuses a version with a slash" "$scripts/render.sh" "$work/cask.tmpl" '1.2/3' "$work/assets"

# --- publish-check.sh

formula() { printf 'class Tool < Formula\n  url "https://example.com/releases/download/v%s/tool.tar.gz"\n  sha256 "%s"\nend\n' "$1" "$2"; }
cask() { printf 'cask "app" do\n  version "%s"\n  sha256 "%s"\nend\n' "$1" "$2"; }

formula 2026.12.0 aaa >"$work/new.rb"
expect_ok "publish-check allows a new file" "$scripts/publish-check.sh" "$work/new.rb" "$work/absent.rb"
[ "$(cat "$work/out")" = write ] && pass "publish-check says write for a new file" || fail "publish-check says write for a new file"

formula 0.3.0 bbb >"$work/old.rb"
expect_ok "publish-check allows SemVer to CalVer" "$scripts/publish-check.sh" "$work/new.rb" "$work/old.rb"
[ "$(cat "$work/out")" = write ] && pass "publish-check says write for an upgrade" || fail "publish-check says write for an upgrade"
expect_fail "publish-check refuses a downgrade" "$scripts/publish-check.sh" "$work/old.rb" "$work/new.rb"

cp "$work/new.rb" "$work/same.rb"
expect_ok "publish-check accepts an identical file" "$scripts/publish-check.sh" "$work/new.rb" "$work/same.rb"
[ "$(cat "$work/out")" = same ] && pass "publish-check says same" || fail "publish-check says same"
formula 2026.12.0 ccc >"$work/changed.rb"
expect_fail "publish-check refuses changed files under one version" "$scripts/publish-check.sh" "$work/changed.rb" "$work/new.rb"
# Read as 9999.9.9, either comment would turn this refusal into an upgrade.
{ echo '# see https://example.com/releases/download/v9999.9.9/x'; formula 2026.12.0 ddd; } >"$work/commented.rb"
expect_fail "publish-check reads the version from url lines only" "$scripts/publish-check.sh" "$work/commented.rb" "$work/new.rb"
printf 'class Tool < Formula\n  url "https://example.com/releases/download/v2026.12.0/tool.tar.gz" # /releases/download/v9999.9.9/\n  sha256 "eee"\nend\n' >"$work/inline.rb"
expect_fail "publish-check reads the url, not a comment after it" "$scripts/publish-check.sh" "$work/inline.rb" "$work/new.rb"

cask 2026.12.10 aaa >"$work/c10.rb"
cask 2026.12.9 aaa >"$work/c9.rb"
expect_ok "publish-check orders versions numerically" "$scripts/publish-check.sh" "$work/c10.rb" "$work/c9.rb"
expect_fail "publish-check refuses 2026.12.9 over 2026.12.10" "$scripts/publish-check.sh" "$work/c9.rb" "$work/c10.rb"

# --- check-owner.sh

mkdir -p "$work/tap/Formula" "$work/tap/Casks"
printf '# from https://github.com/me/other/releases/download/\nclass Tool < Formula\n  url "https://github.com/me/tool/releases/download/v1/tool.tar.gz"\nend\n' >"$work/tap/Formula/tool.rb"
printf 'cask "app" do\n  url "https://github.com/me/app/releases/download/v#{version}/App.zip"\nend\n' >"$work/tap/Casks/app.rb"
printf 'cask "cdn" do\n  url "https://cdn.example.com/App.zip?from=https://github.com/me/cdn/releases/download/v1/"\nend\n' >"$work/tap/cdn.rb"
in_tap() { (cd "$work/tap" && "$@"); }
expect_ok "check-owner allows the repository that published it" in_tap "$scripts/check-owner.sh" me/tool Formula/tool.rb Casks/tool.rb
expect_ok "check-owner allows a name nobody published" in_tap "$scripts/check-owner.sh" me/new Formula/new.rb Casks/new.rb
expect_fail "check-owner refuses another repository, whatever comments say" in_tap "$scripts/check-owner.sh" me/other Formula/tool.rb Casks/tool.rb
expect_fail "check-owner refuses a formula named like a published cask" in_tap "$scripts/check-owner.sh" me/other Formula/app.rb Casks/app.rb
expect_fail "check-owner refuses a repository whose name extends the owner's" in_tap "$scripts/check-owner.sh" me/tool-x Formula/tool.rb
printf 'class Toolx < Formula\n  url "https://github.com/me/tool-x/releases/download/v1/tool.tar.gz"\nend\n' >"$work/tap/Formula/toolx.rb"
expect_fail "check-owner refuses a repository whose name the owner's extends" in_tap "$scripts/check-owner.sh" me/tool Formula/toolx.rb
expect_fail "check-owner requires the GitHub URL at the start" in_tap "$scripts/check-owner.sh" me/cdn cdn.rb

# --- add-to-readme.sh

cat >"$work/README.md" <<'EOF'
# homebrew-tap

## Install

```sh
brew install toni-schmitt/tap/ember
brew install --cask toni-schmitt/tap/balarm
```

## Formulae

| Formula | Description |
|---|---|
| [`ember`](Formula/ember.rb) | Ember. Source: [toni-schmitt/claude-code-statusline](https://github.com/toni-schmitt/claude-code-statusline) |

## Casks

| Cask | Description |
|---|---|
| [`balarm`](Casks/balarm.rb) | Balarm. Source: [toni-schmitt/balarm](https://github.com/toni-schmitt/balarm) |

## A note on updates

| not | a table row to extend |
EOF
cp "$work/README.md" "$work/README.orig"

printf 'class Tool < Formula\n  desc "Pipes | and things"\nend\n' >"$work/tool.rb"
expect_ok "add-to-readme adds a formula" "$scripts/add-to-readme.sh" "$work/README.md" formula tool tool-repo "$work/tool.rb"
sed -n '/^brew install toni-schmitt\/tap\/ember$/{n;p;}' "$work/README.md" | grep -qxF 'brew install toni-schmitt/tap/tool' \
  && pass "add-to-readme puts the formula after the other formulae" || fail "add-to-readme puts the formula after the other formulae"
sed -n '/^## Formulae/,/^## Casks/p' "$work/README.md" | grep -qF '| Pipes \| and things. Source: [toni-schmitt/tool-repo](https://github.com/toni-schmitt/tool-repo) |' \
  && pass "add-to-readme adds an escaped row to the formula table" || fail "add-to-readme adds an escaped row to the formula table"

printf 'cask "app" do\n  desc "An app"\nend\n' >"$work/app.rb"
expect_ok "add-to-readme adds a cask" "$scripts/add-to-readme.sh" "$work/README.md" cask app app "$work/app.rb"
tail -n 2 <(sed -n '/^```sh/,/^```$/p' "$work/README.md") | head -n 1 | grep -qxF 'brew install --cask toni-schmitt/tap/app' \
  && pass "add-to-readme puts the cask last in the install block" || fail "add-to-readme puts the cask last in the install block"
sed -n '/^## Casks/,/^## A note/p' "$work/README.md" | grep -qF "[\`app\`]($work/app.rb) | An app." \
  && pass "add-to-readme adds a row to the cask table" || fail "add-to-readme adds a row to the cask table"
[ "$(grep -c '^| \[' "$work/README.md")" = 4 ] && pass "add-to-readme leaves other tables alone" || fail "add-to-readme leaves other tables alone"

cp "$work/README.md" "$work/README.twice"
expect_ok "add-to-readme accepts a listed cask" "$scripts/add-to-readme.sh" "$work/README.md" cask app app "$work/app.rb"
cmp -s "$work/README.md" "$work/README.twice" && pass "add-to-readme leaves a listed package alone" || fail "add-to-readme leaves a listed package alone"

printf 'cask "app" do\nend\n' >"$work/nodesc.rb"
cp "$work/README.orig" "$work/README.md"
expect_fail "add-to-readme fails without a desc" "$scripts/add-to-readme.sh" "$work/README.md" cask other other "$work/nodesc.rb"
cmp -s "$work/README.md" "$work/README.orig" && pass "add-to-readme leaves the README alone on failure" || fail "add-to-readme leaves the README alone on failure"

# --- runners.sh

# expect_runners <label> <expected JSON> <kind> <file contents>
expect_runners() {
  printf '%b' "$4" >"$work/runners.rb"
  local got
  got=$("$scripts/runners.sh" "$3" "$work/runners.rb" 2>&1) || got="failed: $got"
  [ "$got" = "$2" ] && pass "$1" || fail "$1: expected $2, got $got"
}
expect_runners "runners puts a cask on both macOS architectures" '["macos-26","macos-26-intel"]' \
  cask 'cask "app" do\n  url "x"\nend\n'
expect_runners "runners puts a formula without on_linux on macOS only" '["macos-26","macos-26-intel"]' \
  formula 'class Tool < Formula\n  url "x"\nend\n'
expect_runners "runners puts a formula with on_linux on both Linux architectures" \
  '["macos-26","macos-26-intel","ubuntu-latest","ubuntu-24.04-arm"]' \
  formula 'class Tool < Formula\n  on_linux do\n    url "x"\n  end\nend\n'
expect_runners "runners keeps a cask with on_linux on macOS" '["macos-26","macos-26-intel"]' \
  cask 'cask "app" do\n  on_linux do\n    url "x"\n  end\nend\n'
expect_runners "runners finds on_linux before a line continuation" \
  '["macos-26","macos-26-intel","ubuntu-latest","ubuntu-24.04-arm"]' \
  formula 'class Tool < Formula\n  on_linux \\\n  do\n    url "x"\n  end\nend\n'
expect_runners "runners counts on_linux in a heredoc, so a guess adds runners" \
  '["macos-26","macos-26-intel","ubuntu-latest","ubuntu-24.04-arm"]' \
  formula 'class Tool < Formula\n  def caveats\n    <<~EOS\n      on_linux do\n    EOS\n  end\nend\n'
expect_runners "runners ignores on_linux in a comment" '["macos-26","macos-26-intel"]' \
  formula 'class Tool < Formula\n  # on_linux do\n  url "x" # on_linux\nend\n'
! "$scripts/runners.sh" formula "$work/missing.rb" >/dev/null 2>&1 \
  && pass "runners fails on a file it cannot read" || fail "runners fails on a file it cannot read"

echo
if [ "$failures" -ne 0 ]; then
  echo "$failures failed" >&2
  exit 1
fi
echo "all passed"
