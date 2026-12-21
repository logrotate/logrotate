#!/bin/sh

. ./test-common.sh

cleanup 131

# ------------------------------- Test 131 ------------------------------------
# With 'rotate -1' and delaycompress, the previous rotation compressed in this
# run is shifted like the older ones, for each of several logs sharing their
# directory.
genconfig 131

for log in testa.log testb.log; do
	echo live > $log
	echo first > $log.1
	echo second | gzip > $log.2.gz
done

$RLR test-config.131 --force || exit 23

for log in testa.log testb.log; do
	if [ "$(cat $log.1)" != live ]; then
		echo "$log was not rotated to $log.1"
		exit 3
	fi
	if [ "$(gzip -dc $log.2.gz)" != first ]; then
		echo "previous rotation $log.1 was not compressed and shifted to $log.2.gz"
		exit 3
	fi
	if [ "$(gzip -dc $log.3.gz)" != second ]; then
		echo "rotation $log.2.gz was not shifted to $log.3.gz"
		exit 3
	fi
	if [ -e $log.1.gz ]; then
		echo "$log.1.gz was left behind"
		exit 3
	fi
done
