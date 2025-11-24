# astroneer_linux_loopback

This sets up a service on Linux to loop back to a local LAN server, with a rewritten external ip address.
This is needed if your router insists on forcing ARP loopback on packets sent to the Astroneer server - which
promptly ignores them as they don't look like they've come from the correct place.


bridge.sh sets up a bridge that can then have the various kernel iptables interfaces set up against.
astroneer.sh sets up the iptables rules
astroneer.pl when running modifies the packets in user space

You'll need to change the varous ethernet interface names, and IP addresses to match your setup.

This is set up to use an Astroneer server on port 8888

