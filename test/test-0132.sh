#!/bin/sh

. ./test-common.sh

cleanup 132

# ------------------------------- Test 132 ------------------------------------
# The rotated logs created or removed for one log of a set are seen by the
# lookups for the following logs: two logs with the same rotated names, and a
# log named like a rotation of another log.
genconfig 132

# teste.log and teste.log.x are both rotated to teste.log.1.x
echo one > teste.log
echo two > teste.log.x

# testf.log-20000103 is renamed before the rotations of testf.log are counted
echo live > testf.log
echo other > testf.log-20000103
echo old > testf.log-20000102

$RLR test-config.132 --force || exit 23

DATESTRING=$(/bin/date +%Y%m%d)

check_content() {
	if [ "$(cat "$1")" != "$2" ]; then
		echo "$1 does not contain '$2'"
		exit 3
	fi
}

check_content teste.log.1.x two
check_content teste.log.2.x one

check_content testf.log-$DATESTRING live
check_content testf.log-20000103-$DATESTRING other
check_content testf.log-20000102 old
