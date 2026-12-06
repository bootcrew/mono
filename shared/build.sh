#!/usr/bin/env bash

set -xeuo pipefail

# renovate: datasource=github-tags depName=bootc-dev/bootc
BOOTC_VERSION="v1.17.5"

git clone --depth 1 --branch ${BOOTC_VERSION} "https://github.com/bootc-dev/bootc.git" .
 
# bootc's release profile keeps debug info for split debuginfo packages, which we don't build.
export CARGO_PROFILE_RELEASE_DEBUG=false
make bin install-all DESTDIR=/output DISABLE_DOCS=1

