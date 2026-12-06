#!/usr/bin/env bash

set -xeuo pipefail

# renovate: datasource=github-tags depName=bootc-dev/bootc
BOOTC_VERSION="v1.17.5"

git clone --depth 1 --branch ${BOOTC_VERSION} "https://github.com/bootc-dev/bootc.git" .
 
# bootc's release profile keeps debug info for split debuginfo packages, which we don't build.
export CARGO_PROFILE_RELEASE_DEBUG=false

CARGO_OPTIONS=()

# arch doesn't have libselinux
if [[ ${BOOTC_BUILD_SELINUX} == false ]]; then
  CARGO_OPTIONS+=("--no-default-features" "--features install-to-disk")
fi

make bin CARGO_OPTIONS="${CARGO_OPTIONS[*]}" install-all DESTDIR=/output DISABLE_DOCS=1
