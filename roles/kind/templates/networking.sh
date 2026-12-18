#!/bin/bash

# Keeps the network of this server pointed at its kind node: run by provision and every minute
# by cron, it changes something only when the node's address or the settings below changed.
# KIND_IP overrides the address read from docker (the tests use it).

set -e

KIND_IP=${KIND_IP:-$(docker inspect {{ HOST_DNS_NAME }}-control-plane | jq -r ".[0].NetworkSettings.Networks.kind.IPAddress")}

# route for the pod network of kind, so this host reaches the pods by their address

	MANAGED_ROUTES=$(route -n | grep -P '^10\.244\.0\.0\s+172\.\d+\.\d+\.\d+' || true)

	# if theres only one route and it is matching ok, if not, remove all and add route
	if ! [ $(wc -l <<< $MANAGED_ROUTES) == 1 ] || ! grep -q $KIND_IP <<< $MANAGED_ROUTES
	then
		if [ ! -z "$MANAGED_ROUTES" ]
		then
			while read -ra l
			do
				route del -net ${l[0]} netmask ${l[2]} gw ${l[1]}
			done <<< "$MANAGED_ROUTES"
		fi
		route add -net 10.244.0.0/16 gw $KIND_IP
	fi

# Manage Port redirects
#
# Every TCP and UDP port from 23 up (6443 the API server, 80 and 443 the ingress installed into the
# cluster, the NodePorts 30000-32767) is forwarded to the same port of the kind node; 22 stays
# with the SSH of this host. Only connections to an address of this host are forwarded
# (--dst-type LOCAL), so the containers here still reach the same ports of other machines.

FORWARD_PORTS=23:65535

if ! iptables-save | grep -q -- '-A FORWARD -j ACCEPT'
then
	iptables -t filter -I FORWARD 1 -j ACCEPT
fi

RULES=$(iptables-save -t nat | grep -P -- "^-A PREROUTING -p (tcp|udp) " || true)

WANTED=$(for proto in tcp udp
do
	echo "-A PREROUTING -p $proto -m addrtype --dst-type LOCAL -m $proto --dport $FORWARD_PORTS -j DNAT --to-destination $KIND_IP:${FORWARD_PORTS/:/-}"
done)

# rebuilt when the node's address or the forwarded ports changed (or there is no rule yet)
if [ "$RULES" != "$WANTED" ]
then
	while read -ra l
	do
		if [ ! -z "$l" ]
		then
			iptables -t nat $(sed 's/-A PREROUTING/-D PREROUTING/' <<< "${l[@]}")
		fi
	done <<< "$RULES"

	while read -ra l
	do
		iptables -t nat "${l[@]}"
	done <<< "$WANTED"
fi
