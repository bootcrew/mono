#!/usr/bin/env bash

set -xeuo pipefail

git clone --depth 1 --branch v1.17.5 "https://github.com/bootc-dev/bootc.git" .
 
make bin install-all DESTDIR=/output

