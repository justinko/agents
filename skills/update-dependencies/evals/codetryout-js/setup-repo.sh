#!/usr/bin/env bash
# Clones the test repository at a fixed revision into the current directory.
set -eu
git clone --quiet https://github.com/codetryout-dev/codetryout.git .
git checkout --quiet -B master 7852f97

# The test suite needs the Rails master key; pass it in MASTER_KEY.
if [ -n "${MASTER_KEY:-}" ]; then printf %s "$MASTER_KEY" > config/master.key; fi
