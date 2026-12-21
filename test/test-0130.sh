#!/bin/sh

. ./test-common.sh

cleanup 130

# ------------------------------- Test 130 ------------------------------------
# With dateext and delaycompress, the previous rotation compressed in this run
# counts against the rotation count, for each of several logs sharing their
# directory.
genconfig 130

for log in testa.log testb.log; do
	echo live > $log
	echo first > $log-20000101.gz
	echo second > $log-20000102.gz
	echo third > $log-20000103
done

$RLR test-config.130 --force || exit 23

DATESTRING=$(/bin/date +%Y%m%d)

for log in testa.log testb.log; do
	if [ "$(cat $log-$DATESTRING)" != live ]; then
		echo "$log was not rotated to $log-$DATESTRING"
		exit 3
	fi
	if [ "$(gzip -dc $log-20000103.gz)" != third ]; then
		echo "previous rotation $log-20000103 was not compressed"
		exit 3
	fi
	for old in $log-20000101.gz $log-20000102.gz $log-20000103; do
		if [ -e $old ]; then
			echo "$old was not removed"
			exit 3
		fi
	done
done
