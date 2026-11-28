#!/usr/bin/env bash
# Clones the test repository at a fixed revision into the current directory.
set -eu
git clone --quiet git@github.com:commitkin/commitkin-private-archive.git .
git checkout --quiet -B master 9b666e6
echo "# work in progress" >> README.md
# The test suite needs the Rails master key; pass it in MASTER_KEY.
if [ -n "${MASTER_KEY:-}" ]; then printf %s "$MASTER_KEY" > config/master.key; fi
