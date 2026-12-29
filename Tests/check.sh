#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
mkdir -p .build/cache
export CLANG_MODULE_CACHE_PATH="$PWD/.build/cache"
export SWIFT_MODULECACHE_PATH="$PWD/.build/cache"
swiftc Airloom/Samples.swift Airloom/Feedback.swift Tests/SampleTests.swift -o "$out/SampleTests"
"$out/SampleTests"
swiftc -target "$(uname -m)-apple-macosx14.0" Airloom/*.swift -o "$out/Airloom"
echo "PASS macOS build"
