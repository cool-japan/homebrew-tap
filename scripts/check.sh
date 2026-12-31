#!/bin/sh
# check.sh FORMULA...: installs the formulas of this folder from source in a fresh container, tests and audits them.
# It needs Docker. JOBS is the number of processor cores to use (4).
set -eu
cd "$(dirname "$0")/.."
[ $# -gt 0 ] || { echo "usage: scripts/check.sh FORMULA..." >&2; exit 1; }
docker run --rm --cpus "${JOBS:-4}" -e HOMEBREW_MAKE_JOBS="${JOBS:-4}" -e HOMEBREW_NO_ANALYTICS=1 -e HOMEBREW_NO_ENV_HINTS=1 \
  -v "$PWD:/tap:ro" ghcr.io/homebrew/brew:latest sh -euc '
    tap="$(brew --repository)/Library/Taps/cool-japan/homebrew-tap"
    mkdir -p "$tap"
    cp -R /tap/Formula "$tap/"
    brew trust cool-japan/tap
    for name in "$@"; do
      brew install --build-from-source "cool-japan/tap/$name"
      brew test "cool-japan/tap/$name"
      brew audit --strict --online "cool-japan/tap/$name"
    done
  ' check "$@"
echo "all right: $*"
