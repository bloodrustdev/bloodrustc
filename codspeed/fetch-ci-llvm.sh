#!/bin/sh
# Bootstrap downloads the LLVM that upstream CI built for the last bors commit of the history. This
# repository squashes rust-lang/rust@78147363537551730187a46a130ed2bc2b08a8bd into one commit, which
# upstream CI never built, so this script puts that commit's LLVM where bootstrap looks first.
# Run it once, before the first ./x build.
set -eu
cd "$(dirname "$0")/.."

upstream=78147363537551730187a46a130ed2bc2b08a8bd
commit=$(git rev-list -n1 --author=bors@rust-lang.org HEAD)
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) host=x86_64-unknown-linux-gnu ;;
  Linux-aarch64 | Linux-arm64) host=aarch64-unknown-linux-gnu ;;
  Darwin-arm64) host=aarch64-apple-darwin ;;
  Darwin-x86_64) host=x86_64-apple-darwin ;;
  *) echo "No CI LLVM for $(uname -s)-$(uname -m): set llvm.download-ci-llvm = false in bootstrap.toml" >&2; exit 1 ;;
esac

file=rust-dev-nightly-$host.tar.xz
dir=build/cache/llvm-$host-$commit-false
[ -f "$dir/$file" ] && exit 0
mkdir -p "$dir"
curl -fL --retry 3 -o "$dir/$file.part" "https://ci-artifacts.rust-lang.org/rustc-builds/$upstream/$file"
mv "$dir/$file.part" "$dir/$file"
