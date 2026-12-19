#!/usr/bin/env bash

function gen_sfdisk_script() {
	echo 'label: gpt'
	for p in $(grep CMDLINE $1 | sed 's/.*=://; s/,/ /g'); do
		IFS='@' read -r size offset label <<< $(echo $p | sed 's/(/@/; s/)//; s/:.*//')
		echo -n "name=\"$label\" start=$((offset))"
		if [ "$size" != '-' ]; then
			echo -n " size=$((size))"
		fi
		uuid=$(grep "^uuid:$label=" $1 | sed 's/.*=//')
		if [ -n "$uuid" ]; then
			echo " uuid=$uuid"
		else
			echo ''
		fi
	done
}

parts=${parts:-parameter.txt}
disk=${disk:-gpt_disk.img}
disksize=${disksize:-62545461248}
gptbin=${gptbin:-gpt_only.bin}

dd if=/dev/zero of="${disk}" bs=512 count=34
truncate -s $disksize "${disk}"
gen_sfdisk_script "$1" | sfdisk "${disk}"
dd if="${disk}" of="${gptbin}" bs=512 count=34
