#!/bin/sh

. ./test-common.sh

cleanup 131

# ------------------------------- Test 131 -----------------------------------
# dateyesterday must keep the current hour instead of forcing noon.

preptest test.log 131 1 0

# Use a fixed-offset timezone where the current hour is not noon.
UTC_HOUR=$(date -u +%H)
UTC_HOUR=${UTC_HOUR#0}
[ -z "$UTC_HOUR" ] && UTC_HOUR=0
OFFSET=$(( (UTC_HOUR - 3 + 24) % 24 ))
TZ="UTC+${OFFSET}"
export TZ

HOUR=$(date +%H)
if [ "$HOUR" != "03" ]; then
	echo "test setup chose hour $HOUR instead of 03"
	exit 3
fi
YESTERDAY=$($DATE_DATEARG @$(($(date +%s) - 24 * 60 * 60)) +%Y%m%d)

$RLR test-config.131 --force || exit 23

if [ ! -f "test.log-$YESTERDAY-03" ]; then
	echo "expected test.log-$YESTERDAY-03, got:"
	ls -1 test.log*
	exit 3
fi

rm -f test.log*
