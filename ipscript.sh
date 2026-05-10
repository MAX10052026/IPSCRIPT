#!/bin/bash

usage() {
	echo " Использовать: sudo $0 <PREFIX> <INTERFACE> [SUBNET] [HOST]"
	echo " sudo $0 192.168 eth0 1 1"
	exit 1
}

trap  'echo "Ping exit (Cntr-C)"; exit 1' 2
func_arping() {
	local ip="$1"
	local int="$2"
	echo "[*]  IP: $ip"
	arping -c 3 -w 1 -I "$int" "$ip"  2>/dev/null
}

func_prov() {
	local part_ip=$1 
	local name=$2
	if [[ ! "$part_ip" =~ ^([0-9]|[1-9][0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])$ ]] ; then
		echo "$name должно быть от 0-255"
		exit 1
	fi
}

if [[ $EUID -ne 0 ]]; then 
	echo " Необходимы root права  $0"
	exit 1
fi

PREFIX="${1:-NOT_SET}"
INTERFACE="$2"
SUBNET="$3"
HOST="$4"

[[ "$PREFIX" = "NOT_SET" ]] && { echo "PREFIX не указан"; usage; }
[[ -z "$INTERFACE" ]] && { echo "INTERFACE не указан"; usage; }

if [[ ! "$PREFIX" =~ ^([1-9]|[1-9][0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])\.([0-9]|[1-9][0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])$ ]]; then
	echo "PREFIX должен быть в фоормате ххх.ххх"
	exit 1
fi

subnet_start=1; subnet_end=255
host_start=1; host_end=255

if [[ -n "$SUBNET" ]]; then
	func_prov "$SUBNET" "subnet"
	subnet_start=$SUBNET
	subnet_end=$SUBNET
fi

if [[ -n "$HOST" ]]; then
	func_prov "$HOST" "host"
	host_start=$HOST
	host_end=$HOST
fi

for (( s=$subnet_start; s<=$subnet_end; s++)); do
	for (( h=$host_start; h<=host_end; h++)); do
		func_arping "${PREFIX}.${s}.${h}" "$INTERFACE" 
	done
done
