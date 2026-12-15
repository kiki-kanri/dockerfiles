#!/usr/bin/env bash

set -euo pipefail
shopt -s inherit_errexit

SCRIPT_DIR="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

## Base
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends acl ca-certificates git gosu supervisor tini tzdata unzip vim

## Node
## TODO

## PHP Extensions
# Shared modules need PIC; do not inherit the PHP executable's PIE flags.
export CPPFLAGS='-D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 -D_FORTIFY_SOURCE=3'
# The PECL installer overrides CPPFLAGS, so keep these defines in C/CXXFLAGS too.
CFLAGS="-O2 -fPIC -fstack-protector-strong -fstack-clash-protection -ftrivial-auto-var-init=zero -Wformat -Werror=format-security ${CPPFLAGS}"
# amd64 CET is skipped: Linux has no userspace IBT, and SHSTK needs the unmarked php binary marked too.
if [[ "$(dpkg --print-architecture)" == 'arm64' ]]; then
    CFLAGS+=' -mbranch-protection=standard'
fi

export CFLAGS
export CXXFLAGS="${CFLAGS} -D_GLIBCXX_ASSERTIONS"
export LDFLAGS='-Wl,-O1 -Wl,-z,relro,-z,now -Wl,-z,noexecstack'
# pecl_http's ICU check clears LDFLAGS; phpize also links shared modules with EXTRA_LDFLAGS.
export EXTRA_LDFLAGS="${LDFLAGS}"

mapfile -t extensions < <(sed -E 's/#.*$//; s/^[[:space:]]+|[[:space:]]+$//g; /^$/d' "${SCRIPT_DIR}/extensions.txt")
install-php-extensions "${extensions[@]}"

## Optional extensions (installed but disabled)
# Downstream enables xdebug or pcov for debugging/coverage, or swoole for CLI servers; swoole is useless under FPM.
IPE_DONT_ENABLE=1 install-php-extensions xdebug pcov swoole

## Cleanup
apt-get autoremove -y --purge
apt-get clean
rm -rf /var/cache/apt/* /var/lib/apt/lists/*
