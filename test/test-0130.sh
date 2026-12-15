#!/bin/sh

. ./test-common.sh

if [ "$(uname -s 2>/dev/null)" != "Linux" ]; then
    echo "Skipping test 130: requires Linux /proc"
    exit 77
fi
if ! command -v "${CC:-cc}" >/dev/null 2>&1; then
    echo "Skipping test 130: no C compiler"
    exit 77
fi

cleanup 130

# ------------------------------- Test 130 ------------------------------------
# A failed fsync of the new compressed or copied log must not remove or
# truncate the original log.
rm -f app.log* copy.log* fail-fsync.so out.log error.log
genconfig 130
"${CC:-cc}" -shared -fPIC -o fail-fsync.so ../fail-fsync.c -ldl || exit 23

echo compress > app.log
echo copy > copy.log

if LD_PRELOAD="$PWD/fail-fsync.so" $RLR test-config.130 --force >out.log 2>error.log; then
    echo "logrotate succeeded despite fsync errors"
    exit 3
fi

if ! grep "error syncing" error.log >/dev/null; then
    cat error.log
    echo "No fsync error printed"
    exit 3
fi

checkoutput <<EOF
app.log 0
app.log.1 0 compress
copy.log 0 copy
EOF

for f in app.log.1.gz copy.log.1; do
    if [ -e "$f" ]; then
        echo "$f should not exist"
        exit 3
    fi
done
