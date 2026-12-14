#!/bin/sh

. ./test-common.sh

# skip the test if there is no faketime(1) that can set the date for logrotate
if ! command -v faketime > /dev/null 2>&1 ||
    [ "$(TZ=UTC faketime '2026-01-31 12:00:00' date +%Y-%m-%d 2> /dev/null)" != "2026-01-31" ]; then
    echo "Skipping test 130: no working faketime found"
    exit 77
fi

# the dates below are in UTC, so that no daylight saving time change is involved
TZ=UTC
export TZ

cleanup 130

# ------------------------------- Test 130 ------------------------------------
# 'monthly 15' rotates on the 15th of a month, not also on the last day of
# the month once the log has been rotated in that month
preptest test.log 130 0

rotate_at() {
    # the state file as if the log had been rotated on the 15th of January
    cat > state << EOF
logrotate state -- version 2
"$PWD/test.log" 2026-1-15-12:0:0
EOF
    # shellcheck disable=SC2086
    faketime "$1" $RLR test-config.130 || exit 23
}

# 31 January is the last day of the month, but the log has been rotated on
# the 15th, so it should not be rotated again
rotate_at '2026-01-31 12:00:00'
checkoutput <<EOF
test.log 0 zero
EOF

if [ -e test.log-20260131 ]; then
    echo "file test.log-20260131 does exist!"
    exit 2
fi

# 15 February is the day of the month that has been selected
rotate_at '2026-02-15 12:00:00'
checkoutput <<EOF
test.log 0
test.log-20260215 0 zero
EOF
