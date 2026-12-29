#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
swiftc Airloom/Samples.swift Airloom/Feedback.swift Tests/SampleTests.swift -o "$out/SampleTests"
"$out/SampleTests"
