#!/bin/sh

. ./test-common.sh

cleanup 130

# ------------------------------- Test 130 ------------------------------------
# The mail option help must quote the default command consistently.
if ! $LOGROTATE --help 2>&1 | grep -Eq "Command to send mail \(instead of '[^']*'\)"; then
    echo "incorrect quoting in --mail help text"
    exit 1
fi
