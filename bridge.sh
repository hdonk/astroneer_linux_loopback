#!/bin/bash
ETH0=eth0
#ETH1=enx002275d6b9a6
ETH1=eth_astro
ip link add ${ETH1} type dummy
ip link set dev ${ETH1} up
ifconfig ${ETH0} 0.0.0.0 up
ifconfig ${ETH1} 0.0.0.0 up
brctl addbr mainnet
brctl addif mainnet ${ETH0}
brctl addif mainnet ${ETH1}
ifconfig mainnet 10.10.10.249 netmask 255.255.255.0
route add default gw 10.10.10.252
