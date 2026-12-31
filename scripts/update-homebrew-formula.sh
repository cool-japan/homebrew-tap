#!/bin/bash
# update-homebrew-formula.sh NAME [VERSION]: writes a release of a program into its formula, and checks the result.
#
# It is for the formulas that install a finished program from the release page on GitHub. Without VERSION it takes the
# newest release. The checksums come from SHA256SUMS.txt, which .github/workflows/release.yml of the program attaches to
# the release. The script needs `gh` with a login (or GH_TOKEN), changes one file, and commits nothing.
set -euo pipefail

fail() { echo "error: $*" >&2; exit 1; }

[ $# -eq 1 ] || [ $# -eq 2 ] || { echo "usage: scripts/update-homebrew-formula.sh NAME [VERSION]" >&2; exit 1; }
cd "$(dirname "$0")/.."
name=$1
repository=cool-japan/$name
formula=Formula/$name.rb
[ -f "$formula" ] || fail "there is no $formula"
grep -q "/$repository/releases/download/" "$formula" ||
  fail "$formula does not install a program from the release page; use: python3 scripts/bump.py $name"

version=${2:-$(gh release view --repo "$repository" --json tagName --jq .tagName)}
version=${version#v}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "'$version' is not a version"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/downloads" "$work/program" "$work/home"
gh release download "v$version" --repo "$repository" --pattern SHA256SUMS.txt --dir "$work"

# Each address names its target, and the checksum follows it. The version of the formula is the one in the addresses.
awk -v name="$name" -v version="$version" '
  NR == FNR { sums[$2] = $1; next }
  $1 == "url" {
    if (!match($2, /(aarch64|x86_64)-(apple-darwin|unknown-linux-musl)\.tar\.gz/)) {
      print "error: line " FNR ": an address without a target" > "/dev/stderr"; exit 1
    }
    file = name "-" version "-" substr($2, RSTART, RLENGTH)
    sub(/releases\/download\/.*"/, "releases/download/v" version "/" file "\"")
  }
  $1 == "sha256" {
    if (sums[file] !~ /^[0-9a-f]+$/ || length(sums[file]) != 64) {
      print "error: SHA256SUMS.txt has no checksum for " file > "/dev/stderr"; exit 1
    }
    sub(/"[0-9a-f]*"/, "\"" sums[file] "\"")
  }
  { print }
' "$work/SHA256SUMS.txt" "$formula" > "$work/new.rb"

# What Homebrew will download, by the addresses and checksums in the new formula
count=0
while read -r address sum; do
  curl --fail --silent --show-error --location --retry 3 --output "$work/downloads/${address##*/}" "$address"
  echo "$sum  $work/downloads/${address##*/}" | shasum -a 256 --check --status || fail "$address does not have the checksum $sum"
  echo "$sum  ${address##*/}"
  count=$((count + 1))
done < <(awk -F '"' '$1 ~ /^ *url / { url = $2 } $1 ~ /^ *sha256 / { print url, $2 }' "$work/new.rb")
[ "$count" -eq 4 ] || fail "$formula has $count archives in place of 4"

# The program for this computer. It is started without the environment, which may hold the login of `gh`. In a workflow it
# is not started at all: a token may be on the disk there, and the workflow has tried the program in a job without one.
if [ -z "${CI:-}" ]; then
  case $(uname -s) in
    Darwin) target=$(uname -m | sed 's/arm64/aarch64/')-apple-darwin ;;
    *) target=$(uname -m)-unknown-linux-musl ;;
  esac
  program=$name-$version-$target/$name
  tar -xzf "$work/downloads/$name-$version-$target.tar.gz" -C "$work/program" "$program"
  env -i HOME="$work/home" PATH=/usr/bin:/bin "$work/program/$program" --version | grep -F "$version" ||
    fail "$name for $target is not version $version"
fi

if cmp -s "$work/new.rb" "$formula"; then
  echo "$formula has $version already"
else
  # A rebuild of the old version says nothing about the new one.
  sed '/^  revision [0-9]*$/d' "$work/new.rb" > "$formula"
  echo "$formula has $version now; commit and push it"
fi
