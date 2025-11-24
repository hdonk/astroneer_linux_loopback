#!/bin/sh
# The location of the iptables program
#
IPTABLES=/usr/sbin/iptables

# Setting the EXTERNAL and INTERNAL interfaces and addresses for the network
# Use br0 instead of eth0. While using eth0 seems to work fine, the packet counters
# don't work, so debugging information is better and more complete using br0.
#
#
# This is the public IP address of your router.
INTIP="1.2.3.4"
# This is the LAN ip address of your Astroneer server
FORIP="10.10.10.1"

echo Disabling forwarding... using ip bridging
echo "0" > /proc/sys/net/ipv4/ip_forward

echo "Enable bridge netfilter"
modprobe br_netfilter
echo Enable bridge using iptables
echo "1" > /proc/sys/net/bridge/bridge-nf-call-iptables
echo "1" > /proc/sys/net/bridge/bridge-nf-filter-vlan-tagged
echo "1" > /proc/sys/net/bridge/bridge-nf-filter-vlan-tagged
echo "1" > /proc/sys/net/bridge/bridge-nf-call-arptables

# Clearing any previous configuration
#
echo " Clearing any existing rules and setting default policy to ACCEPT.."
$IPTABLES -F
$IPTABLES -P INPUT ACCEPT
$IPTABLES -F INPUT
$IPTABLES -P OUTPUT ACCEPT
$IPTABLES -F OUTPUT
$IPTABLES -P FORWARD ACCEPT
$IPTABLES -F FORWARD
$IPTABLES -t nat -F
$IPTABLES -t mangle -F
# Delete user defined chains
$IPTABLES -X
# Reset all IPTABLES counters
$IPTABLES -Z
# While my references do not have it, I think this is needed.
$IPTABLES -t nat -Z


modprobe iptable_mangle
#modprobe ip_queue
#$IPTABLES -t mangle -A PREROUTING -p udp -s $FORIP --dport 8888 -j QUEUE
#$IPTABLES -t mangle -A PREROUTING -p udp -s $FORIP --sport 8888 -j QUEUE
$IPTABLES -t mangle -A PREROUTING -p udp --dport 8888 -j QUEUE
$IPTABLES -t mangle -A PREROUTING -p udp --sport 8888 -j QUEUE
#$IPTABLES -t nat -A POSTROUTING -p udp -s 10.10.10.249 --sport 8888 -j SNAT --to-source $INTIP
#$IPTABLES -t nat -A POSTROUTING -p udp -s 10.10.10.249 --dport 8888 -j SNAT --to-source $INTIP
$IPTABLES -t nat -A POSTROUTING -p udp -s $FORIP --dport 8888 -j SNAT --to-source $INTIP
#$IPTABLES -t nat -A POSTROUTING -p udp -s 10.10.10.249 --sport 8888 -j SNAT --to-source 10.10.10.252
#cuased: IP 10.10.10.252.8888 > 10.10.10.252.42104: UDP, length 25
#wanted to fix: 10.10.10.249.8888 > 10.10.10.1.59045
#$IPTABLES -t nat -A POSTROUTING -p udp -s 10.10.10.249 --sport 8888 -j DNAT --to-dest 10.10.10.252
#$IPTABLES -t nat -A PREROUTING -p udp -s 10.10.10.249 --sport 8888 -j DNAT --to-destination 10.10.10.252
exit;
